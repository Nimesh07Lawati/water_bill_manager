import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image_picker_platform_interface/image_picker_platform_interface.dart';
import 'package:path_provider_platform_interface/path_provider_platform_interface.dart';
import 'package:plugin_platform_interface/plugin_platform_interface.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:water_bill_manager/app/app_core/features/profile_photo/profile_photo_provider.dart';
import 'package:water_bill_manager/app/app_core/widgets/dashboard_widgets.dart';
import 'package:water_bill_manager/app/app_core/shared_screens/data/model/jwt_claims.dart';
import 'package:water_bill_manager/app/app_core/shared_screens/data/model/login_response_model.dart';
import 'package:water_bill_manager/app/app_core/shared_screens/presnentation/providers/auth_notifier.dart';
import 'package:water_bill_manager/app/app_core/shared_screens/presnentation/providers/auth_provider.dart';
import 'package:water_bill_manager/app/app_core/shared_screens/presnentation/providers/auth_state.dart';

/// Points getApplicationDocumentsDirectory() at a real temp dir so the
/// copy-into-app-storage path is genuinely exercised, not stubbed out.
class _FakePathProvider extends PathProviderPlatform
    with MockPlatformInterfaceMixin {
  _FakePathProvider(this.root);
  final String root;

  @override
  Future<String?> getApplicationDocumentsPath() async => root;
}

/// Returns a caller-supplied file instead of opening the system picker,
/// so the copy-into-app-storage path runs for real.
class _FakePicker extends ImagePickerPlatform with MockPlatformInterfaceMixin {
  _FakePicker(this.file);

  /// Null means the user backed out of the picker.
  XFile? file;
  ImageSource? lastSource;

  @override
  Future<XFile?> getImageFromSource({
    required ImageSource source,
    ImagePickerOptions options = const ImagePickerOptions(),
  }) async {
    lastSource = source;
    return file;
  }
}

/// Stands in for the real auth notifier so the photo provider has a
/// session to key off. Subclasses the real one because the provider is
/// typed to it; only the initial state differs.
class _FakeAuth extends AuthNotifier {
  _FakeAuth(this.initial);
  final AuthState initial;

  @override
  AuthState build() => initial;
}

AuthState _sessionFor(String userId) => AuthAuthenticated(
  LoginResponse(
    token: '',
    refreshToken: '',
    claims: JwtClaims(
      userId: userId,
      name: 'Test User',
      email: '$userId@example.com',
      role: 'Admin',
      expiry: 0,
    ),
  ),
);

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late Directory docs;
  late File sourceImage;

  setUp(() async {
    docs = await Directory.systemTemp.createTemp('profile_photo_test');
    PathProviderPlatform.instance = _FakePathProvider(docs.path);
    SharedPreferences.setMockInitialValues({});

    // A 1x1 PNG standing in for whatever the picker hands back.
    sourceImage = File('${docs.path}/picked.png')
      ..writeAsBytesSync(<int>[
        0x89, 0x50, 0x4E, 0x47, 0x0D, 0x0A, 0x1A, 0x0A, //
        0x00, 0x00, 0x00, 0x0D, 0x49, 0x48, 0x44, 0x52,
      ]);
  });

  tearDown(() => docs.deleteSync(recursive: true));

  ProviderContainer containerFor(AuthState auth) {
    final container = ProviderContainer(
      overrides: [authNotifierProvider.overrideWith(() => _FakeAuth(auth))],
    );
    addTearDown(container.dispose);
    return container;
  }

  test('starts empty when nothing has been saved', () async {
    final c = containerFor(_sessionFor('user-a'));
    expect(await c.read(profilePhotoProvider.future), isNull);
  });

  test('holds no photo and refuses writes when signed out', () async {
    final c = containerFor(const AuthInitial());
    expect(await c.read(profilePhotoProvider.future), isNull);
    await c.read(profilePhotoProvider.notifier).remove();
    expect(c.read(profilePhotoProvider).value, isNull);
  });

  group('once a photo is stored', () {
    /// Drives the persistence half of _pick directly. The picker itself is
    /// a platform UI, so the file it would return is supplied here.
    Future<String> store(ProviderContainer c, String userId) async {
      final dir = Directory('${docs.path}/profile_photos');
      dir.createSync(recursive: true);
      final dest = File('${dir.path}/${userId}_1.jpg');
      sourceImage.copySync(dest.path);
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('profile_photo_path::$userId', dest.path);
      return dest.path;
    }

    test('survives a restart — reloads from disk on rebuild', () async {
      final path = await store(containerFor(_sessionFor('user-a')), 'user-a');

      // Fresh container == fresh app launch, same on-disk state.
      final relaunched = containerFor(_sessionFor('user-a'));
      final photo = await relaunched.read(profilePhotoProvider.future);

      expect(photo, isNotNull);
      expect(photo!.path, path);
      expect(photo.existsSync(), isTrue);
    });

    test('is scoped per user — a second account sees nothing', () async {
      await store(containerFor(_sessionFor('user-a')), 'user-a');

      final other = containerFor(_sessionFor('user-b'));
      expect(await other.read(profilePhotoProvider.future), isNull);
    });

    test('remove() deletes the file and clears the pointer', () async {
      final path = await store(containerFor(_sessionFor('user-a')), 'user-a');

      final c = containerFor(_sessionFor('user-a'));
      await c.read(profilePhotoProvider.future);
      await c.read(profilePhotoProvider.notifier).remove();

      expect(c.read(profilePhotoProvider).value, isNull);
      expect(File(path).existsSync(), isFalse);
      final prefs = await SharedPreferences.getInstance();
      expect(prefs.getString('profile_photo_path::user-a'), isNull);
    });

    test('a file deleted outside the app degrades to no photo', () async {
      final path = await store(containerFor(_sessionFor('user-a')), 'user-a');
      File(path).deleteSync();

      final c = containerFor(_sessionFor('user-a'));
      expect(await c.read(profilePhotoProvider.future), isNull);

      // and the dangling pointer is cleaned up, not left to fail again
      final prefs = await SharedPreferences.getInstance();
      expect(prefs.getString('profile_photo_path::user-a'), isNull);
    });
  });

  group('picking a photo', () {
    late _FakePicker picker;

    setUp(() {
      picker = _FakePicker(XFile(sourceImage.path));
      ImagePickerPlatform.instance = picker;
    });

    test(
      'copies the picked file into app storage, not the picker cache',
      () async {
        final c = containerFor(_sessionFor('user-a'));
        await c.read(profilePhotoProvider.future);

        final ok = await c
            .read(profilePhotoProvider.notifier)
            .pickFromGallery();

        expect(ok, isTrue);
        expect(picker.lastSource, ImageSource.gallery);

        final saved = c.read(profilePhotoProvider).value;
        expect(saved, isNotNull);
        expect(saved!.existsSync(), isTrue);
        // Lives under the app documents dir, and is a distinct file from the
        // one the picker handed over.
        expect(saved.path, startsWith('${docs.path}/profile_photos/'));
        expect(saved.path, isNot(sourceImage.path));
        expect(saved.readAsBytesSync(), sourceImage.readAsBytesSync());

        // The pointer is written, so a relaunch finds it.
        final prefs = await SharedPreferences.getInstance();
        expect(prefs.getString('profile_photo_path::user-a'), saved.path);
      },
    );

    test('camera source is passed through', () async {
      final c = containerFor(_sessionFor('user-a'));
      await c.read(profilePhotoProvider.future);

      expect(
        await c.read(profilePhotoProvider.notifier).captureFromCamera(),
        isTrue,
      );
      expect(picker.lastSource, ImageSource.camera);
    });

    test('replacing a photo deletes the previous file', () async {
      final c = containerFor(_sessionFor('user-a'));
      await c.read(profilePhotoProvider.future);

      await c.read(profilePhotoProvider.notifier).pickFromGallery();
      final first = c.read(profilePhotoProvider).value!;

      await c.read(profilePhotoProvider.notifier).pickFromGallery();
      final second = c.read(profilePhotoProvider).value!;

      expect(second.path, isNot(first.path)); // new name defeats Image cache
      expect(second.existsSync(), isTrue);
      expect(first.existsSync(), isFalse); // old one cleaned up
    });

    test('backing out of the picker changes nothing', () async {
      final c = containerFor(_sessionFor('user-a'));
      await c.read(profilePhotoProvider.future);
      picker.file = null;

      expect(
        await c.read(profilePhotoProvider.notifier).pickFromGallery(),
        isFalse,
      );
      expect(c.read(profilePhotoProvider).value, isNull);
    });
  });

  group('the avatar frame', () {
    /// A real, decodable 1x1 PNG — Image.file falls back to errorBuilder on
    /// anything it can't decode, which would mask a genuine failure.
    File validPng() => File('${docs.path}/valid.png')
      ..writeAsBytesSync(
        base64Decode(
          'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mP8'
          'z8BQDwAEhQGAhKmMIQAAAABJRU5ErkJggg==',
        ),
      );

    Future<void> pumpCard(WidgetTester tester, ProviderContainer c) async {
      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: c,
          child: MaterialApp(
            home: Scaffold(
              body: const DashboardProfileCard(
                name: 'Nimesh Lawati',
                info: [],
                roleLabel: 'Admin',
              ),
            ),
          ),
        ),
      );
      await tester.pump();
    }

    testWidgets('opens the photo picker from anywhere on the frame', (
      tester,
    ) async {
      final c = containerFor(_sessionFor('user-a'));
      await tester.runAsync(() => c.read(profilePhotoProvider.future));
      await pumpCard(tester, c);

      // The centre of the circle used to route to the profile page; it is
      // part of the photo control now.
      await tester.tap(find.byIcon(Icons.person_rounded));
      await tester.pumpAndSettle();

      expect(find.text('Take a photo'), findsOneWidget);
      expect(find.text('Choose from gallery'), findsOneWidget);
      // No photo yet, so there is nothing to remove.
      expect(find.text('Remove photo'), findsNothing);
      // The card is still there — nothing was pushed over it.
      expect(find.byType(DashboardProfileCard), findsOneWidget);
    });

    testWidgets('falls back to the placeholder when no photo is set', (
      tester,
    ) async {
      final c = containerFor(_sessionFor('user-a'));
      await tester.runAsync(() => c.read(profilePhotoProvider.future));
      await pumpCard(tester, c);

      // A generic person glyph, not the user's initial — the empty state
      // should read as "no photo yet", not as a finished avatar.
      expect(find.byIcon(Icons.person_rounded), findsOneWidget);
      expect(find.byType(Image), findsNothing);
    });

    testWidgets('shows the stored photo once one exists', (tester) async {
      ImagePickerPlatform.instance = _FakePicker(XFile(validPng().path));

      final c = containerFor(_sessionFor('user-a'));
      // Real file I/O has to run outside the fake async zone, or the
      // awaits here never complete.
      await tester.runAsync(() async {
        await c.read(profilePhotoProvider.future);
        await c.read(profilePhotoProvider.notifier).pickFromGallery();
      });

      await pumpCard(tester, c);

      expect(find.byType(Image), findsOneWidget);
      // The placeholder gives way to the photo entirely.
      expect(find.byIcon(Icons.person_rounded), findsNothing);
    });
  });
}
