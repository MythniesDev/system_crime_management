import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';
import '../providers/user_provider.dart';
import 'login_screen.dart';
import 'report_crime_screen.dart';
import 'my_reports_screen.dart';
import 'profile_screen.dart';
import 'dart:io';

class CitizenDashboard extends StatelessWidget {
  const CitizenDashboard({super.key});

  Future<void> _makeEmergencyCall() async {
    final Uri launchUri = Uri(
      scheme: 'tel',
      path: '999', // Emergency number
    );
    if (await canLaunchUrl(launchUri)) {
      await launchUrl(launchUri);
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = Provider.of<UserProvider>(context).user;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Citizen Dashboard'),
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
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                CircleAvatar(
                  radius: 30,
                  backgroundImage: user?.profilePic != null ? FileImage(File(user!.profilePic!)) : null,
                  child: user?.profilePic == null ? const Icon(Icons.person) : null,
                ),
                const SizedBox(width: 15),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Welcome,', style: TextStyle(color: Colors.grey.shade600)),
                    Text(user?.name ?? 'Citizen', style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 30),
            Expanded(
              child: GridView.count(
                crossAxisCount: 2,
                crossAxisSpacing: 16,
                mainAxisSpacing: 16,
                children: [
                  _buildMenuCard(
                    context,
                    'Report Crime',
                    Icons.report_problem,
                    Colors.red,
                    () => Navigator.push(context, MaterialPageRoute(builder: (_) => const ReportCrimeScreen())),
                  ),
                  _buildMenuCard(
                    context,
                    'My Reports',
                    Icons.list_alt,
                    Colors.blue,
                    () => Navigator.push(context, MaterialPageRoute(builder: (_) => const MyReportsScreen())),
                  ),
                  _buildMenuCard(
                    context,
                    'Profile',
                    Icons.person,
                    Colors.green,
                    () => Navigator.push(context, MaterialPageRoute(builder: (_) => const ProfileScreen())),
                  ),
                  _buildMenuCard(
                    context,
                    'Emergency',
                    Icons.phone_in_talk,
                    Colors.orange,
                    _makeEmergencyCall,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMenuCard(BuildContext context, String title, IconData icon, Color color, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      child: Card(
        elevation: 4,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 50, color: color),
            const SizedBox(height: 10),
            Text(title, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w500)),
          ],
        ),
      ),
    );
  }
}
