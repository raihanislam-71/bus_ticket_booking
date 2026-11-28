import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

import 'ticket_pdf_style.dart';

class TicketPdfIcons {
  static pw.Widget draw(String type) => pw.CustomPaint(
    size: const PdfPoint(14, 14),
    painter: (canvas, _) {
      canvas
        ..setStrokeColor(TicketPdfStyle.navy)
        ..setFillColor(TicketPdfStyle.navy)
        ..setLineWidth(1.3);
      if (type == 'pin') {
        canvas
          ..moveTo(7, 1)
          ..curveTo(4, 4.5, 2.5, 6.8, 2.5, 9)
          ..curveTo(2.5, 11.6, 4.5, 13.5, 7, 13.5)
          ..curveTo(9.5, 13.5, 11.5, 11.6, 11.5, 9)
          ..curveTo(11.5, 6.8, 10, 4.5, 7, 1)
          ..closePath()
          ..fillPath()
          ..setFillColor(PdfColors.white)
          ..drawEllipse(7, 9, 1.8, 1.8)
          ..fillPath();
      } else if (type == 'flag') {
        canvas
          ..moveTo(2.5, 1)
          ..lineTo(3.5, 13)
          ..strokePath()
          ..drawRect(3.5, 7, 3, 2.8)
          ..drawRect(9.5, 7, 3, 2.8)
          ..drawRect(6.5, 9.8, 3, 2.8)
          ..fillPath()
          ..drawRect(3.5, 7, 9, 5.6)
          ..strokePath();
      } else if (type == 'seat') {
        canvas
          ..drawRect(3, 6.5, 7, 6)
          ..fillPath()
          ..drawRect(2.5, 4.5, 9, 2.5)
          ..fillPath()
          ..moveTo(3.5, 4.5)
          ..lineTo(3, 1.5)
          ..moveTo(10.5, 4.5)
          ..lineTo(11, 1.5)
          ..strokePath();
      } else if (type == 'ticket') {
        canvas
          ..setStrokeColor(PdfColors.white)
          ..setFillColor(PdfColors.white)
          ..setLineWidth(1.0)
          ..drawRect(1.5, 3.5, 11, 7)
          ..strokePath()
          ..moveTo(5.5, 3.5)
          ..lineTo(5.5, 10.5)
          ..strokePath();
      } else if (type == 'heart') {
        canvas
          ..setStrokeColor(const PdfColor(0.55, 0.78, 1.0))
          ..setLineWidth(1.1)
          ..moveTo(7, 2.5)
          ..curveTo(2.5, 5.5, 2, 9.5, 4.5, 11)
          ..curveTo(5.8, 11.8, 6.8, 10.8, 7, 9.8)
          ..curveTo(7.2, 10.8, 8.2, 11.8, 9.5, 11)
          ..curveTo(12, 9.5, 11.5, 5.5, 7, 2.5)
          ..strokePath();
      } else if (type == 'clock') {
        canvas
          ..drawEllipse(7, 7, 5.5, 5.5)
          ..strokePath()
          ..moveTo(7, 7)
          ..lineTo(7, 10)
          ..moveTo(7, 7)
          ..lineTo(10, 6)
          ..strokePath();
      } else if (type == 'calendar') {
        canvas
          ..drawRect(1, 2, 12, 10)
          ..strokePath()
          ..moveTo(1, 9)
          ..lineTo(13, 9)
          ..moveTo(4, 13)
          ..lineTo(4, 10)
          ..moveTo(10, 13)
          ..lineTo(10, 10)
          ..strokePath();
      } else {
        canvas
          ..drawEllipse(7, 7, 5.5, 5.5)
          ..fillPath()
          ..setFillColor(PdfColors.white)
          ..setStrokeColor(PdfColors.white)
          ..drawEllipse(7, 10, .8, .8)
          ..fillPath()
          ..moveTo(7, 8)
          ..lineTo(7, 4)
          ..strokePath();
      }
    },
  );
}
