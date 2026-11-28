import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

import '../models/booked_ticket.dart';
import 'ticket_pdf_icons.dart';
import 'ticket_pdf_style.dart';

class TicketPdfCodeCard {
  static pw.Widget build(BookedTicket ticket) => pw.Container(
    height: 108,
    padding: const pw.EdgeInsets.all(9),
    decoration: const pw.BoxDecoration(
      color: TicketPdfStyle.paleBlue,
      borderRadius: pw.BorderRadius.all(pw.Radius.circular(11)),
    ),
    child: pw.Row(
      children: [
        pw.Container(
          width: 98,
          height: 90,
          padding: const pw.EdgeInsets.all(5),
          decoration: const pw.BoxDecoration(
            color: PdfColors.white,
            borderRadius: pw.BorderRadius.all(pw.Radius.circular(8)),
          ),
          child: pw.BarcodeWidget(
            barcode: pw.Barcode.qrCode(),
            data: ticket.bookingId,
            width: 88,
            height: 80,
          ),
        ),
        pw.Container(
          width: 1,
          height: 82,
          margin: const pw.EdgeInsets.symmetric(horizontal: 10),
          color: const PdfColor(.82, .86, .94),
        ),
        pw.Expanded(
          child: pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            mainAxisAlignment: pw.MainAxisAlignment.center,
            children: [
              pw.Container(
                padding: const pw.EdgeInsets.symmetric(
                  horizontal: 7,
                  vertical: 3,
                ),
                decoration: const pw.BoxDecoration(
                  color: TicketPdfStyle.navy,
                  borderRadius: pw.BorderRadius.all(pw.Radius.circular(4)),
                ),
                child: pw.Row(
                  mainAxisSize: pw.MainAxisSize.min,
                  children: [
                    pw.SizedBox(
                      width: 10,
                      height: 10,
                      child: pw.FittedBox(child: TicketPdfIcons.draw('ticket')),
                    ),
                    pw.SizedBox(width: 4),
                    pw.Text(
                      'Booking ID',
                      style: const pw.TextStyle(
                        color: PdfColors.white,
                        fontSize: 8,
                      ),
                    ),
                  ],
                ),
              ),
              pw.SizedBox(height: 5),
              pw.Text(
                ticket.bookingId,
                style: pw.TextStyle(
                  color: TicketPdfStyle.deepNavy,
                  fontSize: 11,
                  fontWeight: pw.FontWeight.bold,
                ),
              ),
              pw.SizedBox(height: 6),
              pw.Container(height: 1, color: const PdfColor(.76, .82, .94)),
              pw.SizedBox(height: 5),
              pw.Row(
                crossAxisAlignment: pw.CrossAxisAlignment.center,
                children: [
                  TicketPdfIcons.draw('seat'),
                  pw.SizedBox(width: 6),
                  pw.Column(
                    crossAxisAlignment: pw.CrossAxisAlignment.start,
                    children: [
                      pw.Text(
                        'Seats',
                        style: const pw.TextStyle(
                          color: TicketPdfStyle.navy,
                          fontSize: 8,
                        ),
                      ),
                      pw.Text(
                        ticket.seats.join(', '),
                        style: pw.TextStyle(
                          color: TicketPdfStyle.deepNavy,
                          fontSize: 11,
                          fontWeight: pw.FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    ),
  );
}
