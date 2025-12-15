// screens/reports_screen.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/child_model.dart';
import '../services/api_service.dart';
import '../services/pdf_service.dart';

class ReportsScreen extends StatelessWidget {
  final ChildModel child;

  const ReportsScreen({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    final apiService = context.read<ApiService>();
    final pdfService = PdfService(apiService);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Download Reports'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Child info card
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  children: [
                    CircleAvatar(
                      radius: 30,
                      backgroundColor: child.gender == 'male'
                          ? Colors.blue.shade100
                          : Colors.pink.shade100,
                      child: Icon(
                        child.gender == 'male' ? Icons.boy : Icons.girl,
                        size: 35,
                        color: child.gender == 'male' ? Colors.blue : Colors.pink,
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            child.name,
                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          Text(
                            'Age: ${child.ageDisplay}',
                            style: const TextStyle(color: Colors.grey),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),
            const Text(
              'Available Reports',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            _buildReportCard(
              context,
              icon: Icons.vaccines,
              title: 'Vaccination History',
              description: 'Complete vaccination records with dates and administrators',
              color: Colors.blue,
              onDownload: () async {
                await pdfService.downloadVaccinationHistory(
                  context,
                  child.id,
                  child.name,
                );
              },
            ),
            const SizedBox(height: 12),


            _buildReportCard(
              context,
              icon: Icons.show_chart,
              title: 'Growth Chart',
              description: 'Weight and height tracking over time',
              color: Colors.green,
              onDownload: () async {
                await pdfService.downloadGrowthChart(
                  context,
                  child.id,
                  child.name,
                );
              },
            ),
            const SizedBox(height: 12),

            _buildReportCard(
              context,
              icon: Icons.folder_special,
              title: 'Complete Health Record',
              description: 'All vaccination and growth records in one document',
              color: Colors.orange,
              onDownload: () async {
                await pdfService.downloadCompleteRecord(
                  context,
                  child.id,
                  child.name,
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildReportCard(
    BuildContext context, {
    required IconData icon,
    required String title,
    required String description,
    required Color color,
    required VoidCallback onDownload,
  }) {
    return Card(
      child: InkWell(
        onTap: onDownload,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: color.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(icon, color: color, size: 32),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      description,
                      style: const TextStyle(
                        fontSize: 12,
                        color: Colors.grey,
                      ),
                    ),
                  ],
                ),
              ),
              const Icon(Icons.download, color: Colors.grey),
            ],
          ),
        ),
      ),
    );
  }
}