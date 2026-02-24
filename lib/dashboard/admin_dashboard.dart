import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../data/issue_repository.dart';
import '../models/issue.dart';

class AdminDashboardScreen extends ConsumerStatefulWidget {
  const AdminDashboardScreen({super.key});

  @override
  ConsumerState<AdminDashboardScreen> createState() => _AdminDashboardScreenState();
}

class _AdminDashboardScreenState extends ConsumerState<AdminDashboardScreen> {
  int _selectedIndex = 0;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Admin Dashboard - Civic Issues')),
      body: Row(
        children: [
          // Sidebar
          NavigationRail(
            selectedIndex: _selectedIndex,
            onDestinationSelected: (int index) {
              setState(() => _selectedIndex = index);
            },
            labelType: NavigationRailLabelType.all,
            destinations: const [
              NavigationRailDestination(
                icon: Icon(Icons.dashboard),
                selectedIcon: Icon(Icons.dashboard),
                label: Text('Overview'),
              ),
              NavigationRailDestination(
                icon: Icon(Icons.map),
                selectedIcon: Icon(Icons.map_outlined),
                label: Text('Live Map'),
              ),
              NavigationRailDestination(
                icon: Icon(Icons.list),
                label: Text('Issues'),
              ),
            ],
          ),
          const VerticalDivider(thickness: 1, width: 1),
          // Main Body
          Expanded(
            child: _buildBody(),
          ),
        ],
      ),
    );
  }

  Widget _buildBody() {
    final asyncIssues = ref.watch(issuesListProvider);

    return asyncIssues.when(
      data: (issues) {
        if (issues.isEmpty) {
          return const Center(child: Text('No issues reported yet.'));
        }
        switch (_selectedIndex) {
          case 0:
            return _buildOverview(issues);
          case 1:
            return _buildLiveMap(issues);
          case 2:
            return _buildIssueList(issues);
          default:
            return _buildOverview(issues);
        }
      },
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (err, stack) => Center(child: Text('Error loading issues: $err')),
    );
  }

  Widget _buildOverview(List<Issue> mockIssues) {
    final submitted = mockIssues.where((i) => i.status == 'Pending' || i.status == 'Submitted').length;
    final inProgress = mockIssues.where((i) => i.status == 'In Progress' || i.status == 'Under Review').length;
    final resolved = mockIssues.where((i) => i.status == 'Resolved').length;

    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Active Issues Overview', style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
          const SizedBox(height: 20),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              _buildStatCard('Reported', submitted.toString(), Colors.orange),
              _buildStatCard('In Progress', inProgress.toString(), Colors.blue),
              _buildStatCard('Resolved', resolved.toString(), Colors.green),
            ],
          ),
          const SizedBox(height: 30),
          const Text('Issues by Department (Volume)', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          const SizedBox(height: 10),
          Expanded(
            child: BarChart(
              BarChartData(
                alignment: BarChartAlignment.spaceAround,
                barGroups: [
                  BarChartGroupData(x: 0, barRods: [BarChartRodData(toY: 8, color: Colors.blueAccent)]),
                  BarChartGroupData(x: 1, barRods: [BarChartRodData(toY: 10, color: Colors.blueAccent)]),
                  BarChartGroupData(x: 2, barRods: [BarChartRodData(toY: 14, color: Colors.blueAccent)]),
                  BarChartGroupData(x: 3, barRods: [BarChartRodData(toY: 15, color: Colors.blueAccent)]),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLiveMap(List<Issue> mockIssues) {
    return FlutterMap(
      options: MapOptions(
        initialCenter: LatLng(23.3441, 85.3094), // Ranchi, Jharkhand
        initialZoom: 13.0,
      ),
      children: [
        TileLayer(
          urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
          userAgentPackageName: 'com.example.civic_issue_tracker',
        ),
        MarkerLayer(
          markers: mockIssues.map((issue) {
            Color pinColor = Colors.grey; // Grey = reported
            if (issue.status == 'Submitted') pinColor = Colors.grey;
            if (issue.status == 'Under Review' || issue.status == 'In Progress') pinColor = Colors.orange;
            if (issue.status == 'Resolved') pinColor = Colors.green;

            return Marker(
              point: LatLng(issue.latitude, issue.longitude),
              width: 40,
              height: 40,
              child: GestureDetector(
                onTap: () {
                  _showIssueDetails(issue);
                },
                child: Icon(Icons.location_on, size: 40, color: pinColor),
              ),
            );
          }).toList(),
        ),
      ],
    );
  }

  Widget _buildIssueList(List<Issue> mockIssues) {
    return ListView.builder(
      itemCount: mockIssues.length,
      itemBuilder: (context, index) {
        final issue = mockIssues[index];
        return ListTile(
          leading: Image.network(issue.imageUrl, width: 50, height: 50, fit: BoxFit.cover, errorBuilder: (context, error, stackTrace) => const Icon(Icons.error)),
          title: Text(issue.category),
          subtitle: Text(issue.description),
          trailing: Chip(
            label: Text(issue.status),
            backgroundColor: issue.status == 'Resolved' ? Colors.green.shade100 : Colors.orange.shade100,
          ),
          onTap: () => _showIssueDetails(issue),
        );
      },
    );
  }

  void _showIssueDetails(Issue issue) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('${issue.category} Issue'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Image.network(issue.imageUrl, height: 150, width: double.infinity, fit: BoxFit.cover, errorBuilder: (context, error, stackTrace) => const Icon(Icons.error)),
            const SizedBox(height: 10),
            Text('Description: ${issue.description}'),
            const SizedBox(height: 5),
            Text('Status: ${issue.status}', style: const TextStyle(fontWeight: FontWeight.bold)),
            const SizedBox(height: 5),
            Text('Reported: ${issue.reportedAt.toLocal().toString().split('.')[0]}'),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Close'))
        ],
      ),
    );
  }

  Widget _buildStatCard(String title, String count, Color color) {
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      child: Container(
        width: 150,
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          border: Border(top: BorderSide(color: color, width: 4)),
        ),
        child: Column(
          children: [
            Text(title, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w500)),
            const SizedBox(height: 10),
            Text(count, style: TextStyle(fontSize: 32, fontWeight: FontWeight.bold, color: color)),
          ],
        ),
      ),
    );
  }
}
