import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/user_provider.dart';
import '../providers/report_provider.dart';
import '../utils/report_generator.dart';
import 'login_screen.dart';
import 'user_management_screen.dart';
import 'admin_reports_screen.dart';
import 'crime_map_screen.dart';

class AdminDashboard extends StatefulWidget {
  const AdminDashboard({super.key});

  @override
  State<AdminDashboard> createState() => _AdminDashboardState();
}

class _AdminDashboardState extends State<AdminDashboard> {
  @override
  void initState() {
    super.initState();
    Provider.of<ReportProvider>(context, listen: false).fetchAllReports();
  }

  @override
  Widget build(BuildContext context) {
    final reports = Provider.of<ReportProvider>(context).reports;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Admin Dashboard'),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () {
              Provider.of<UserProvider>(context, listen: false).logout();
              Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => const LoginScreen()));
            },
          )
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('System Overview', style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
            const SizedBox(height: 20),
            Row(
              children: [
                _buildStatCard('Total', reports.length.toString(), Colors.blue),
                _buildStatCard('Solved', reports.where((r) => r.status == 'Solved').length.toString(), Colors.green),
                _buildStatCard('Pending', reports.where((r) => r.status == 'Pending').length.toString(), Colors.orange),
              ],
            ),
            const SizedBox(height: 30),
            const Text('Management Tools', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
            const SizedBox(height: 10),
            GridView.count(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              crossAxisCount: 2,
              crossAxisSpacing: 16,
              mainAxisSpacing: 16,
              children: [
                _buildAdminCard(context, 'Manage Users', Icons.people, Colors.blue, () => Navigator.push(context, MaterialPageRoute(builder: (_) => const UserManagementScreen()))),
                _buildAdminCard(context, 'All Reports', Icons.assignment, Colors.orange, () => Navigator.push(context, MaterialPageRoute(builder: (_) => const AdminReportsScreen()))),
                _buildAdminCard(context, 'Crime Hotspots', Icons.map, Colors.red, () => Navigator.push(context, MaterialPageRoute(builder: (_) => const CrimeMapScreen()))),
                _buildAdminCard(
                  context,
                  'Generate Report',
                  Icons.picture_as_pdf,
                  Colors.purple,
                  () => ReportGenerator.generateAndPrintReport(reports),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatCard(String title, String value, Color color) {
    return Expanded(
      child: Card(
        color: color.withOpacity(0.1),
        child: Padding(
          padding: const EdgeInsets.all(12.0),
          child: Column(
            children: [
              Text(title, style: TextStyle(color: color, fontWeight: FontWeight.bold)),
              Text(value, style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: color)),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildAdminCard(BuildContext context, String title, IconData icon, Color color, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      child: Card(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12), side: BorderSide(color: color.withOpacity(0.5))),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 50, color: color),
            const SizedBox(height: 10),
            Text(title, textAlign: TextAlign.center, style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: color)),
          ],
        ),
      ),
    );
  }
}
