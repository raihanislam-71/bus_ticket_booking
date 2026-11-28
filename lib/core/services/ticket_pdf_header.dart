import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

import 'ticket_pdf_style.dart';

class TicketPdfHeader {
  static pw.Widget header({pw.ImageProvider? logoImage}) => pw.CustomPaint(
    painter: (canvas, size) {
      canvas
        ..setFillColor(TicketPdfStyle.navy)
        ..moveTo(0, 10)
        ..curveTo(size.x * .25, 20, size.x * .38, 0, size.x * .58, 8)
        ..curveTo(size.x * .78, 16, size.x * .88, 4, size.x, 10)
        ..lineTo(size.x, size.y - 10)
        ..curveTo(size.x, size.y - 4, size.x - 5, size.y, size.x - 12, size.y)
        ..lineTo(12, size.y)
        ..curveTo(5, size.y, 0, size.y - 5, 0, size.y - 12)
        ..closePath()
        ..fillPath();
      canvas
        ..setFillColor(const PdfColor(.12, .29, .57))
        ..drawRect(size.x - 110, 10, 74, 19)
        ..fillPath()
        ..setFillColor(TicketPdfStyle.navy)
        ..drawRect(size.x - 103, 15, 16, 9)
        ..drawRect(size.x - 84, 15, 16, 9)
        ..drawEllipse(size.x - 98, 10, 4, 4)
        ..drawEllipse(size.x - 48, 10, 4, 4)
        ..fillPath();
    },
    child: pw.Container(
      width: 304,
      height: 76,
      padding: const pw.EdgeInsets.fromLTRB(12, 10, 12, 14),
      child: pw.Row(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          pw.Padding(
            padding: const pw.EdgeInsets.only(top: 6),
            child: pw.Row(
              children: [
                _brandLogo(logoImage),
                pw.SizedBox(width: 8),
                pw.Container(width: 1, height: 30, color: PdfColors.white),
                pw.SizedBox(width: 8),
                pw.Column(
                  mainAxisAlignment: pw.MainAxisAlignment.center,
                  crossAxisAlignment: pw.CrossAxisAlignment.start,
                  children: [
                    pw.Text(
                      'BusBook',
                      style: pw.TextStyle(
                        color: PdfColors.white,
                        fontSize: 13,
                        fontWeight: pw.FontWeight.bold,
                      ),
                    ),
                    pw.Text(
                      'Travel Smart, Travel Better',
                      style: const pw.TextStyle(
                        color: PdfColors.white,
                        fontSize: 7,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          // pw.Spacer(),
          // _confirmedBadge(),
        ],
      ),
    ),
  );

  static pw.Widget _brandLogo(pw.ImageProvider? logoImage) {
    if (logoImage != null) {
      return pw.Container(
        width: 38,
        height: 30,
        padding: const pw.EdgeInsets.all(2),
        decoration: const pw.BoxDecoration(
          color: PdfColors.white,
          borderRadius: pw.BorderRadius.all(pw.Radius.circular(6)),
        ),
        child: pw.Image(logoImage, fit: pw.BoxFit.contain),
      );
    }
    return _fallbackBusLogo();
  }

  static pw.Widget _fallbackBusLogo() => pw.Container(
    width: 30,
    height: 30,
    padding: const pw.EdgeInsets.all(3),
    decoration: pw.BoxDecoration(
      border: pw.Border.all(color: PdfColors.white, width: 1.5),
      borderRadius: const pw.BorderRadius.all(pw.Radius.circular(5)),
    ),
    child: pw.Column(
      children: [
        pw.Container(height: 3, color: PdfColors.white),
        pw.Spacer(),
        pw.Row(
          mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
          children: [
            pw.Container(width: 7, height: 7, color: PdfColors.white),
            pw.Container(width: 7, height: 7, color: PdfColors.white),
          ],
        ),
        pw.SizedBox(height: 2),
        pw.Row(
          mainAxisAlignment: pw.MainAxisAlignment.spaceAround,
          children: [
            pw.Container(width: 4, height: 4, color: PdfColors.white),
            pw.Container(width: 4, height: 4, color: PdfColors.white),
          ],
        ),
      ],
    ),
  );

  // static pw.Widget _confirmedBadge() => pw.Container(
  //   padding: const pw.EdgeInsets.symmetric(horizontal: 12, vertical: 5),
  //   decoration: const pw.BoxDecoration(
  //     color: TicketPdfStyle.green,
  //     borderRadius: pw.BorderRadius.all(pw.Radius.circular(20)),
  //   ),
  //   child: pw.Row(
  //     mainAxisSize: pw.MainAxisSize.min,
  //     children: [
  //       pw.Container(
  //         width: 14,
  //         height: 14,
  //         alignment: pw.Alignment.center,
  //         decoration: const pw.BoxDecoration(
  //           color: PdfColors.white,
  //           shape: pw.BoxShape.circle,
  //         ),
  //         child: pw.CustomPaint(
  //           size: const PdfPoint(8, 7),
  //           painter: (canvas, _) => canvas
  //             ..setStrokeColor(TicketPdfStyle.green)
  //             ..setLineWidth(1.3)
  //             ..moveTo(0, 3.5)
  //             ..lineTo(2.5, 1)
  //             ..lineTo(8, 6)
  //             ..strokePath(),
  //         ),
  //       ),
  //       pw.SizedBox(width: 6),
  //       pw.Text(
  //         'Confirmed',
  //         style: pw.TextStyle(
  //           color: PdfColors.white,
  //           fontSize: 9,
  //           fontWeight: pw.FontWeight.bold,
  //         ),
  //       ),
  //     ],
  //   ),
  // );
}
