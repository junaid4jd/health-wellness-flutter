import 'dart:io';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import 'package:intl/intl.dart';
import 'package:health_wellness/models/health_reading_model.dart';
import 'package:health_wellness/models/user_model.dart';

class PdfExportService {
  static Future<void> exportHealthHistory({
    required UserModel user,
    required List<HealthReading> bpReadings,
    required List<HealthReading> sugarReadings,
  }) async {
    final pdf = pw.Document();

    // Add pages
    pdf.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(32),
        build: (pw.Context context) {
          return [
            // Header
            _buildHeader(user),
            pw.SizedBox(height: 20),
            pw.Divider(),
            pw.SizedBox(height: 20),

            // Summary
            _buildSummary(bpReadings, sugarReadings),
            pw.SizedBox(height: 30),

            // Blood Pressure Section
            if (bpReadings.isNotEmpty) ...[
              _buildSectionTitle('Blood Pressure History'),
              pw.SizedBox(height: 10),
              _buildBPTable(bpReadings),
              pw.SizedBox(height: 30),
            ],

            // Blood Sugar Section
            if (sugarReadings.isNotEmpty) ...[
              _buildSectionTitle('Blood Sugar History'),
              pw.SizedBox(height: 10),
              _buildSugarTable(sugarReadings),
            ],

            pw.SizedBox(height: 30),

            // Footer
            _buildFooter(),
          ];
        },
      ),
    );

    // Share or save the PDF
    await Printing.sharePdf(
      bytes: await pdf.save(),
      filename: 'health_history_${DateFormat('yyyyMMdd').format(
          DateTime.now())}.pdf',
    );
  }

  static pw.Widget _buildHeader(UserModel user) {
    return pw.Column(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: [
        pw.Text(
          'Health History Report',
          style: pw.TextStyle(
            fontSize: 28,
            fontWeight: pw.FontWeight.bold,
            color: PdfColors.blue,
          ),
        ),
        pw.SizedBox(height: 10),
        pw.Text(
          'Patient: ${user.name}',
          style: pw.TextStyle(fontSize: 16, fontWeight: pw.FontWeight.bold),
        ),
        pw.SizedBox(height: 5),
        pw.Row(
          children: [
            pw.Text('Age: ${user.age ?? 'N/A'}'),
            pw.SizedBox(width: 20),
            pw.Text('Gender: ${user.gender ?? 'N/A'}'),
            pw.SizedBox(width: 20),
            pw.Text('Blood Group: ${user.bloodGroup ?? 'N/A'}'),
          ],
        ),
        pw.SizedBox(height: 5),
        pw.Text(
          'Report Generated: ${DateFormat('MMMM d, yyyy • h:mm a').format(
              DateTime.now())}',
          style: const pw.TextStyle(fontSize: 12, color: PdfColors.grey),
        ),
      ],
    );
  }

  static pw.Widget _buildSummary(List<HealthReading> bpReadings,
      List<HealthReading> sugarReadings,) {
    final bpCount = bpReadings.length;
    final sugarCount = sugarReadings.length;

    // Calculate averages
    final avgSystolic = bpReadings.isNotEmpty
        ? bpReadings.map((r) => r.systolic ?? 0).reduce((a, b) => a + b) /
        bpCount
        : 0;
    final avgDiastolic = bpReadings.isNotEmpty
        ? bpReadings.map((r) => r.diastolic ?? 0).reduce((a, b) => a + b) /
        bpCount
        : 0;
    final avgGlucose = sugarReadings.isNotEmpty
        ? sugarReadings.map((r) => r.glucose ?? 0).reduce((a, b) => a + b) /
        sugarCount
        : 0;

    return pw.Container(
      padding: const pw.EdgeInsets.all(16),
      decoration: pw.BoxDecoration(
        color: PdfColors.blue50,
        borderRadius: pw.BorderRadius.circular(8),
      ),
      child: pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          pw.Text(
            'Summary',
            style: pw.TextStyle(
              fontSize: 18,
              fontWeight: pw.FontWeight.bold,
              color: PdfColors.blue900,
            ),
          ),
          pw.SizedBox(height: 10),
          pw.Row(
            mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
            children: [
              pw.Column(
                crossAxisAlignment: pw.CrossAxisAlignment.start,
                children: [
                  pw.Text('Total BP Readings: $bpCount'),
                  if (bpReadings.isNotEmpty) ...[
                    pw.SizedBox(height: 5),
                    pw.Text('Average BP: ${avgSystolic.toStringAsFixed(
                        0)}/${avgDiastolic.toStringAsFixed(0)} mmHg'),
                  ],
                ],
              ),
              pw.Column(
                crossAxisAlignment: pw.CrossAxisAlignment.start,
                children: [
                  pw.Text('Total Sugar Readings: $sugarCount'),
                  if (sugarReadings.isNotEmpty) ...[
                    pw.SizedBox(height: 5),
                    pw.Text('Average Sugar: ${avgGlucose.toStringAsFixed(
                        0)} mg/dL'),
                  ],
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }

  static pw.Widget _buildSectionTitle(String title) {
    return pw.Text(
      title,
      style: pw.TextStyle(
        fontSize: 20,
        fontWeight: pw.FontWeight.bold,
        color: PdfColors.blue800,
      ),
    );
  }

  static pw.Widget _buildBPTable(List<HealthReading> readings) {
    return pw.Table.fromTextArray(
      headerStyle: pw.TextStyle(
        fontWeight: pw.FontWeight.bold,
        color: PdfColors.white,
      ),
      headerDecoration: const pw.BoxDecoration(
        color: PdfColors.blue,
      ),
      cellAlignment: pw.Alignment.centerLeft,
      cellPadding: const pw.EdgeInsets.all(8),
      headers: [
        'Date & Time',
        'Systolic',
        'Diastolic',
        'Pulse',
        'Severity',
        'Notes'
      ],
      data: readings.map((reading) {
        return [
          DateFormat('MMM d, y\nh:mm a').format(reading.timestamp),
          '${reading.systolic ?? '-'}',
          '${reading.diastolic ?? '-'}',
          '${reading.pulse ?? '-'}',
          (reading.severity ?? 'Normal').toUpperCase(),
          reading.note ?? '-',
        ];
      }).toList(),
    );
  }

  static pw.Widget _buildSugarTable(List<HealthReading> readings) {
    return pw.Table.fromTextArray(
      headerStyle: pw.TextStyle(
        fontWeight: pw.FontWeight.bold,
        color: PdfColors.white,
      ),
      headerDecoration: const pw.BoxDecoration(
        color: PdfColors.blue,
      ),
      cellAlignment: pw.Alignment.centerLeft,
      cellPadding: const pw.EdgeInsets.all(8),
      headers: ['Date & Time', 'Glucose', 'Type', 'Severity', 'Notes'],
      data: readings.map((reading) {
        return [
          DateFormat('MMM d, y\nh:mm a').format(reading.timestamp),
          '${reading.glucose ?? '-'} mg/dL',
          reading.sugarType ?? '-',
          (reading.severity ?? 'Normal').toUpperCase(),
          reading.note ?? '-',
        ];
      }).toList(),
    );
  }

  static pw.Widget _buildFooter() {
    return pw.Column(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: [
        pw.Divider(),
        pw.SizedBox(height: 10),
        pw.Text(
          'Disclaimer: This report is for informational purposes only. Please consult with your healthcare provider for medical advice.',
          style: const pw.TextStyle(fontSize: 10, color: PdfColors.grey),
          textAlign: pw.TextAlign.center,
        ),
        pw.SizedBox(height: 5),
        pw.Text(
          'Generated by Health & Wellness App',
          style: const pw.TextStyle(fontSize: 10, color: PdfColors.grey),
          textAlign: pw.TextAlign.center,
        ),
      ],
    );
  }
}