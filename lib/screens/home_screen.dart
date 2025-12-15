import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';
import '../providers/child_provider.dart';
import '../providers/vaccination_provider.dart';
import 'child_detail_screen.dart';
import 'reports_screen.dart';
import 'add_child_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadData();
    });
  }

  Future<void> _loadData() async {
    final childProvider = context.read<ChildProvider>();
    final vaccinationProvider = context.read<VaccinationProvider>();
    await childProvider.fetchChildren();
    
    if (childProvider.children.isNotEmpty) {
      for (var child in childProvider.children) {
        await vaccinationProvider.fetchUpcomingVaccinations(child.id);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final authProvider = context.watch<AuthProvider>();
    final childProvider = context.watch<ChildProvider>();
    final vaccinationProvider = context.watch<VaccinationProvider>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Dashboard'),
      ),
      body: RefreshIndicator(
        onRefresh: _loadData,
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildWelcomeCard(authProvider),
                const SizedBox(height: 24),
                _buildQuickStats(childProvider, vaccinationProvider),
                const SizedBox(height: 24),

                if (childProvider.children.isNotEmpty)
                  _buildUpcomingVaccinations(vaccinationProvider, childProvider),
                if (childProvider.children.isNotEmpty)
                  const SizedBox(height: 24),
                _buildChildrenSection(childProvider),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildWelcomeCard(AuthProvider authProvider) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            Theme.of(context).primaryColor,
            Theme.of(context).primaryColor.withOpacity(0.7),
          ],
        ),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Hello, ${authProvider.user?.name ?? "Parent"}!',
            style: const TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'Track your children\'s vaccination progress',
            style: TextStyle(
              fontSize: 14,
              color: Colors.white70,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildQuickStats(ChildProvider childProvider, VaccinationProvider vaccinationProvider) {
    final totalChildren = childProvider.children.length;
    final upcomingCount = childProvider.children.isEmpty 
        ? 0 
        : vaccinationProvider.upcomingVaccinations.length;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Overview',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: _buildStatCard(
                'Children',
                totalChildren.toString(),
                Icons.child_care,
                Colors.blue,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _buildStatCard(
                'Upcoming',
                upcomingCount.toString(),
                Icons.event,
                Colors.orange,
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildStatCard(String label, String value, IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          Icon(icon, color: color, size: 32),
          const SizedBox(height: 8),
          Text(
            value,
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
          Text(
            label,
            style: const TextStyle(
              fontSize: 12,
              color: Colors.grey,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildUpcomingVaccinations(VaccinationProvider vaccinationProvider, ChildProvider childProvider) {
    if (vaccinationProvider.upcomingVaccinations.isEmpty) {
      return Card(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Icon(Icons.check_circle, color: Colors.green, size: 40),
              const SizedBox(width: 16),
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'All Caught Up!',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    SizedBox(height: 4),
                    Text(
                      'No upcoming vaccinations scheduled',
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.grey,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      );
    }

    final upcoming = vaccinationProvider.upcomingVaccinations.take(3).toList();

    return Column(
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
        ...upcoming.map((schedule) {

          final child = childProvider.children.firstWhere(
            (c) => c.id == schedule.childId,
            orElse: () => childProvider.children.first,
          );

          final daysUntil = schedule.daysUntilDue;
          final isUrgent = daysUntil <= 7;

          return Card(
            margin: const EdgeInsets.only(bottom: 12),
            color: isUrgent ? Colors.orange.shade50 : null,
            child: ListTile(
              leading: CircleAvatar(
                backgroundColor: isUrgent ? Colors.orange : Colors.blue,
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
                  Text(child.name),
                  Text(
                    daysUntil == 0
                        ? 'Today'
                        : daysUntil == 1
                            ? 'Tomorrow'
                            : 'In $daysUntil days',
                    style: TextStyle(
                      color: isUrgent ? Colors.orange.shade900 : Colors.grey,
                      fontWeight: isUrgent ? FontWeight.bold : FontWeight.normal,
                    ),
                  ),
                ],
              ),
              trailing: isUrgent
                  ? Icon(Icons.warning, color: Colors.orange.shade700)
                  : null,
              onTap: () {
                Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) => ChildDetailScreen(child: child),
                  ),
                );
              },
            ),
          );
        }).toList(),
      ],
    );
  }

  Widget _buildChildrenSection(ChildProvider childProvider) {
    if (childProvider.isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (childProvider.children.isEmpty) {
      return Center(
        child: Column(
          children: [
            Icon(
              Icons.child_care_outlined,
              size: 80,
              color: Colors.grey.shade300,
            ),
            const SizedBox(height: 16),
            const Text(
              'No children added yet',
              style: TextStyle(
                fontSize: 16,
                color: Colors.grey,
              ),
            ),
            const SizedBox(height: 16),
            ElevatedButton.icon(
              onPressed: () {
                Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) => const AddChildScreen(),
                  ),
                ).then((_) => _loadData());
              },
              icon: const Icon(Icons.add),
              label: const Text('Add Your First Child'),
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
              ),
            ),
          ],
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'My Children',
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 16),
        ListView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: childProvider.children.length,
          itemBuilder: (context, index) {
            final child = childProvider.children[index];
            return Card(
              margin: const EdgeInsets.only(bottom: 12),
              child: ListTile(
                leading: CircleAvatar(
                  backgroundColor: child.gender == 'male'
                      ? Colors.blue.shade100
                      : Colors.pink.shade100,
                  child: Icon(
                    child.gender == 'male'
                        ? Icons.boy
                        : Icons.girl,
                    color: child.gender == 'male'
                        ? Colors.blue
                        : Colors.pink,
                  ),
                ),
                title: Text(
                  child.name,
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
                subtitle: Text('Age: ${child.ageDisplay}'),
                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [

                    IconButton(
                      icon: const Icon(Icons.download, color: Colors.orange),
                      onPressed: () {
                        Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (_) => ReportsScreen(child: child),
                          ),
                        );
                      },
                      tooltip: 'Download Reports',
                    ),
                    const Icon(Icons.arrow_forward_ios, size: 16),
                  ],
                ),
                onTap: () {
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => ChildDetailScreen(child: child),
                    ),
                  );
                },
              ),
            );
          },
        ),
      ],
    );
  }
}