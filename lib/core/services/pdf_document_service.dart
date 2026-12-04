import 'dart:typed_data';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import '../../features/finance/domain/fee_challan_model.dart';
import '../../features/examinations/domain/report_card_model.dart';
import '../../features/staff/domain/payroll_model.dart';
import '../../features/students/domain/student_model.dart';

class PdfDocumentService {
  /// Generates the Official 3-Copy Fee Challan (Bank / School / Student)
  static Future<Uint8List> generateFeeChallanPdf(FeeChallanModel challan) async {
    final pdf = pw.Document();

    pdf.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.a4.landscape,
        margin: const pw.EdgeInsets.all(20),
        build: (pw.Context context) {
          return pw.Row(
            mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
            children: [
              _buildChallanCopy('BANK COPY', challan),
              pw.SizedBox(width: 12),
              _buildChallanCopy('INSTITUTION COPY', challan),
              pw.SizedBox(width: 12),
              _buildChallanCopy('STUDENT / PARENT COPY', challan),
            ],
          );
        },
      ),
    );

    return pdf.save();
  }

  static pw.Widget _buildChallanCopy(String copyName, FeeChallanModel challan) {
    return pw.Container(
      width: 245,
      padding: const pw.EdgeInsets.all(12),
      decoration: pw.BoxDecoration(
        border: pw.Border.all(color: PdfColors.blueGrey800, width: 1),
        borderRadius: const pw.BorderRadius.all(pw.Radius.circular(6)),
      ),
      child: pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.stretch,
        children: [
          pw.Container(
            padding: const pw.EdgeInsets.symmetric(vertical: 3),
            color: PdfColors.blueGrey100,
            child: pw.Text(
              copyName,
              textAlign: pw.TextAlign.center,
              style: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 9),
            ),
          ),
          pw.SizedBox(height: 6),
          pw.Text(
            'Govt. Central Model School, Lahore',
            textAlign: pw.TextAlign.center,
            style: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 10),
          ),
          pw.Text(
            'Habib Bank Limited (HBL) Lower Mall Branch',
            textAlign: pw.TextAlign.center,
            style: const pw.TextStyle(fontSize: 8, color: PdfColors.grey700),
          ),
          pw.Text(
            'A/C: 0142-79014528-03',
            textAlign: pw.TextAlign.center,
            style: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 8),
          ),
          pw.Divider(height: 10),

          _buildChallanRow('Challan #', challan.challanNumber),
          _buildChallanRow('Roll Number', challan.rollNumber),
          _buildChallanRow('GR Number', challan.grNumber),
          _buildChallanRow('Student', challan.studentName),
          _buildChallanRow('Class & Sec', '${challan.grade}-${challan.section}'),
          _buildChallanRow('Billing Month', challan.monthYear),
          _buildChallanRow('Due Date', challan.dueDate),
          pw.Divider(height: 8),

          ...challan.items.map((it) => pw.Row(
                mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                children: [
                  pw.Text(it.head, style: const pw.TextStyle(fontSize: 8)),
                  pw.Text('PKR ${it.amount.toInt()}', style: const pw.TextStyle(fontSize: 8)),
                ],
              )),
          pw.Divider(height: 8),

          pw.Row(
            mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
            children: [
              pw.Text('Net Payable on/before Due Date:', style: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 8)),
              pw.Text('PKR ${challan.subTotal.toInt()}', style: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 9)),
            ],
          ),
          pw.Row(
            mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
            children: [
              pw.Text('Late Fee Surcharge:', style: const pw.TextStyle(fontSize: 8, color: PdfColors.grey700)),
              pw.Text('PKR ${challan.lateFee.toInt()}', style: const pw.TextStyle(fontSize: 8, color: PdfColors.grey700)),
            ],
          ),
          pw.Row(
            mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
            children: [
              pw.Text('Total After Due Date:', style: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 8)),
              pw.Text('PKR ${challan.totalPayableAfterDueDate.toInt()}', style: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 9)),
            ],
          ),
          pw.Spacer(),

          pw.Row(
            mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
            children: [
              pw.Text('Cashier Stamp', style: const pw.TextStyle(fontSize: 7, color: PdfColors.grey700)),
              pw.Text('Authorized Officer', style: const pw.TextStyle(fontSize: 7, color: PdfColors.grey700)),
            ],
          ),
        ],
      ),
    );
  }

  static pw.Widget _buildChallanRow(String label, String val) {
    return pw.Padding(
      padding: const pw.EdgeInsets.symmetric(vertical: 1.5),
      child: pw.Row(
        mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
        children: [
          pw.Text(label, style: const pw.TextStyle(fontSize: 8, color: PdfColors.grey700)),
          pw.Text(val, style: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 8)),
        ],
      ),
    );
  }

  /// Generates the Official Student Report Card Gazette PDF
  static Future<Uint8List> generateReportCardPdf(StudentReportCard reportCard) async {
    final pdf = pw.Document();

    pdf.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(32),
        build: (pw.Context context) {
          return pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.stretch,
            children: [
              // Header
              pw.Text(
                'GOVT. CENTRAL MODEL SCHOOL, LAHORE',
                textAlign: pw.TextAlign.center,
                style: pw.TextStyle(fontSize: 18, fontWeight: pw.FontWeight.bold, color: PdfColors.indigo900),
              ),
              pw.Text(
                'EXAMINATIONS & EVALUATION BRANCH',
                textAlign: pw.TextAlign.center,
                style: pw.TextStyle(fontSize: 11, fontWeight: pw.FontWeight.bold, letterSpacing: 0.5),
              ),
              pw.Text(
                'Official Term Examination Result Gazette • ${reportCard.term}',
                textAlign: pw.TextAlign.center,
                style: const pw.TextStyle(fontSize: 10, color: PdfColors.grey700),
              ),
              pw.Divider(height: 20),

              // Student Particulars Box
              pw.Container(
                padding: const pw.EdgeInsets.all(12),
                decoration: pw.BoxDecoration(
                  color: PdfColors.grey100,
                  borderRadius: const pw.BorderRadius.all(pw.Radius.circular(6)),
                ),
                child: pw.Row(
                  mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                  children: [
                    pw.Column(
                      crossAxisAlignment: pw.CrossAxisAlignment.start,
                      children: [
                        pw.Text('Student Name: ${reportCard.studentName}', style: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 11)),
                        pw.Text('Roll Number: ${reportCard.rollNumber}', style: const pw.TextStyle(fontSize: 10)),
                        pw.Text('General Register (GR) #: ${reportCard.grNumber}', style: const pw.TextStyle(fontSize: 10)),
                      ],
                    ),
                    pw.Column(
                      crossAxisAlignment: pw.CrossAxisAlignment.end,
                      children: [
                        pw.Text('Class & Section: ${reportCard.grade}-${reportCard.section}', style: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 11)),
                        pw.Text('Class Position: ${reportCard.classPosition}', style: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 10, color: PdfColors.indigo900)),
                        pw.Text('Attendance: ${reportCard.attendancePercentage}%', style: const pw.TextStyle(fontSize: 10)),
                      ],
                    ),
                  ],
                ),
              ),
              pw.SizedBox(height: 18),

              // Marks Table
              pw.TableHelper.fromTextArray(
                headers: ['Subject', 'Maximum Marks', 'Obtained Marks', 'Percentage', 'Letter Grade', 'Remarks'],
                headerStyle: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 9, color: PdfColors.white),
                headerDecoration: const pw.BoxDecoration(color: PdfColors.indigo900),
                cellStyle: const pw.TextStyle(fontSize: 9),
                data: reportCard.subjectMarks.map((sm) {
                  return [
                    sm.subjectName,
                    sm.totalMarks.toInt().toString(),
                    sm.obtainedMarks.toInt().toString(),
                    '${sm.percentage.toStringAsFixed(1)}%',
                    sm.letterGrade,
                    sm.remarks ?? '-',
                  ];
                }).toList(),
              ),
              pw.SizedBox(height: 16),

              // Grand Total Box
              pw.Container(
                padding: const pw.EdgeInsets.all(12),
                decoration: pw.BoxDecoration(
                  border: pw.Border.all(color: PdfColors.indigo900, width: 1.5),
                  borderRadius: const pw.BorderRadius.all(pw.Radius.circular(6)),
                ),
                child: pw.Row(
                  mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                  children: [
                    pw.Text(
                      'Grand Total: ${reportCard.totalObtained.toInt()} / ${reportCard.grandTotal.toInt()} (${reportCard.overallPercentage.toStringAsFixed(1)}%)',
                      style: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 12),
                    ),
                    pw.Text(
                      'Final Grade: ${reportCard.overallGrade}',
                      style: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 14, color: PdfColors.indigo900),
                    ),
                  ],
                ),
              ),
              pw.SizedBox(height: 14),
              pw.Text('Principal\'s Assessment Remarks: "${reportCard.generalRemarks}"', style: pw.TextStyle(fontSize: 10, fontStyle: pw.FontStyle.italic)),
              pw.Spacer(),

              // Signatures
              pw.Row(
                mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                children: [
                  pw.Column(
                    children: [
                      pw.Container(width: 140, height: 1, color: PdfColors.black),
                      pw.SizedBox(height: 4),
                      pw.Text('Class Teacher', style: const pw.TextStyle(fontSize: 9)),
                    ],
                  ),
                  pw.Column(
                    children: [
                      pw.Container(width: 140, height: 1, color: PdfColors.black),
                      pw.SizedBox(height: 4),
                      pw.Text('Examination Controller', style: const pw.TextStyle(fontSize: 9)),
                    ],
                  ),
                  pw.Column(
                    children: [
                      pw.Container(width: 140, height: 1, color: PdfColors.black),
                      pw.SizedBox(height: 4),
                      pw.Text('Principal (Prof. Tariq Mahmood)', style: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 9)),
                    ],
                  ),
                ],
              ),
            ],
          );
        },
      ),
    );

    return pdf.save();
  }

  /// Generates the Official Staff Salary Slip PDF
  static Future<Uint8List> generatePayslipPdf(PayrollRecord payroll) async {
    final pdf = pw.Document();

    pdf.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(32),
        build: (pw.Context context) {
          return pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.stretch,
            children: [
              pw.Text(
                'GOVT. CENTRAL MODEL SCHOOL, LAHORE',
                textAlign: pw.TextAlign.center,
                style: pw.TextStyle(fontSize: 18, fontWeight: pw.FontWeight.bold, color: PdfColors.indigo900),
              ),
              pw.Text(
                'OFFICE OF THE BURSAR • SALARY DISBURSAL SLIP',
                textAlign: pw.TextAlign.center,
                style: pw.TextStyle(fontSize: 11, fontWeight: pw.FontWeight.bold),
              ),
              pw.Text('Disbursal Month: ${payroll.monthYear}', textAlign: pw.TextAlign.center, style: const pw.TextStyle(fontSize: 10)),
              pw.Divider(height: 20),

              _buildChallanRow('Employee / Faculty Name', payroll.staffName),
              _buildChallanRow('Staff ID', payroll.staffId),
              _buildChallanRow('Designation', payroll.designation),
              _buildChallanRow('Department', payroll.department),
              if (payroll.paymentReference != null)
                _buildChallanRow('Bank Transfer Reference', payroll.paymentReference!),
              pw.Divider(height: 14),

              pw.Row(
                mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                children: [
                  pw.Text('Basic Monthly Pay', style: const pw.TextStyle(fontSize: 11)),
                  pw.Text('PKR ${payroll.basicSalary.toInt()}', style: const pw.TextStyle(fontSize: 11)),
                ],
              ),
              pw.Row(
                mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                children: [
                  pw.Text('Allowances & Benefits (+)', style: const pw.TextStyle(fontSize: 11, color: PdfColors.green800)),
                  pw.Text('PKR ${payroll.allowances.toInt()}', style: const pw.TextStyle(fontSize: 11, color: PdfColors.green800)),
                ],
              ),
              pw.Row(
                mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                children: [
                  pw.Text('Taxes & Deductions (-)', style: const pw.TextStyle(fontSize: 11, color: PdfColors.red800)),
                  pw.Text('PKR ${payroll.deductions.toInt()}', style: const pw.TextStyle(fontSize: 11, color: PdfColors.red800)),
                ],
              ),
              pw.Divider(height: 14),

              pw.Container(
                padding: const pw.EdgeInsets.all(12),
                color: PdfColors.grey100,
                child: pw.Row(
                  mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                  children: [
                    pw.Text('NET DISBURSAL AMOUNT:', style: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 13)),
                    pw.Text('PKR ${payroll.netDisbursed.toInt()}', style: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 15, color: PdfColors.green900)),
                  ],
                ),
              ),
              pw.Spacer(),

              pw.Row(
                mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                children: [
                  pw.Text('Prepared by: Bursar', style: const pw.TextStyle(fontSize: 9)),
                  pw.Text('Verified by: Principal', style: const pw.TextStyle(fontSize: 9)),
                  pw.Text('Authorized by: Owner / Board', style: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 9)),
                ],
              ),
            ],
          );
        },
      ),
    );

    return pdf.save();
  }

  /// Generates the Student Identity Card PDF
  static Future<Uint8List> generateStudentIDCardPdf(StudentModel student) async {
    final pdf = pw.Document();

    pdf.addPage(
      pw.Page(
        pageFormat: const PdfPageFormat(85.6 * PdfPageFormat.mm, 53.98 * PdfPageFormat.mm), // Standard CR80 card size
        margin: const pw.EdgeInsets.all(10),
        build: (pw.Context context) {
          return pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.stretch,
            children: [
              pw.Container(
                padding: const pw.EdgeInsets.symmetric(vertical: 2),
                color: PdfColors.indigo900,
                child: pw.Text(
                  'Govt. Central Model School, Lahore',
                  textAlign: pw.TextAlign.center,
                  style: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 8, color: PdfColors.white),
                ),
              ),
              pw.SizedBox(height: 4),
              pw.Row(
                children: [
                  pw.Container(
                    width: 36,
                    height: 42,
                    decoration: pw.BoxDecoration(
                      border: pw.Border.all(color: PdfColors.grey400),
                    ),
                    child: pw.Center(child: pw.Text('PHOTO', style: const pw.TextStyle(fontSize: 6, color: PdfColors.grey))),
                  ),
                  pw.SizedBox(width: 8),
                  pw.Expanded(
                    child: pw.Column(
                      crossAxisAlignment: pw.CrossAxisAlignment.start,
                      children: [
                        pw.Text(student.fullName, style: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 9)),
                        pw.Text('Roll No: ${student.rollNumber}', style: const pw.TextStyle(fontSize: 7)),
                        pw.Text('GR #: ${student.grNumber}', style: const pw.TextStyle(fontSize: 7)),
                        pw.Text('Class: ${student.grade}-${student.section}', style: const pw.TextStyle(fontSize: 7)),
                        pw.Text('Blood Group: ${student.bloodGroup}', style: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 7, color: PdfColors.red900)),
                      ],
                    ),
                  ),
                ],
              ),
              pw.Spacer(),
              pw.Text('Emergency Contact: ${student.emergencyContact}', style: const pw.TextStyle(fontSize: 6)),
              pw.Text('Valid for Academic Session ${student.academicSession}', style: const pw.TextStyle(fontSize: 6, color: PdfColors.grey700)),
            ],
          );
        },
      ),
    );

    return pdf.save();
  }
}
