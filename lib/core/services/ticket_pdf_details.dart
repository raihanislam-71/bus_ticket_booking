import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

import '../models/booked_ticket.dart';
import 'ticket_pdf_icons.dart';
import 'ticket_pdf_style.dart';

class TicketPdfDetails {
  static pw.Widget routeRow(String route) {
    var parts = route.split('→');
    if (parts.length == 1) parts = route.split('->');
    if (parts.length == 1) {
      parts = route.split(RegExp(r'\s+to\s+', caseSensitive: false));
    }
    parts = parts.map((part) => part.trim()).toList();
    return pw.Container(
      padding: const pw.EdgeInsets.symmetric(vertical: 5),
      decoration: const pw.BoxDecoration(
        border: pw.Border(
          bottom: pw.BorderSide(color: TicketPdfStyle.paleBlue, width: 1),
        ),
      ),
      child: pw.Row(
        children: [
          pw.Expanded(child: _routeLocation('pin', 'From', parts.first)),
          pw.Container(width: 1, height: 28, color: TicketPdfStyle.paleBlue),
          pw.SizedBox(width: 8),
          pw.Expanded(
            child: _routeLocation(
              'flag',
              'To',
              parts.length > 1 ? parts.last : '',
            ),
          ),
        ],
      ),
    );
  }

  static pw.Widget _routeLocation(String icon, String label, String place) =>
      pw.Row(
        children: [
          TicketPdfIcons.draw(icon),
          pw.SizedBox(width: 6),
          pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              pw.Text(
                label,
                style: const pw.TextStyle(
                  color: TicketPdfStyle.navy,
                  fontSize: 8,
                ),
              ),
              pw.Text(
                place,
                style: pw.TextStyle(
                  color: TicketPdfStyle.deepNavy,
                  fontSize: 11,
                  fontWeight: pw.FontWeight.bold,
                ),
              ),
            ],
          ),
        ],
      );

  static pw.Widget journeyRow(BookedTicket ticket) => pw.Row(
    children: [
      pw.Expanded(
        child: _journeyDetail(
          'calendar',
          'Date',
          _formatDate(ticket.createdAt),
        ),
      ),
      pw.Container(width: 1, height: 28, color: TicketPdfStyle.paleBlue),
      pw.SizedBox(width: 8),
      pw.Expanded(child: _journeyDetail('clock', 'Time', ticket.departureTime)),
    ],
  );

  static pw.Widget _journeyDetail(String icon, String label, String value) =>
      pw.Row(
        children: [
          TicketPdfIcons.draw(icon),
          pw.SizedBox(width: 6),
          pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              pw.Text(
                label,
                style: const pw.TextStyle(
                  color: TicketPdfStyle.navy,
                  fontSize: 8,
                ),
              ),
              pw.Text(
                value,
                style: pw.TextStyle(
                  color: TicketPdfStyle.deepNavy,
                  fontSize: 10,
                  fontWeight: pw.FontWeight.bold,
                ),
              ),
            ],
          ),
        ],
      );

  static pw.Widget boardingNote() => pw.Container(
    width: double.infinity,
    padding: const pw.EdgeInsets.symmetric(vertical: 7),
    decoration: const pw.BoxDecoration(
      color: TicketPdfStyle.paleBlue,
      borderRadius: pw.BorderRadius.all(pw.Radius.circular(8)),
    ),
    child: pw.Center(
      child: pw.Row(
        mainAxisAlignment: pw.MainAxisAlignment.center,
        children: [
          TicketPdfIcons.draw('info'),
          pw.SizedBox(width: 5),
          pw.Text(
            'Show this ticket at the boarding point.',
            style: const pw.TextStyle(
              color: TicketPdfStyle.deepNavy,
              fontSize: 8,
            ),
          ),
        ],
      ),
    ),
  );

  static pw.Widget footer() => pw.Container(
    width: double.infinity,
    padding: const pw.EdgeInsets.symmetric(vertical: 8),
    decoration: const pw.BoxDecoration(
      color: TicketPdfStyle.navy,
      borderRadius: pw.BorderRadius.only(
        bottomLeft: pw.Radius.circular(12),
        bottomRight: pw.Radius.circular(12),
      ),
    ),
    child: pw.Row(
      mainAxisAlignment: pw.MainAxisAlignment.center,
      children: [
        pw.Text(
          'Thank you for choosing ',
          style: const pw.TextStyle(color: PdfColors.white, fontSize: 8),
        ),
        pw.Text(
          'BusBook',
          style: pw.TextStyle(
            color: PdfColors.white,
            fontSize: 8,
            fontWeight: pw.FontWeight.bold,
            fontStyle: pw.FontStyle.italic,
          ),
        ),
        pw.SizedBox(width: 4),
        pw.SizedBox(
          width: 9,
          height: 9,
          child: pw.FittedBox(child: TicketPdfIcons.draw('heart')),
        ),
      ],
    ),
  );

  static String _formatDate(DateTime date) {
    const months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];
    return '${date.day} ${months[date.month - 1]} ${date.year}';
  }
}
