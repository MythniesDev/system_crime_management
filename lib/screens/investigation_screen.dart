import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import '../models/crime_report_model.dart';
import '../models/investigation_note_model.dart';
import '../models/evidence_model.dart';
import '../providers/user_provider.dart';
import '../providers/report_provider.dart';
import 'dart:io';

class InvestigationScreen extends StatefulWidget {
  final CrimeReportModel report;
  const InvestigationScreen({super.key, required this.report});

  @override
  State<InvestigationScreen> createState() => _InvestigationScreenState();
}

class _InvestigationScreenState extends State<InvestigationScreen> {
  final _noteController = TextEditingController();
  late String _status;

  @override
  void initState() {
    super.initState();
    _status = widget.report.status;
  }

  Future<void> _updateStatus(String? newStatus) async {
    if (newStatus != null) {
      await Provider.of<ReportProvider>(context, listen: false).updateStatus(widget.report.id!, newStatus);
      setState(() => _status = newStatus);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Status updated to $newStatus')));
      }
    }
  }

  Future<void> _addNote() async {
    if (_noteController.text.isNotEmpty) {
      final officerId = Provider.of<UserProvider>(context, listen: false).user!.id!;
      final note = InvestigationNoteModel(
        reportId: widget.report.id!,
        officerId: officerId,
        noteText: _noteController.text.trim(),
        timestamp: DateFormat('yyyy-MM-dd HH:mm').format(DateTime.now()),
      );
      await Provider.of<ReportProvider>(context, listen: false).addInvestigationNote(note);
      _noteController.clear();
      setState(() {});
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Case Investigation')),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header Section
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              color: Colors.deepPurple,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(widget.report.category, style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Colors.white)),
                  const SizedBox(height: 4),
                  Text('Report ID: #${widget.report.id}', style: const TextStyle(color: Colors.white70)),
                  Text('Date: ${widget.report.timestamp}', style: const TextStyle(color: Colors.white70)),
                ],
              ),
            ),

            Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Crime Description', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 8),
                  Text(widget.report.description, style: const TextStyle(fontSize: 16)),
                  const Divider(height: 32),

                  const Text('Crime Scene Location', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 8),
                  SizedBox(
                    height: 250,
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(12),
                      child: FlutterMap(
                        options: MapOptions(
                          initialCenter: LatLng(widget.report.latitude, widget.report.longitude),
                          initialZoom: 15,
                        ),
                        children: [
                          TileLayer(
                            urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                            userAgentPackageName: 'com.example.system_crime_management',
                          ),
                          MarkerLayer(
                            markers: [
                              Marker(
                                point: LatLng(widget.report.latitude, widget.report.longitude),
                                width: 50,
                                height: 50,
                                child: const Icon(Icons.location_on, color: Colors.red, size: 40),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                  const Divider(height: 32),

                  const Text('Evidence Images', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 8),
                  FutureBuilder<List<EvidenceModel>>(
                    future: Provider.of<ReportProvider>(context, listen: false).getEvidence(widget.report.id!),
                    builder: (context, snapshot) {
                      if (!snapshot.hasData) return const CircularProgressIndicator();
                      if (snapshot.data!.isEmpty) return const Text('No evidence uploaded.');
                      return SizedBox(
                        height: 100,
                        child: ListView.builder(
                          scrollDirection: Axis.horizontal,
                          itemCount: snapshot.data!.length,
                          itemBuilder: (context, index) {
                            return Padding(
                              padding: const EdgeInsets.only(right: 8.0),
                              child: ClipRRect(
                                borderRadius: BorderRadius.circular(8),
                                child: Image.file(File(snapshot.data![index].imagePath), width: 100, height: 100, fit: BoxFit.cover),
                              ),
                            );
                          },
                        ),
                      );
                    },
                  ),
                  const Divider(height: 32),

                  const Text('Update Case Status', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 8),
                  DropdownButtonFormField<String>(
                    value: _status,
                    decoration: const InputDecoration(border: OutlineInputBorder()),
                    items: ['Under Investigation', 'Solved', 'Closed'].map((s) => DropdownMenuItem(value: s, child: Text(s))).toList(),
                    onChanged: _updateStatus,
                  ),
                  const Divider(height: 32),

                  const Text('Investigation Notes', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 8),
                  FutureBuilder<List<InvestigationNoteModel>>(
                    future: Provider.of<ReportProvider>(context, listen: false).getNotes(widget.report.id!),
                    builder: (context, snapshot) {
                      if (!snapshot.hasData) return const CircularProgressIndicator();
                      if (snapshot.data!.isEmpty) return const Text('No notes yet.');
                      return Column(
                        children: snapshot.data!.map((note) => Card(
                          child: ListTile(
                            title: Text(note.noteText),
                            subtitle: Text(note.timestamp),
                            leading: const Icon(Icons.note),
                          ),
                        )).toList(),
                      );
                    },
                  ),
                  const SizedBox(height: 16),
                  TextField(
                    controller: _noteController,
                    decoration: InputDecoration(
                      hintText: 'Add an investigation note...',
                      border: const OutlineInputBorder(),
                      suffixIcon: IconButton(icon: const Icon(Icons.send), onPressed: _addNote),
                    ),
                    maxLines: 2,
                  ),
                  const SizedBox(height: 32),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
