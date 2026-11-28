import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

import 'ticket_pdf_style.dart';

class TicketPdfConfirmation {
  static pw.Widget build() => pw.Row(
    crossAxisAlignment: pw.CrossAxisAlignment.center,
    children: [
      pw.Expanded(
        child: pw.Column(
          crossAxisAlignment: pw.CrossAxisAlignment.start,
          children: [
            pw.Text(
              'Booking Status',
              style: const pw.TextStyle(
                color: TicketPdfStyle.navy,
                fontSize: 9,
              ),
            ),
            pw.SizedBox(height: 2),
            pw.Text(
              'Booking Confirmed!',
              style: pw.TextStyle(
                color: TicketPdfStyle.deepNavy,
                fontSize: 17,
                fontWeight: pw.FontWeight.bold,
              ),
            ),
            pw.Text(
              'Your ticket has been booked successfully.',
              style: const pw.TextStyle(
                color: TicketPdfStyle.navy,
                fontSize: 8,
              ),
            ),
          ],
        ),
      ),
      pw.Stack(
        alignment: pw.Alignment.center,
        children: [
          pw.CustomPaint(
            size: const PdfPoint(48, 48),
            painter: (canvas, _) => canvas
              ..setStrokeColor(TicketPdfStyle.green)
              ..setLineWidth(1.4)
              ..moveTo(24, 43)
              ..lineTo(24, 48)
              ..moveTo(40, 40)
              ..lineTo(44, 44)
              ..moveTo(44, 24)
              ..lineTo(48, 24)
              ..moveTo(40, 8)
              ..lineTo(44, 4)
              ..strokePath(),
          ),
          pw.Container(
            width: 36,
            height: 36,
            alignment: pw.Alignment.center,
            decoration: const pw.BoxDecoration(
              color: TicketPdfStyle.green,
              shape: pw.BoxShape.circle,
            ),
            child: pw.CustomPaint(
              size: const PdfPoint(18, 14),
              painter: (canvas, _) => canvas
                ..setStrokeColor(PdfColors.white)
                ..setLineWidth(2.5)
                ..moveTo(1, 7)
                ..lineTo(6, 2)
                ..lineTo(17, 13)
                ..strokePath(),
            ),
          ),
        ],
      ),
    ],
  );
}
