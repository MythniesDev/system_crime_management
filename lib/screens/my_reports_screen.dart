import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/user_provider.dart';
import '../providers/report_provider.dart';

class MyReportsScreen extends StatefulWidget {
  const MyReportsScreen({super.key});

  @override
  State<MyReportsScreen> createState() => _MyReportsScreenState();
}

class _MyReportsScreenState extends State<MyReportsScreen> {
  @override
  void initState() {
    super.initState();
    final citizenId = Provider.of<UserProvider>(context, listen: false).user!.id!;
    Provider.of<ReportProvider>(context, listen: false).fetchCitizenReports(citizenId);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('My Reports')),
      body: Consumer<ReportProvider>(
        builder: (context, provider, child) {
          if (provider.isLoading) return const Center(child: CircularProgressIndicator());
          if (provider.reports.isEmpty) return const Center(child: Text('No reports found.'));

          return ListView.builder(
            itemCount: provider.reports.length,
            itemBuilder: (context, index) {
              final report = provider.reports[index];
              return Card(
                margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                child: ListTile(
                  title: Text(report.category),
                  subtitle: Text('Status: ${report.status}\nDate: ${report.timestamp}'),
                  trailing: Icon(_getStatusIcon(report.status), color: _getStatusColor(report.status)),
                  isThreeLine: true,
                ),
              );
            },
          );
        },
      ),
    );
  }

  Color _getStatusColor(String status) {
    switch (status) {
      case 'Pending': return Colors.orange;
      case 'Under Investigation': return Colors.blue;
      case 'Solved': return Colors.green;
      case 'Closed': return Colors.grey;
      default: return Colors.black;
    }
  }

  IconData _getStatusIcon(String status) {
    switch (status) {
      case 'Pending': return Icons.hourglass_empty;
      case 'Under Investigation': return Icons.search;
      case 'Solved': return Icons.check_circle;
      case 'Closed': return Icons.cancel;
      default: return Icons.info;
    }
  }
}
