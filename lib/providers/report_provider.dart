import 'package:flutter/material.dart';
import '../models/crime_report_model.dart';
import '../models/evidence_model.dart';
import '../models/investigation_note_model.dart';
import '../services/database_helper.dart';
import '../utils/notification_service.dart';

class ReportProvider with ChangeNotifier {
  List<CrimeReportModel> _reports = [];
  bool _isLoading = false;

  List<CrimeReportModel> get reports => _reports;
  bool get isLoading => _isLoading;

  Future<void> fetchCitizenReports(int citizenId) async {
    _isLoading = true;
    notifyListeners();
    _reports = await DatabaseHelper.instance.getReportsByCitizen(citizenId);
    _isLoading = false;
    notifyListeners();
  }

  Future<void> fetchOfficerReports(int officerId) async {
    _isLoading = true;
    notifyListeners();
    _reports = await DatabaseHelper.instance.getReportsByOfficer(officerId);
    _isLoading = false;
    notifyListeners();
  }

  Future<void> fetchAllReports() async {
    _isLoading = true;
    notifyListeners();
    _reports = await DatabaseHelper.instance.getAllReports();
    _isLoading = false;
    notifyListeners();
  }

  Future<bool> submitReport(CrimeReportModel report, List<String> imagePaths) async {
    try {
      final reportId = await DatabaseHelper.instance.createReport(report);
      for (var path in imagePaths) {
        await DatabaseHelper.instance.addEvidence(EvidenceModel(reportId: reportId, imagePath: path));
      }
      return true;
    } catch (e) {
      return false;
    }
  }

  Future<void> updateStatus(int reportId, String status) async {
    await DatabaseHelper.instance.updateReportStatus(reportId, status);
    NotificationService.showNotification(
      title: 'Case Status Updated',
      body: 'Report #$reportId status has been changed to $status',
    );
    fetchAllReports(); // Refresh for admin/police
  }

  Future<void> assignToOfficer(int reportId, int officerId) async {
    await DatabaseHelper.instance.assignOfficer(reportId, officerId);
    fetchAllReports();
  }

  Future<List<EvidenceModel>> getEvidence(int reportId) async {
    return await DatabaseHelper.instance.getEvidence(reportId);
  }

  Future<void> addInvestigationNote(InvestigationNoteModel note) async {
    await DatabaseHelper.instance.addNote(note);
    notifyListeners();
  }

  Future<List<InvestigationNoteModel>> getNotes(int reportId) async {
    return await DatabaseHelper.instance.getNotes(reportId);
  }
}
