
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:path_provider/path_provider.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:http/http.dart' as http;
import 'package:finalsystem/services/api_service.dart';

class PdfService {
  final ApiService _apiService;

  PdfService(this._apiService);

  Future<String?> downloadVaccinationHistory(
    BuildContext context,
    int childId,
    String childName,
  ) async {
    try {
  
      final hasPermission = await _requestStoragePermission();
      if (!hasPermission) {
        _showSnackBar(context, 'Storage permission denied');
        return null;
      }

  
      _showLoadingDialog(context);

      final response = await _apiService.downloadVaccinationHistory(childId);
      final directory = await _getDownloadDirectory();
      final fileName = 'vaccination_history_${childName}_${DateTime.now().millisecondsSinceEpoch}.pdf';
      final filePath = '${directory.path}/$fileName';

      
      final file = File(filePath);
      await file.writeAsBytes(response.bodyBytes);

      if (context.mounted) Navigator.of(context).pop();


      _showSuccessDialog(context, filePath, fileName);

      return filePath;
    } catch (e) {
      if (context.mounted) {
        Navigator.of(context).pop(); 
        _showSnackBar(context, 'Failed to download: ${e.toString()}');
      }
      return null;
    }
  }


  Future<String?> downloadGrowthChart(
    BuildContext context,
    int childId,
    String childName,
  ) async {
    try {
      final hasPermission = await _requestStoragePermission();
      if (!hasPermission) {
        _showSnackBar(context, 'Storage permission denied');
        return null;
      }

      _showLoadingDialog(context);

      final response = await _apiService.downloadGrowthChart(childId);

      final directory = await _getDownloadDirectory();
      final fileName = 'growth_chart_${childName}_${DateTime.now().millisecondsSinceEpoch}.pdf';
      final filePath = '${directory.path}/$fileName';

      final file = File(filePath);
      await file.writeAsBytes(response.bodyBytes);

      if (context.mounted) Navigator.of(context).pop();
      _showSuccessDialog(context, filePath, fileName);

      return filePath;
    } catch (e) {
      if (context.mounted) {
        Navigator.of(context).pop();
        _showSnackBar(context, 'Failed to download: ${e.toString()}');
      }
      return null;
    }
  }

  Future<String?> downloadCompleteRecord(
    BuildContext context,
    int childId,
    String childName,
  ) async {
    try {
      final hasPermission = await _requestStoragePermission();
      if (!hasPermission) {
        _showSnackBar(context, 'Storage permission denied');
        return null;
      }

      _showLoadingDialog(context);

      final response = await _apiService.downloadCompleteRecord(childId);

      final directory = await _getDownloadDirectory();
      final fileName = 'complete_record_${childName}_${DateTime.now().millisecondsSinceEpoch}.pdf';
      final filePath = '${directory.path}/$fileName';

      final file = File(filePath);
      await file.writeAsBytes(response.bodyBytes);

      if (context.mounted) Navigator.of(context).pop();
      _showSuccessDialog(context, filePath, fileName);

      return filePath;
    } catch (e) {
      if (context.mounted) {
        Navigator.of(context).pop();
        _showSnackBar(context, 'Failed to download: ${e.toString()}');
      }
      return null;
    }
  }


  Future<bool> _requestStoragePermission() async {
    if (Platform.isAndroid) {
      final androidVersion = await _getAndroidVersion();

      if (androidVersion >= 33) {
        
        return true;
      } else {
        final status = await Permission.storage.request();
        return status.isGranted;
      }
    }
    return true;
  }


  Future<int> _getAndroidVersion() async {
    if (Platform.isAndroid) {
     
      return 33; 
    }
    return 0;
  }


  Future<Directory> _getDownloadDirectory() async {
    if (Platform.isAndroid) {

      return Directory('/storage/emulated/0/Download');
    } else {

      return await getApplicationDocumentsDirectory();
    }
  }

  void _showLoadingDialog(BuildContext context) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => const Center(
        child: Card(
          child: Padding(
            padding: EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                CircularProgressIndicator(),
                SizedBox(height: 16),
                Text('Downloading PDF...'),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _showSuccessDialog(BuildContext context, String filePath, String fileName) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Row(
          children: [
            Icon(Icons.check_circle, color: Colors.green),
            SizedBox(width: 8),
            Text('Download Complete'),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('PDF saved successfully!'),
            const SizedBox(height: 8),
            Text(
              'Location: $filePath',
              style: const TextStyle(fontSize: 12, color: Colors.grey),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }

  void _showSnackBar(BuildContext context, String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.red,
      ),
    );
  }
}