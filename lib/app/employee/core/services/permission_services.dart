import 'package:permission_handler/permission_handler.dart';

//rebase test
enum AppPermission { camera, location }

enum PermissionResult { granted, denied, permanentlyDenied }

class PermissionService {
  const PermissionService();

  /// Returns the [Permission] object for the given [AppPermission]
  Permission _toPermission(AppPermission permission) {
    return switch (permission) {
      AppPermission.camera => Permission.camera,
      AppPermission.location => Permission.locationWhenInUse,
    };
  }

  /// Checks current status without requesting
  Future<PermissionResult> checkStatus(AppPermission permission) async {
    final status = await _toPermission(permission).status;
    return _mapStatus(status);
  }

  /// Requests the permission if not already granted
  Future<PermissionResult> request(AppPermission permission) async {
    final current = await checkStatus(permission);

    // Already granted — no need to re-request
    if (current == PermissionResult.granted) return current;

    // Permanently denied — can only be fixed via app settings
    if (current == PermissionResult.permanentlyDenied) {
      return PermissionResult.permanentlyDenied;
    }

    final status = await _toPermission(permission).request();
    return _mapStatus(status);
  }

  /// Opens the app settings page so the user can manually grant permission
  Future<bool> openSettings() => openAppSettings();

  PermissionResult _mapStatus(PermissionStatus status) {
    return switch (status) {
      PermissionStatus.granted ||
      PermissionStatus.limited => PermissionResult.granted,
      PermissionStatus.permanentlyDenied ||
      PermissionStatus.restricted => PermissionResult.permanentlyDenied,
      _ => PermissionResult.denied,
    };
  }
}
