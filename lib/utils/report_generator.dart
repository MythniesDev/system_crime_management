import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import '../models/crime_report_model.dart';

class ReportGenerator {
  static Future<void> generateAndPrintReport(List<CrimeReportModel> reports) async {
    final pdf = pw.Document();

    pdf.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        build: (pw.Context context) {
          return [
            pw.Header(
              level: 0,
              child: pw.Row(
                mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                children: [
                  pw.Text('Crime Management System - Summary Report', style: pw.TextStyle(fontSize: 20, fontWeight: pw.FontWeight.bold)),
                  pw.Text(DateTime.now().toString().substring(0, 10)),
                ],
              ),
            ),
            pw.SizedBox(height: 20),
            pw.TableHelper.fromTextArray(
              context: context,
              headerStyle: pw.TextStyle(fontWeight: pw.FontWeight.bold),
              data: <List<String>>[
                <String>['ID', 'Category', 'Status', 'Date'],
                ...reports.map((report) => [
                      report.id.toString(),
                      report.category,
                      report.status,
                      report.timestamp.substring(0, 10),
                    ]),
              ],
            ),
            pw.SizedBox(height: 30),
            pw.Text('Statistical Summary:', style: pw.TextStyle(fontSize: 16, fontWeight: pw.FontWeight.bold)),
            pw.Bullet(text: 'Total Reports: ${reports.length}'),
            pw.Bullet(text: 'Solved Cases: ${reports.where((r) => r.status == 'Solved').length}'),
            pw.Bullet(text: 'Pending Cases: ${reports.where((r) => r.status == 'Pending').length}'),
            pw.Bullet(text: 'Under Investigation: ${reports.where((r) => r.status == 'Under Investigation').length}'),
          ];
        },
      ),
    );

    await Printing.layoutPdf(onLayout: (PdfPageFormat format) async => pdf.save());
  }
}
