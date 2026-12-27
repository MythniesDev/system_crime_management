import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../models/crime_report_model.dart';
import '../providers/user_provider.dart';
import '../providers/report_provider.dart';
import 'map_location_screen.dart';

class ReportCrimeScreen extends StatefulWidget {
  const ReportCrimeScreen({super.key});

  @override
  State<ReportCrimeScreen> createState() => _ReportCrimeScreenState();
}

class _ReportCrimeScreenState extends State<ReportCrimeScreen> {
  final _formKey = GlobalKey<FormState>();
  final _descriptionController = TextEditingController();
  String _category = 'Theft';
  LatLng? _location;
  final List<XFile> _evidenceImages = [];
  final ImagePicker _picker = ImagePicker();

  final List<String> _categories = [
    'Theft', 'Robbery', 'Assault', 'Murder', 'Domestic Violence',
    'Drug Crime', 'Cybercrime', 'Fraud', 'Kidnapping', 'Other'
  ];

  Future<void> _pickImage() async {
    final XFile? image = await _picker.pickImage(source: ImageSource.gallery);
    if (image != null) {
      setState(() => _evidenceImages.add(image));
    }
  }

  Future<void> _selectLocation() async {
    final LatLng? result = await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const MapLocationScreen()),
    );
    if (result != null) {
      setState(() => _location = result);
    }
  }

  Future<void> _submit() async {
    if (_formKey.currentState!.validate() && _location != null) {
      final user = Provider.of<UserProvider>(context, listen: false).user!;
      final report = CrimeReportModel(
        citizenId: user.id!,
        category: _category,
        description: _descriptionController.text.trim(),
        latitude: _location!.latitude,
        longitude: _location!.longitude,
        status: 'Pending',
        timestamp: DateFormat('yyyy-MM-dd HH:mm').format(DateTime.now()),
      );

      final success = await Provider.of<ReportProvider>(context, listen: false)
          .submitReport(report, _evidenceImages.map((e) => e.path).toList());

      if (success) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Report submitted successfully')));
          Navigator.pop(context);
        }
      }
    } else if (_location == null) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Please select a location on the map')));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Report a Crime')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              DropdownButtonFormField<String>(
                value: _category,
                decoration: const InputDecoration(labelText: 'Crime Category', border: OutlineInputBorder()),
                items: _categories.map((c) => DropdownMenuItem(value: c, child: Text(c))).toList(),
                onChanged: (val) => setState(() => _category = val!),
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _descriptionController,
                decoration: const InputDecoration(labelText: 'Detailed Description', border: OutlineInputBorder()),
                maxLines: 5,
                validator: (value) => value!.isEmpty ? 'Enter description' : null,
              ),
              const SizedBox(height: 16),
              ListTile(
                title: Text(_location == null ? 'Select Location' : 'Location Selected'),
                subtitle: Text(_location == null ? 'Not specified' : '${_location!.latitude.toStringAsFixed(4)}, ${_location!.longitude.toStringAsFixed(4)}'),
                leading: const Icon(Icons.location_on, color: Colors.red),
                trailing: ElevatedButton(onPressed: _selectLocation, child: const Text('Map')),
              ),
              const Divider(),
              const Text('Evidence Images', style: TextStyle(fontWeight: FontWeight.bold)),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                children: [
                  ..._evidenceImages.map((img) => Stack(
                    children: [
                      Image.file(File(img.path), width: 80, height: 80, fit: BoxFit.cover),
                      Positioned(right: 0, child: GestureDetector(onTap: () => setState(() => _evidenceImages.remove(img)), child: const Icon(Icons.cancel, color: Colors.red))),
                    ],
                  )),
                  GestureDetector(
                    onTap: _pickImage,
                    child: Container(width: 80, height: 80, color: Colors.grey[300], child: const Icon(Icons.add_a_photo)),
                  ),
                ],
              ),
              const SizedBox(height: 32),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _submit,
                  style: ElevatedButton.styleFrom(backgroundColor: Colors.deepPurple, foregroundColor: Colors.white),
                  child: const Text('Submit Report'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
