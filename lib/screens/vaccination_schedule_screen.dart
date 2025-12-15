import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../models/child_model.dart';
import '../providers/vaccination_provider.dart';

class VaccinationScheduleScreen extends StatefulWidget {
  final ChildModel child;

  const VaccinationScheduleScreen({super.key, required this.child});

  @override
  State<VaccinationScheduleScreen> createState() => _VaccinationScheduleScreenState();
}

class _VaccinationScheduleScreenState extends State<VaccinationScheduleScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 4, vsync: this);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final provider = context.read<VaccinationProvider>();
      provider.fetchSchedules(widget.child.id);
      provider.fetchUpcomingVaccinations(widget.child.id);
      provider.fetchMissedVaccinations(widget.child.id);
      provider.fetchVaccinationHistory(widget.child.id);
    });
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('${widget.child.name}\'s Vaccinations'),
        bottom: TabBar(
          controller: _tabController,
          isScrollable: true,
          tabs: const [
            Tab(text: 'All'),
            Tab(text: 'Upcoming'),
            Tab(text: 'Missed'),
            Tab(text: 'History'),
          ],
        ),
      ),
      body: Consumer<VaccinationProvider>(
        builder: (context, provider, _) {
          if (provider.isLoading) {
            return const Center(child: CircularProgressIndicator());
          }

          return TabBarView(
            controller: _tabController,
            children: [
              _buildAllSchedules(provider),
              _buildUpcomingVaccinations(provider),
              _buildMissedVaccinations(provider),
              _buildVaccinationHistory(provider),
            ],
          );
        },
      ),
    );
  }

  Widget _buildAllSchedules(VaccinationProvider provider) {
    if (provider.schedules.isEmpty) {
      return _buildEmptyState('No vaccination schedules');
    }

    return RefreshIndicator(
      onRefresh: () => provider.fetchSchedules(widget.child.id),
      child: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: provider.schedules.length,
        itemBuilder: (context, index) {
          final schedule = provider.schedules[index];
          return Card(
            margin: const EdgeInsets.only(bottom: 12),
            child: ListTile(
              leading: CircleAvatar(
                backgroundColor: _getStatusColor(schedule.status),
                child: Icon(
                  _getStatusIcon(schedule.status),
                  color: Colors.white,
                ),
              ),
              title: Text(
                schedule.vaccine?.name ?? 'Vaccine',
                style: const TextStyle(fontWeight: FontWeight.w600),
              ),
              subtitle: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 4),
                  Text(
                    'Scheduled: ${DateFormat('MMM dd, yyyy').format(schedule.scheduledDate)}',
                  ),
                  if (schedule.vaccinationDate != null)
                    Text(
                      'Completed: ${DateFormat('MMM dd, yyyy').format(schedule.vaccinationDate!)}',
                      style: const TextStyle(color: Colors.green),
                    ),
                  Text('Age: ${schedule.ageInMonths} months'),
                ],
              ),
              trailing: Chip(
                label: Text(
                  schedule.status.toUpperCase(),
                  style: const TextStyle(
                    fontSize: 10,
                    color: Colors.white,
                  ),
                ),
                backgroundColor: _getStatusColor(schedule.status),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildUpcomingVaccinations(VaccinationProvider provider) {
    if (provider.upcomingVaccinations.isEmpty) {
      return _buildEmptyState('No upcoming vaccinations');
    }

    return RefreshIndicator(
      onRefresh: () => provider.fetchUpcomingVaccinations(widget.child.id),
      child: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: provider.upcomingVaccinations.length,
        itemBuilder: (context, index) {
          final schedule = provider.upcomingVaccinations[index];
          final daysUntil = schedule.daysUntilDue;
          
          return Card(
            margin: const EdgeInsets.only(bottom: 12),
            child: ListTile(
              leading: CircleAvatar(
                backgroundColor: daysUntil <= 7 ? Colors.orange : Colors.blue,
                child: const Icon(Icons.vaccines, color: Colors.white),
              ),
              title: Text(
                schedule.vaccine?.name ?? 'Vaccine',
                style: const TextStyle(fontWeight: FontWeight.w600),
              ),
              subtitle: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 4),
                  Text(
                    DateFormat('EEEE, MMM dd, yyyy').format(schedule.scheduledDate),
                  ),
                  Text(
                    daysUntil == 0
                        ? 'Today'
                        : daysUntil == 1
                            ? 'Tomorrow'
                            : 'In $daysUntil days',
                    style: TextStyle(
                      color: daysUntil <= 7 ? Colors.orange : Colors.blue,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
              trailing: daysUntil <= 7
                  ? const Icon(Icons.warning, color: Colors.orange)
                  : null,
            ),
          );
        },
      ),
    );
  }

  Widget _buildMissedVaccinations(VaccinationProvider provider) {
    if (provider.missedVaccinations.isEmpty) {
      return _buildEmptyState('No missed vaccinations');
    }

    return RefreshIndicator(
      onRefresh: () => provider.fetchMissedVaccinations(widget.child.id),
      child: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: provider.missedVaccinations.length,
        itemBuilder: (context, index) {
          final schedule = provider.missedVaccinations[index];
          final daysLate = DateTime.now().difference(schedule.scheduledDate).inDays;
          
          return Card(
            margin: const EdgeInsets.only(bottom: 12),
            color: Colors.red.shade50,
            child: ListTile(
              leading: const CircleAvatar(
                backgroundColor: Colors.red,
                child: Icon(Icons.warning, color: Colors.white),
              ),
              title: Text(
                schedule.vaccine?.name ?? 'Vaccine',
                style: const TextStyle(fontWeight: FontWeight.w600),
              ),
              subtitle: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 4),
                  Text(
                    'Was due: ${DateFormat('MMM dd, yyyy').format(schedule.scheduledDate)}',
                  ),
                  Text(
                    '$daysLate days overdue',
                    style: const TextStyle(
                      color: Colors.red,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildVaccinationHistory(VaccinationProvider provider) {
    if (provider.vaccinationHistory == null) {
      return const Center(child: CircularProgressIndicator());
    }

    final history = provider.vaccinationHistory!;
    final completed = history['vaccination_history'] as List? ?? [];
    
    if (completed.isEmpty) {
      return _buildEmptyState('No vaccination history');
    }

    return RefreshIndicator(
      onRefresh: () => provider.fetchVaccinationHistory(widget.child.id),
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    Column(
                      children: [
                        Text(
                          '${history['total_completed'] ?? 0}',
                          style: const TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                            color: Colors.green,
                          ),
                        ),
                        const Text('Completed'),
                      ],
                    ),
                    Column(
                      children: [
                        Text(
                          '${history['coverage'] ?? 0}%',
                          style: const TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                            color: Colors.blue,
                          ),
                        ),
                        const Text('Coverage'),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            const Text(
              'Completed Vaccinations',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 12),
            ...completed.map((record) {
              return Card(
                margin: const EdgeInsets.only(bottom: 12),
                child: ListTile(
                  leading: const CircleAvatar(
                    backgroundColor: Colors.green,
                    child: Icon(Icons.check, color: Colors.white),
                  ),
                  title: Text(
                    record['vaccine_name'] ?? '',
                    style: const TextStyle(fontWeight: FontWeight.w600),
                  ),
                  subtitle: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const SizedBox(height: 4),
                      Text('Given on: ${record['vaccination_date']}'),
                      if (record['administered_by'] != null)
                        Text('By: ${record['administered_by']}'),
                    ],
                  ),
                ),
              );
            }).toList(),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyState(String message) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.vaccines_outlined,
            size: 80,
            color: Colors.grey.shade300,
          ),
          const SizedBox(height: 16),
          Text(
            message,
            style: const TextStyle(
              fontSize: 16,
              color: Colors.grey,
            ),
          ),
        ],
      ),
    );
  }

  Color _getStatusColor(String status) {
    switch (status.toLowerCase()) {
      case 'completed':
        return Colors.green;
      case 'missed':
        return Colors.red;
      case 'pending':
        return Colors.orange;
      default:
        return Colors.grey;
    }
  }

  IconData _getStatusIcon(String status) {
    switch (status.toLowerCase()) {
      case 'completed':
        return Icons.check_circle;
      case 'missed':
        return Icons.warning;
      case 'pending':
        return Icons.pending;
      default:
        return Icons.circle;
    }
  }
}