import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/report_provider.dart';
import '../models/user_model.dart';
import '../services/database_helper.dart';

class AdminReportsScreen extends StatefulWidget {
  const AdminReportsScreen({super.key});

  @override
  State<AdminReportsScreen> createState() => _AdminReportsScreenState();
}

class _AdminReportsScreenState extends State<AdminReportsScreen> {
  @override
  void initState() {
    super.initState();
    Provider.of<ReportProvider>(context, listen: false).fetchAllReports();
  }

  _showAssignDialog(int reportId) async {
    List<UserModel> officers = await DatabaseHelper.instance.getAllOfficers();
    if (!mounted) return;

    if (officers.isEmpty) {
      showDialog(
        context: context,
        builder: (context) => AlertDialog(
          title: const Text('No Officers Available'),
          content: const Text('Please register a Police Officer first to assign this case.'),
          actions: [
            TextButton(onPressed: () => Navigator.pop(context), child: const Text('OK')),
          ],
        ),
      );
      return;
    }

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Assign Police Officer'),
          content: SizedBox(
            width: double.maxFinite,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text('Select an officer to handle this case:'),
                const SizedBox(height: 10),
                Flexible(
                  child: ListView.builder(
                    shrinkWrap: true,
                    itemCount: officers.length,
                    itemBuilder: (context, index) {
                      final officer = officers[index];
                      return Card(
                        child: ListTile(
                          leading: const Icon(Icons.person, color: Colors.blue),
                          title: Text(officer.name),
                          subtitle: Text(officer.phone),
                          onTap: () async {
                            await Provider.of<ReportProvider>(context, listen: false)
                                .assignToOfficer(reportId, officer.id!);
                            if (mounted) {
                              Navigator.pop(context);
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(content: Text('Case assigned to ${officer.name}')),
                              );
                            }
                          },
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('All Crime Reports')),
      body: Consumer<ReportProvider>(
        builder: (context, provider, child) {
          if (provider.isLoading) return const Center(child: CircularProgressIndicator());
          return ListView.builder(
            itemCount: provider.reports.length,
            itemBuilder: (context, index) {
              final report = provider.reports[index];
              return Card(
                margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                child: ListTile(
                  title: Text(report.category),
                  subtitle: Text('Status: ${report.status}\nAssigned ID: ${report.officerId ?? 'Unassigned'}'),
                  trailing: report.status == 'Pending'
                      ? ElevatedButton(onPressed: () => _showAssignDialog(report.id!), child: const Text('Assign'))
                      : const Icon(Icons.check_circle, color: Colors.green),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
