import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import 'package:fl_chart/fl_chart.dart';
import '../models/child_model.dart';
import '../providers/growth_provider.dart';

class GrowthRecordsScreen extends StatefulWidget {
  final ChildModel child;

  const GrowthRecordsScreen({super.key, required this.child});

  @override
  State<GrowthRecordsScreen> createState() => _GrowthRecordsScreenState();
}

class _GrowthRecordsScreenState extends State<GrowthRecordsScreen> {
  bool _showWeightChart = true;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<GrowthProvider>().fetchGrowthRecords(widget.child.id);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('${widget.child.name}\'s Growth'),
      ),
      body: Consumer<GrowthProvider>(
        builder: (context, provider, _) {
          if (provider.isLoading) {
            return const Center(child: CircularProgressIndicator());
          }

          if (provider.growthRecords.isEmpty) {
            return _buildEmptyState();
          }

          return RefreshIndicator(
            onRefresh: () => provider.fetchGrowthRecords(widget.child.id),
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildChartToggle(),
                  const SizedBox(height: 16),
                  _buildChart(provider),
                  const SizedBox(height: 24),
                  const Text(
                    'Growth History',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 12),
                  _buildRecordsList(provider),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildChartToggle() {
    return Row(
      children: [
        Expanded(
          child: ElevatedButton(
            onPressed: () {
              setState(() {
                _showWeightChart = true;
              });
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: _showWeightChart
                  ? Theme.of(context).primaryColor
                  : Colors.grey.shade300,
              foregroundColor: _showWeightChart ? Colors.white : Colors.black,
            ),
            child: const Text('Weight'),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: ElevatedButton(
            onPressed: () {
              setState(() {
                _showWeightChart = false;
              });
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: !_showWeightChart
                  ? Theme.of(context).primaryColor
                  : Colors.grey.shade300,
              foregroundColor: !_showWeightChart ? Colors.white : Colors.black,
            ),
            child: const Text('Height'),
          ),
        ),
      ],
    );
  }

  Widget _buildChart(GrowthProvider provider) {
    final records = provider.growthRecords.reversed.toList();
    
    final spots = records
        .asMap()
        .entries
        .where((entry) => _showWeightChart
            ? entry.value.weight != null
            : entry.value.height != null)
        .map((entry) => FlSpot(
              entry.key.toDouble(),
              _showWeightChart
                  ? entry.value.weight!
                  : entry.value.height!,
            ))
        .toList();

    if (spots.isEmpty) {
      return Container(
        height: 200,
        alignment: Alignment.center,
        child: Text(
          'No ${_showWeightChart ? "weight" : "height"} data available',
          style: const TextStyle(color: Colors.grey),
        ),
      );
    }

    return Container(
      height: 250,
      padding: const EdgeInsets.all(16),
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
      child: LineChart(
        LineChartData(
          gridData: FlGridData(show: true),
          titlesData: FlTitlesData(
            leftTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                reservedSize: 40,
              ),
            ),
            bottomTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                getTitlesWidget: (value, meta) {
                  if (value.toInt() >= 0 && value.toInt() < records.length) {
                    return Text(
                      DateFormat('MMM').format(
                        records[value.toInt()].measurementDate,
                      ),
                      style: const TextStyle(fontSize: 10),
                    );
                  }
                  return const Text('');
                },
              ),
            ),
            topTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
            rightTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
          ),
          borderData: FlBorderData(show: true),
          lineBarsData: [
            LineChartBarData(
              spots: spots,
              isCurved: true,
              color: Theme.of(context).primaryColor,
              barWidth: 3,
              dotData: FlDotData(show: true),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRecordsList(GrowthProvider provider) {
    return ListView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: provider.growthRecords.length,
      itemBuilder: (context, index) {
        final record = provider.growthRecords[index];
        return Card(
          margin: const EdgeInsets.only(bottom: 12),
          child: ListTile(
            leading: CircleAvatar(
              backgroundColor: Colors.green.shade100,
              child: Icon(
                Icons.show_chart,
                color: Colors.green.shade700,
              ),
            ),
            title: Text(
              DateFormat('MMMM dd, yyyy').format(record.measurementDate),
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
            subtitle: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 4),
                if (record.weight != null)
                  Text('Weight: ${record.weight} kg'),
                if (record.height != null)
                  Text('Height: ${record.height} cm'),
                if (record.notes != null && record.notes!.isNotEmpty)
                  Text(
                    'Notes: ${record.notes}',
                    style: const TextStyle(fontStyle: FontStyle.italic),
                  ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.show_chart,
            size: 80,
            color: Colors.grey.shade300,
          ),
          const SizedBox(height: 16),
          const Text(
            'No growth records yet',
            style: TextStyle(
              fontSize: 16,
              color: Colors.grey,
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'Growth records will be added by your BHW',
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
