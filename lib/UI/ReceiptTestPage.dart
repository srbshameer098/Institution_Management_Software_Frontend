import 'package:flutter/material.dart';
import '../network/receipt_pdf_service.dart';

class ReceiptTestPage extends StatefulWidget {
  const ReceiptTestPage({super.key});

  @override
  State<ReceiptTestPage> createState() => _ReceiptTestPageState();
}

class _ReceiptTestPageState extends State<ReceiptTestPage> {
  final _controller = TextEditingController();
  bool _loading = false;

  Future<void> _openPdf() async {
    final text = _controller.text.trim();
    if (text.isEmpty) return;

    final id = int.tryParse(text);
    if (id == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Enter a valid numeric payment ID')),
      );
      return;
    }

    setState(() => _loading = true);
    try {
      await ReceiptPdfService.openReceiptPdf(id);
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to open PDF: $e')),
      );
    } finally {
      setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Receipt PDF Test')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            TextField(
              controller: _controller,
              decoration: const InputDecoration(
                labelText: 'Payment ID',
                hintText: 'Enter fee_payment ID (from DB/Postman)',
              ),
              keyboardType: TextInputType.number,
            ),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: _loading ? null : _openPdf,
              child: _loading
                  ? const CircularProgressIndicator()
                  : const Text('Open Receipt PDF'),
            ),
          ],
        ),
      ),
    );
  }
}
