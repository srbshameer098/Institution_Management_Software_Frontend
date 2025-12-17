import 'package:url_launcher/url_launcher.dart';

class ReceiptPdfService {
  // For Windows build, backend runs on same machine
  static const String _baseUrl = 'http://localhost:8080';

  static Future<void> openReceiptPdf(int paymentId) async {
    final url = '$_baseUrl/fee/receipt/$paymentId/pdf';
    final uri = Uri.parse(url);

    final can = await canLaunchUrl(uri);
    if (!can) {
      throw Exception('Cannot launch URL: $url');
    }

    final ok = await launchUrl(
      uri,
      mode: LaunchMode.externalApplication, // open in default PDF viewer / browser
    );

    if (!ok) {
      throw Exception('Failed to open receipt PDF: $url');
    }
  }
}
