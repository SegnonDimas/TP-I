import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import 'package:psycho_app/core/theme/app_colors.dart';
import '../../domain/entities/result.dart';
import 'package:intl/intl.dart';

class PdfService {
  static Future<void> generateUserPdf(Result result) async {
    final pdf = pw.Document();
    final dateStr = DateFormat('dd/MM/yyyy HH:mm').format(result.date);
    
    String _getPreference(String key) {
      switch (key) {
        case 'E': return 'Extraversion';
        case 'I': return 'Introversion';
        case 'S': return 'Sensation';
        case 'N': return 'Intuition';
        case 'T': return 'Pensée';
        case 'F': return 'Sentiment';
        case 'J': return 'Jugement';
        case 'P': return 'Perception';
        default: return '';
      }
    }

    pdf.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(32),
        header: (pw.Context context) => pw.Container(
          alignment: pw.Alignment.centerRight,
          margin: const pw.EdgeInsets.only(bottom: 10),
          child: pw.Text('Rapport MBTI - ${result.userName}', 
            style: pw.TextStyle(color: PdfColors.grey, fontSize: 10)),
        ),
        footer: (pw.Context context) => pw.Container(
          alignment: pw.Alignment.centerRight,
          margin: const pw.EdgeInsets.only(top: 10),
          child: pw.Text('Page ${context.pageNumber} sur ${context.pagesCount}', 
            style: pw.TextStyle(color: PdfColors.grey, fontSize: 10)),
        ),
        build: (pw.Context context) => [
          pw.Header(
            level: 0,
            child: pw.Row(
              mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
              children: [
                pw.Text('Rapport de Personnalité MBTI',
                    style: pw.TextStyle(fontSize: 24, fontWeight: pw.FontWeight.bold, color: PdfColors.blue900)),
                if (result.isMastercardScholar)
                  pw.Container(
                    padding: const pw.EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: pw.BoxDecoration(
                      color: PdfColors.orange,
                      borderRadius: pw.BorderRadius.circular(4),
                      border: pw.Border.all(color: PdfColors.deepOrange),
                    ),
                    child: pw.Text('Boursier Mastercard', 
                      style: pw.TextStyle(fontSize: 10, fontWeight: pw.FontWeight.bold, color: PdfColors.white)),
                  ),
              ],
            ),
          ),
          pw.SizedBox(height: 10),
          
          pw.Text('Informations du Patient', style: pw.TextStyle(fontSize: 18, fontWeight: pw.FontWeight.bold)),
          pw.Divider(thickness: 1, color: PdfColors.grey300),
          pw.SizedBox(height: 5),
          
          _buildInfoRow('Nom', result.userName),
          _buildInfoRow('Date', dateStr),
          _buildInfoRow('Type MBTI', result.mbtiType),
          _buildInfoRow('Code de validation', result.code),
          _buildInfoRow('Statut', result.status == 'completed' ? 'Complété' : 'Incomplet (Temps écoulé)'),
          
          if (result.whatsapp != null && result.whatsapp!.isNotEmpty)
            _buildInfoRow('WhatsApp', result.whatsapp!),
          if (result.email != null && result.email!.isNotEmpty)
            _buildInfoRow('Email', result.email!),
          if (result.profession != null && result.profession!.isNotEmpty)
            _buildInfoRow('Profession', result.profession!),
          if (result.cohort != null && result.cohort!.isNotEmpty)
            _buildInfoRow('Cohorte', result.cohort!),
          if (result.school != null && result.school!.isNotEmpty)
            _buildInfoRow('École', result.school!),
          
          pw.SizedBox(height: 20),
          pw.Text('Scores par dimension', style: pw.TextStyle(fontSize: 18, fontWeight: pw.FontWeight.bold)),
          pw.Divider(thickness: 1, color: PdfColors.grey300),
          pw.SizedBox(height: 7),
          
          ...result.scores.entries.map((e) => _buildPdfScoreBar(_getPreference(e.key) + ' (${e.key})', e.value)).toList(),
          
          if (result.additionalInfo != null && result.additionalInfo!.isNotEmpty) ...[
            pw.SizedBox(height: 20),
            pw.Text('Observations / Informations complémentaires', 
              style: pw.TextStyle(fontSize: 18, fontWeight: pw.FontWeight.bold)),
            pw.Divider(thickness: 1, color: PdfColors.grey300),
            pw.SizedBox(height: 5),
            pw.Text(result.additionalInfo!, style: const pw.TextStyle(fontSize: 12, lineSpacing: 2)),
          ],
          
          pw.Padding(
            padding: const pw.EdgeInsets.only(top: 20),
            child: pw.Align(
              alignment: pw.Alignment.centerRight,
              child: pw.Column(
                crossAxisAlignment: pw.CrossAxisAlignment.end,
                children: [
                  pw.Divider(),
                  pw.Text('Délivré par TP-I', style: pw.TextStyle(fontSize: 10, fontStyle: pw.FontStyle.italic)),
                ],
              ),
            ),
          ),
        ],
      ),
    );

    await Printing.sharePdf(
      bytes: await pdf.save(),
      filename: 'Resultat_MBTI_${result.userName.replaceAll(' ', '_')}.pdf',
    );
  }

  static pw.Widget _buildInfoRow(String label, String value) {
    return pw.Padding(
      padding: const pw.EdgeInsets.symmetric(vertical: 2),
      child: pw.Row(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          pw.SizedBox(width: 150, child: pw.Text('$label :', style: pw.TextStyle(fontWeight: pw.FontWeight.bold))),
          pw.Expanded(child: pw.Text(value)),
        ],
      ),
    );
  }

  static PdfColor _getPdfColor(String label) {
    if (label.contains('(E)')) return PdfColors.orange;
    if (label.contains('(I)')) return PdfColors.lightBlueAccent;
    if (label.contains('(S)')) return PdfColors.green700;
    if (label.contains('(N)')) return PdfColors.yellow;
    if (label.contains('(T)')) return PdfColors.blue800;
    if (label.contains('(F)')) return PdfColors.red;
    if (label.contains('(J)')) return PdfColors.purple;
    if (label.contains('(P)')) return PdfColors.lightGreen500;
    return PdfColors.grey;
  }

  static pw.Widget _buildPdfScoreBar(String label, int score) {
    final double progress = (score / 15).clamp(0.0, 1.0);
    final PdfColor color = _getPdfColor(label);

    return pw.Padding(
      padding: const pw.EdgeInsets.symmetric(vertical: 6),
      child: pw.Row(
        children: [
          pw.SizedBox(width: 100, child: pw.Text(label, style: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 10))),
          pw.SizedBox(width: 10),
          pw.Expanded(
            child: pw.Stack(
              alignment: pw.Alignment.centerLeft,
              children: [
                pw.Container(
                  height: 8,
                  decoration: pw.BoxDecoration(
                    color: PdfColors.grey200,
                    borderRadius: pw.BorderRadius.circular(6),
                  ),
                ),
                if (progress > 0)
                  pw.Row(
                    children: [
                      pw.Expanded(
                        flex: (progress * 1000).toInt(),
                        child: pw.Container(
                          height: 8,
                          decoration: pw.BoxDecoration(
                            color: color,
                            borderRadius: pw.BorderRadius.circular(6),
                          ),
                        ),
                      ),
                      pw.Expanded(
                        flex: ((1 - progress) * 1000).toInt(),
                        child: pw.SizedBox(),
                      ),
                    ],
                  ),
              ],
            ),
          ),
          pw.SizedBox(width: 15),
          pw.SizedBox(
            width: 20,
            child: pw.Text(score.toString(), style: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 10)),
          ),
        ],
      ),
    );
  }
}
