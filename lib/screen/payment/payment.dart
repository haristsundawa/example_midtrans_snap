import 'package:flutter/material.dart';
import 'package:sample_midtrans_snap/service/payment/snap_api.dart';
import 'package:url_launcher/url_launcher.dart';

class PaymentScreen extends StatefulWidget {
  const PaymentScreen({super.key});
  static const routeName = '/payment';

  @override
  State<PaymentScreen> createState() => _PaymentScreenState();
}

class _PaymentScreenState extends State<PaymentScreen> {
  final _amountC = TextEditingController(text: '50000');
  bool _loading = false;
  final _api = SnapApi();

  @override
  void dispose() {
    _amountC.dispose();
    super.dispose();
  }

  String _generateOrderId() {
    final now = DateTime.now();
    return 'INV-${now.year}${now.month.toString().padLeft(2, '0')}${now.day.toString().padLeft(2, '0')}-'
        '${now.hour.toString().padLeft(2, '0')}${now.minute.toString().padLeft(2, '0')}${now.second.toString().padLeft(2, '0')}';
  }

  Future<void> _startPayment() async {
    final text = _amountC.text.replaceAll('.', '').replaceAll(',', '');
    final amount = int.tryParse(text);

    if (amount == null || amount <= 0) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Nominal tidak valid')));
      return;
    }

    setState(() => _loading = true);

    try {
      final orderId = _generateOrderId();
      final snap = await _api.createSnap(orderId: orderId, amount: amount);

      final url = Uri.parse(snap.redirectUrl);

      final can = await canLaunchUrl(url);
      if (!can) {
        throw Exception('Tidak bisa membuka URL SNAP');
      }

      await launchUrl(
        url,
        mode: LaunchMode.inAppWebView,
        webViewConfiguration: const WebViewConfiguration(
          enableJavaScript: true,
        ),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Error: $e')));
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Pembayaran Midtrans SNAP')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            TextField(
              controller: _amountC,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: 'Nominal (contoh: 50000)',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 16),
            _loading
                ? const CircularProgressIndicator()
                : SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: _startPayment,
                      child: const Text('Bayar dengan SNAP'),
                    ),
                  ),
          ],
        ),
      ),
    );
  }
}
