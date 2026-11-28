import 'package:flutter/services.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

import '../constants/app_assets.dart';
import '../models/booked_ticket.dart';
import 'ticket_pdf_code_card.dart';
import 'ticket_pdf_confirmation.dart';
import 'ticket_pdf_details.dart';
import 'ticket_pdf_header.dart';
import 'ticket_pdf_style.dart';

class TicketDocumentService {
  Future<Uint8List> createPdf(BookedTicket ticket) async {
    final logoImage = await _loadAppLogo();
    final document = pw.Document();
    document.addPage(
      pw.Page(
        pageFormat: const PdfPageFormat(324, 432),
        margin: const pw.EdgeInsets.all(10),
        build: (_) => pw.Container(
          decoration: pw.BoxDecoration(
            color: PdfColors.white,
            borderRadius: const pw.BorderRadius.all(pw.Radius.circular(12)),
            border: pw.Border.all(color: TicketPdfStyle.paleBlue, width: 1),
          ),
          child: pw.Column(
            children: [
              TicketPdfHeader.header(logoImage: logoImage),
              pw.Padding(
                padding: const pw.EdgeInsets.fromLTRB(12, 6, 12, 8),
                child: pw.Column(
                  children: [
                    TicketPdfConfirmation.build(),
                    pw.SizedBox(height: 6),
                    TicketPdfCodeCard.build(ticket),
                    pw.SizedBox(height: 6),
                    TicketPdfDetails.routeRow(ticket.route),
                    pw.SizedBox(height: 5),
                    TicketPdfDetails.journeyRow(ticket),
                    pw.SizedBox(height: 7),
                    TicketPdfDetails.boardingNote(),
                  ],
                ),
              ),
              pw.Spacer(),
              TicketPdfDetails.footer(),
            ],
          ),
        ),
      ),
    );
    return document.save();
  }

  Future<pw.ImageProvider?> _loadAppLogo() async {
    try {
      final data = await rootBundle.load(AppAssets.appLogo);
      return pw.MemoryImage(data.buffer.asUint8List());
    } catch (_) {
      return null;
    }
  }
}
