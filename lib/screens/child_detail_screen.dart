import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../models/child_model.dart';
import '../providers/vaccination_provider.dart';
import '../providers/child_provider.dart';
import 'vaccination_schedule_screen.dart';
import 'growth_records_screen.dart';
import 'reports_screen.dart';
import 'edit_child_screen.dart';

class ChildDetailScreen extends StatefulWidget {
  final ChildModel child;

  const ChildDetailScreen({super.key, required this.child});

  @override
  State<ChildDetailScreen> createState() => _ChildDetailScreenState();
}

class _ChildDetailScreenState extends State<ChildDetailScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<VaccinationProvider>().fetchUpcomingVaccinations(widget.child.id);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.child.name),
        actions: [
          IconButton(
            icon: const Icon(Icons.edit),
            onPressed: () async {
              final result = await Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (_) => EditChildScreen(child: widget.child),
                ),
              );
              if (result == true && mounted) {
                context.read<ChildProvider>().fetchChild(widget.child.id);
              }
            },
            tooltip: 'Edit Child Info',
          ),
        ],
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            _buildChildInfo(),
            const SizedBox(height: 16),
            _buildQuickActions(),
            const SizedBox(height: 16),
            _buildUpcomingVaccinations(),
          ],
        ),
      ),
    );
  }

  Widget _buildChildInfo() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: widget.child.gender == 'male'
              ? [Colors.blue, Colors.blue.shade300]
              : [Colors.pink, Colors.pink.shade300],
        ),
      ),
      child: Column(
        children: [
          CircleAvatar(
            radius: 50,
            backgroundColor: Colors.white,
            child: Icon(
              widget.child.gender == 'male' ? Icons.boy : Icons.girl,
              size: 60,
              color: widget.child.gender == 'male' ? Colors.blue : Colors.pink,
            ),
          ),
          const SizedBox(height: 16),
          Text(
            widget.child.name,
            style: const TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Age: ${widget.child.ageDisplay}',
            style: const TextStyle(
              fontSize: 16,
              color: Colors.white70,
            ),
          ),
          Text(
            'Birthdate: ${DateFormat('MMMM dd, yyyy').format(widget.child.birthdate)}',
            style: const TextStyle(
              fontSize: 14,
              color: Colors.white70,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildQuickActions() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: _buildActionCard(
                  'Vaccination\nSchedule',
                  Icons.vaccines,
                  Colors.blue,
                  () {
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => VaccinationScheduleScreen(child: widget.child),
                      ),
                    );
                  },
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _buildActionCard(
                  'Growth\nRecords',
                  Icons.show_chart,
                  Colors.green,
                  () {
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => GrowthRecordsScreen(child: widget.child),
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            child: _buildActionCard(
              'Download Reports',
              Icons.download,
              Colors.orange,
              () {
                Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) => ReportsScreen(child: widget.child),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildActionCard(String label, IconData icon, Color color, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 10,
            ),
          ],
        ),
        child: Column(
          children: [
            Icon(icon, size: 40, color: color),
            const SizedBox(height: 8),
            Text(
              label,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildUpcomingVaccinations() {
    return Consumer<VaccinationProvider>(
      builder: (context, provider, _) {
        if (provider.isLoading) {
          return const Center(child: CircularProgressIndicator());
        }

        if (provider.upcomingVaccinations.isEmpty) {
          return const Padding(
            padding: EdgeInsets.all(16),
            child: Text('No upcoming vaccinations'),
          );
        }

        return Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Upcoming Vaccinations',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 12),
              ...provider.upcomingVaccinations.take(3).map((schedule) {
                return Card(
                  margin: const EdgeInsets.only(bottom: 8),
                  child: ListTile(
                    leading: const Icon(Icons.vaccines, color: Colors.blue),
                    title: Text(schedule.vaccine?.name ?? 'Vaccine'),
                    subtitle: Text(
                      DateFormat('MMM dd, yyyy').format(schedule.scheduledDate),
                    ),
                    trailing: schedule.daysUntilDue <= 7
                        ? const Chip(
                            label: Text('Soon', style: TextStyle(fontSize: 10)),
                            backgroundColor: Colors.orange,
                          )
                        : null,
                  ),
                );
              }).toList(),
            ],
          ),
        );
      },
    );
  }
}

