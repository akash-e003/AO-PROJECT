import 'dart:io';
import 'package:permission_handler/permission_handler.dart';

class PermissionUtils {
  static Future<bool> checkStoragePermission() async {
    if (Platform.isAndroid) {
      if (await Permission.manageExternalStorage.isGranted) return true;
      if (await Permission.storage.isGranted) return true;
      return false;
    } else if (Platform.isIOS) {
      return await Permission.photos.isGranted;
    }
    return false;
  }

  static Future<bool> checkNotificationPermission() async {
    return await Permission.notification.isGranted;
  }

  static Future<bool> requestStoragePermission() async {
    if (Platform.isAndroid) {
      // First, check if already granted.
      if (await checkStoragePermission()) return true;

      try {
        // Request MANAGE_EXTERNAL_STORAGE for Android 11+
        PermissionStatus manageStatus = await Permission.manageExternalStorage.request();
        if (manageStatus.isGranted) {
          return true;
        }

        // Fallback for Android 10 and below (where manageExternalStorage returns restricted)
        if (manageStatus == PermissionStatus.restricted) {
          PermissionStatus status = await Permission.storage.request();
          if (status.isGranted) {
            return true;
          }
          if (status.isPermanentlyDenied) {
            openAppSettings();
          }
          return false;
        }

        // If manageExternalStorage was permanently denied
        if (manageStatus.isPermanentlyDenied) {
          openAppSettings();
        }
      } catch (e) {
        // Fallback in case the plugin throws due to OS restrictions
        print("Storage request error: $e");
        openAppSettings();
      }

      return false;
    } else if (Platform.isIOS) {
      PermissionStatus status = await Permission.photos.request();
      if (status.isPermanentlyDenied) {
        openAppSettings();
      }
      return status.isGranted;
    }
    return false;
  }

  static Future<bool> requestNotificationPermission() async {
    if (await checkNotificationPermission()) return true;
    PermissionStatus status = await Permission.notification.request();
    return status.isGranted;
  }
}
