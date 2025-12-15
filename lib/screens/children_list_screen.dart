import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/child_provider.dart';
import 'add_child_screen.dart';
import 'child_detail_screen.dart';
import 'reports_screen.dart';

class ChildrenListScreen extends StatefulWidget {
  const ChildrenListScreen({super.key});

  @override
  State<ChildrenListScreen> createState() => _ChildrenListScreenState();
}

class _ChildrenListScreenState extends State<ChildrenListScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<ChildProvider>().fetchChildren();
    });
  }

  @override
  Widget build(BuildContext context) {
    final childProvider = context.watch<ChildProvider>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Children'),
      ),
      body: RefreshIndicator(
        onRefresh: () => childProvider.fetchChildren(),
        child: childProvider.isLoading
            ? const Center(child: CircularProgressIndicator())
            : childProvider.children.isEmpty
                ? _buildEmptyState()
                : ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: childProvider.children.length,
                    itemBuilder: (context, index) {
                      final child = childProvider.children[index];
                      return Card(
                        margin: const EdgeInsets.only(bottom: 12),
                        child: ListTile(
                          leading: CircleAvatar(
                            radius: 25,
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
                              size: 30,
                            ),
                          ),
                          title: Text(
                            child.name,
                            style: const TextStyle(
                              fontWeight: FontWeight.w600,
                              fontSize: 16,
                            ),
                          ),
                          subtitle: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const SizedBox(height: 4),
                              Text('Age: ${child.ageDisplay}'),
                              Text('Zone: ${child.zone}'),
                            ],
                          ),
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
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          Navigator.of(context).push(
            MaterialPageRoute(builder: (_) => const AddChildScreen()),
          );
        },
        icon: const Icon(Icons.add),
        label: const Text('Add Child'),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.child_care_outlined,
            size: 100,
            color: Colors.grey.shade300,
          ),
          const SizedBox(height: 24),
          const Text(
            'No children added yet',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w600,
              color: Colors.grey,
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'Tap the button below to add your first child',
            style: TextStyle(
              fontSize: 14,
              color: Colors.grey,
            ),
          ),
        ],
      ),
    );
  }
}