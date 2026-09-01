// lib/app/app_core/features/profile_photo/profile_photo_provider.dart

import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:water_bill_manager/app/app_core/shared_screens/presnentation/providers/auth_provider.dart';
import 'package:water_bill_manager/app/app_core/shared_screens/presnentation/providers/auth_state.dart';

/// Device-local profile photo for the signed-in user.
///
/// Deliberately **client-side only**: there is no upload endpoint in
/// [ApiConstants], so the photo never leaves the handset. It survives app
/// restarts but not a reinstall, and it does not follow the user to a
/// second device. Swap the body of [_persist] for an upload once the API
/// grows a profile-image endpoint; nothing above this file needs to change.
///
/// The file is **copied** into the app's documents directory rather than
/// referenced where the picker left it. `image_picker` hands back a path in
/// a OS-managed cache that is cleared without warning, so keeping only that
/// path would give you a photo that silently vanishes days later.
///
/// The photo is keyed by [JwtClaims.userId], not stored as one global
/// value — these committee handsets get shared, and an admin and a meter
/// reader signing into the same phone must not inherit each other's face.
class ProfilePhotoNotifier extends AsyncNotifier<File?> {
  static const _keyPrefix = 'profile_photo_path::';
  static const _folder = 'profile_photos';

  final ImagePicker _picker = ImagePicker();

  /// Null when nobody is signed in — the notifier then holds no photo and
  /// every mutation is a no-op, rather than writing to a shared key.
  String? get _userId {
    final auth = ref.read(authNotifierProvider);
    return switch (auth) {
      AuthAuthenticated(:final session) => session.claims.userId,
      _ => null,
    };
  }

  @override
  Future<File?> build() async {
    // Rebuild on login/logout so the avatar follows the session.
    ref.watch(authNotifierProvider);

    final userId = _userId;
    if (userId == null) return null;

    final prefs = await SharedPreferences.getInstance();
    final path = prefs.getString('$_keyPrefix$userId');
    if (path == null) return null;

    final file = File(path);
    // The user can delete the file from outside the app; treat a missing
    // file as "no photo" and clear the dangling pointer.
    if (!file.existsSync()) {
      await prefs.remove('$_keyPrefix$userId');
      return null;
    }
    return file;
  }

  /// Opens the camera. Returns false if the user backed out.
  Future<bool> captureFromCamera() => _pick(ImageSource.camera);

  /// Opens the system gallery picker. Returns false if the user backed out.
  Future<bool> pickFromGallery() => _pick(ImageSource.gallery);

  Future<bool> _pick(ImageSource source) async {
    final userId = _userId;
    if (userId == null) return false;

    // Downscale on the way in. A modern phone camera produces 4–12MB
    // frames, and this is rendered into a 68px circle — storing the full
    // frame would waste storage and stutter the dashboard on decode.
    final picked = await _picker.pickImage(
      source: source,
      maxWidth: 720,
      maxHeight: 720,
      imageQuality: 85,
      preferredCameraDevice: CameraDevice.front,
    );
    if (picked == null) return false;

    state = const AsyncValue<File?>.loading();
    state = await AsyncValue.guard(() => _persist(userId, picked));
    return true;
  }

  Future<File> _persist(String userId, XFile picked) async {
    final docs = await getApplicationDocumentsDirectory();
    final dir = Directory('${docs.path}/$_folder');
    if (!dir.existsSync()) await dir.create(recursive: true);

    final dest = File(_freshPath(dir, userId));
    await File(picked.path).copy(dest.path);

    final prefs = await SharedPreferences.getInstance();
    final previous = prefs.getString('$_keyPrefix$userId');
    await prefs.setString('$_keyPrefix$userId', dest.path);

    // Only now that the pointer is moved is the old file safe to drop.
    if (previous != null && previous != dest.path) {
      final old = File(previous);
      if (old.existsSync()) {
        await old.delete();
      }
    }

    return dest;
  }

  /// Builds a filename that is not already taken.
  ///
  /// Every save needs a *new* path, because `Image` caches decoded frames
  /// by file path — reusing one would keep showing the old photo until the
  /// app restarted. A millisecond timestamp alone isn't enough: two saves
  /// inside the same millisecond collide, so the counter walks forward
  /// until the name is genuinely free.
  String _freshPath(Directory dir, String userId) {
    var stamp = DateTime.now().millisecondsSinceEpoch;
    while (File('${dir.path}/${userId}_$stamp.jpg').existsSync()) {
      stamp++;
    }
    return '${dir.path}/${userId}_$stamp.jpg';
  }

  /// Clears the photo and deletes the stored file.
  Future<void> remove() async {
    final userId = _userId;
    if (userId == null) return;

    final prefs = await SharedPreferences.getInstance();
    final path = prefs.getString('$_keyPrefix$userId');
    await prefs.remove('$_keyPrefix$userId');

    if (path != null) {
      final file = File(path);
      if (file.existsSync()) await file.delete();
    }

    state = const AsyncValue<File?>.data(null);
  }
}

final profilePhotoProvider = AsyncNotifierProvider<ProfilePhotoNotifier, File?>(
  ProfilePhotoNotifier.new,
);
