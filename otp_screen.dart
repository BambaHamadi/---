import 'package:flutter/material.dart';
import '../bank_api.dart';

class OtpScreen extends StatefulWidget {
  final BankApi api; final String phone;
  const OtpScreen({super.key, required this.api, required this.phone});
  @override State<OtpScreen> createState() => _OtpScreenState();
}
class _OtpScreenState extends State<OtpScreen> {
  final _code = TextEditingController(); String? _error; bool _busy = false;
  @override void dispose() { _code.dispose(); super.dispose(); }
  Future<void> _verify() async {
    final c = _code.text.trim();
    if (!RegExp(r'^\d{6}$').hasMatch(c)) { setState(() => _error = 'أدخل رمزاً من 6 أرقام'); return; }
    setState(() { _busy = true; _error = null; });
    try {
      final ok = await widget.api.verifyOtp(widget.phone, c);
      if (!mounted) return;
      if (ok) { Navigator.pop(context, true); }
      else { setState(() { _busy = false; _error = 'الرمز غير صحيح، حاول مرة أخرى'; }); }
    } catch (_) { if (mounted) setState(() { _busy = false; _error = 'حدث خطأ. حاول مجدداً'; }); }
  }
  @override Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('تأكيد رقم الهاتف')),
    body: Padding(padding: const EdgeInsets.all(24), child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      const SizedBox(height: 25),
      const Icon(Icons.mark_email_read_rounded, size: 66, color: Color(0xFF08715F)),
      const SizedBox(height: 20),
      const Text('تحقق من هويتك', textAlign: TextAlign.center, style: TextStyle(fontSize: 25, fontWeight: FontWeight.bold)),
      const SizedBox(height: 10),
      Text('أدخل رمز التحقق المكوّن من 6 أرقام المرسل إلى ${widget.phone}', textAlign: TextAlign.center, style: const TextStyle(color: Colors.grey, height: 1.6)),
      const SizedBox(height: 32),
      TextField(controller: _code, autofocus: true, keyboardType: TextInputType.number, textAlign: TextAlign.center,
        textDirection: TextDirection.ltr, maxLength: 6, autofillHints: const [AutofillHints.oneTimeCode],
        style: const TextStyle(fontSize: 27, letterSpacing: 12, fontWeight: FontWeight.bold),
        decoration: InputDecoration(counterText: '', errorText: _error, hintText: '••••••')),
      const SizedBox(height: 20),
      FilledButton(onPressed: _busy ? null : _verify, child: _busy ? const CircularProgressIndicator(color: Colors.white) : const Text('تأكيد الدخول')),
      const SizedBox(height: 16),
      const Text('للتجربة فقط: رمز التحقق هو 123456', textAlign: TextAlign.center, style: TextStyle(color: Colors.grey, fontSize: 12))
    ])));
}
