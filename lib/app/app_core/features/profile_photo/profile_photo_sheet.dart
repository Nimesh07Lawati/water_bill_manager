// lib/app/app_core/features/profile_photo/profile_photo_sheet.dart

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:water_bill_manager/app/app_core/features/profile_photo/profile_photo_provider.dart';
import 'package:water_bill_manager/app/employee/core/services/permission_services.dart';

/// Bottom sheet offering camera / gallery / remove for the dashboard
/// avatar. Returns once the chosen action has completed.
Future<void> showProfilePhotoSheet(BuildContext context, WidgetRef ref) async {
  final hasPhoto = ref.read(profilePhotoProvider).value != null;

  final action = await showModalBottomSheet<_PhotoAction>(
    context: context,
    showDragHandle: true,
    builder: (sheetContext) => SafeArea(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          ListTile(
            leading: const Icon(Icons.photo_camera_rounded),
            title: const Text('Take a photo'),
            onTap: () => Navigator.of(sheetContext).pop(_PhotoAction.camera),
          ),
          ListTile(
            leading: const Icon(Icons.photo_library_rounded),
            title: const Text('Choose from gallery'),
            onTap: () => Navigator.of(sheetContext).pop(_PhotoAction.gallery),
          ),
          const SizedBox(height: 10),
          if (hasPhoto)
            ListTile(
              leading: Icon(
                Icons.delete_outline_rounded,
                color: Theme.of(sheetContext).colorScheme.error,
              ),
              title: Text(
                'Remove photo',
                style: TextStyle(
                  color: Theme.of(sheetContext).colorScheme.error,
                ),
              ),
              onTap: () => Navigator.of(sheetContext).pop(_PhotoAction.remove),
            ),
          const SizedBox(height: 8),
        ],
      ),
    ),
  );

  if (action == null || !context.mounted) return;
  await _run(context, ref, action);
}

enum _PhotoAction { camera, gallery, remove }

Future<void> _run(
  BuildContext context,
  WidgetRef ref,
  _PhotoAction action,
) async {
  final notifier = ref.read(profilePhotoProvider.notifier);
  final messenger = ScaffoldMessenger.of(context);

  switch (action) {
    case _PhotoAction.remove:
      await notifier.remove();

    case _PhotoAction.camera:
      // CAMERA is declared in the manifest (for the QR scanner), and
      // Android requires a runtime grant for any declared permission
      // before image_picker can launch the capture intent.
      const service = PermissionService();
      final result = await service.request(AppPermission.camera);
      if (result != PermissionResult.granted) {
        messenger.showSnackBar(
          SnackBar(
            content: const Text('Camera permission is needed to take a photo.'),
            action: result == PermissionResult.permanentlyDenied
                ? SnackBarAction(
                    label: 'Settings',
                    onPressed: service.openSettings,
                  )
                : null,
          ),
        );
        return;
      }
      await notifier.captureFromCamera();

    // The system gallery picker runs out-of-process and needs no
    // permission of its own on iOS 14+ / Android 13+.
    case _PhotoAction.gallery:
      await notifier.pickFromGallery();
  }

  final photoState = ref.read(profilePhotoProvider);
  if (photoState.hasError) {
    messenger.showSnackBar(
      const SnackBar(content: Text('Could not save that photo.')),
    );
  }
}
