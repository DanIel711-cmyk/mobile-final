
import 'dart:io';
import 'package:permission_handler/permission_handler.dart';

class PermissionsHelper {
  static Future<bool> requestStoragePermission() async {
    if (Platform.isAndroid) {
     
      final androidInfo = await _getAndroidVersion();
      if (androidInfo >= 33) {
        return true;
      }

      final status = await Permission.storage.request();
      return status.isGranted;
    }
   
    return true;
  }


  static Future<bool> requestNotificationPermission() async {
    final status = await Permission.notification.request();
    return status.isGranted;
  }


  static Future<bool> hasStoragePermission() async {
    if (Platform.isAndroid) {
      final androidInfo = await _getAndroidVersion();
      if (androidInfo >= 33) {
        return true;
      }
      return await Permission.storage.isGranted;
    }
    return true;
  }


  static Future<bool> hasNotificationPermission() async {
    return await Permission.notification.isGranted;
  }


  static Future<void> openSettings() async {
    await openAppSettings();
  }

  static Future<int> _getAndroidVersion() async {
    if (Platform.isAndroid) {
      return 33;
    }
    return 0;
  }

  static Future<Map<String, bool>> requestAllPermissions() async {
    return {
      'storage': await requestStoragePermission(),
      'notification': await requestNotificationPermission(),
    };
  }
}