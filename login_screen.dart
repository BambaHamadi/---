import 'package:flutter/material.dart';
import '../bank_api.dart';
import 'home_screen.dart';
import 'open_account_screen.dart';
import 'otp_screen.dart';

class LoginScreen extends StatefulWidget {
  final BankApi api;
  const LoginScreen({super.key, required this.api});
  @override State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _key = GlobalKey<FormState>();
  final _phone = TextEditingController();
  bool _busy = false;
  @override void dispose() { _phone.dispose(); super.dispose(); }

  Future<void> _continue() async {
    if (!_key.currentState!.validate()) return;
    setState(() => _busy = true);
    final phone = _phone.text.trim();
    try {
      await widget.api.requestOtp(phone);
      if (!mounted) return;
      final ok = await Navigator.push<bool>(context, MaterialPageRoute(builder: (_) => OtpScreen(api: widget.api, phone: phone)));
      if (ok == true && mounted) {
        Navigator.pushAndRemoveUntil(context, MaterialPageRoute(builder: (_) => HomeScreen(api: widget.api)), (_) => false);
      }
    } catch (_) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('تعذر إرسال رمز التحقق، حاول مجدداً.')));
    } finally { if (mounted) setState(() => _busy = false); }
  }

  @override Widget build(BuildContext context) {
    return Scaffold(body: SafeArea(child: SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(24, 28, 24, 24),
      child: Form(key: _key, child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        const SizedBox(height: 26),
        Container(height: 94, width: 94, alignment: Alignment.center,
          decoration: BoxDecoration(color: const Color(0xFFE2F0EB), borderRadius: BorderRadius.circular(30)),
          child: const Icon(Icons.account_balance_wallet_rounded, color: Color(0xFF075B50), size: 48)),
        const SizedBox(height: 22),
        const Text('رفيقي', textAlign: TextAlign.center, style: TextStyle(fontSize: 34, fontWeight: FontWeight.w900, color: Color(0xFF075B50))),
        const SizedBox(height: 8),
        const Text('مصرفك أقرب إليك', textAlign: TextAlign.center, style: TextStyle(fontSize: 16, color: Color(0xFF70817B))),
        const SizedBox(height: 42),
        const Text('مرحباً بعودتك 👋', style: TextStyle(fontSize: 23, fontWeight: FontWeight.bold, color: Color(0xFF183D36))),
        const SizedBox(height: 8),
        const Text('أدخل رقم هاتفك للمتابعة إلى حسابك', style: TextStyle(color: Color(0xFF71817B))),
        const SizedBox(height: 25),
        const Text('رقم الهاتف', style: TextStyle(fontWeight: FontWeight.bold)),
        const SizedBox(height: 9),
        TextFormField(controller: _phone, keyboardType: TextInputType.phone, textDirection: TextDirection.ltr,
          decoration: const InputDecoration(hintText: '+222 XXXXXXXX', prefixIcon: Icon(Icons.phone_iphone_rounded)),
          validator: (v) {
            final d = (v ?? '').replaceAll(RegExp(r'[\s+]'), '');
            return RegExp(r'^\d{8,15}$').hasMatch(d) ? null : 'أدخل رقم هاتف صحيحاً';
          }),
        const SizedBox(height: 22),
        FilledButton(onPressed: _busy ? null : _continue,
          child: _busy ? const SizedBox(height: 22, width: 22, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white)) : const Text('متابعة')),
        const SizedBox(height: 14),
        OutlinedButton.icon(
          style: OutlinedButton.styleFrom(minimumSize: const Size.fromHeight(54), foregroundColor: const Color(0xFF075B50), side: const BorderSide(color: Color(0xFFB7CEC6)), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16))),
          onPressed: _busy ? null : () => Navigator.push(context, MaterialPageRoute(builder: (_) => OpenAccountScreen(api: widget.api))),
          icon: const Icon(Icons.person_add_alt_1_rounded), label: const Text('إنشاء حساب جديد', style: TextStyle(fontWeight: FontWeight.bold))),
        const SizedBox(height: 30),
        const Row(mainAxisAlignment: MainAxisAlignment.center, children: [
          Icon(Icons.lock_outline, size: 16, color: Color(0xFF8B9B95)),
          SizedBox(width: 6), Text('بياناتك محمية في النسخة التجريبية', style: TextStyle(fontSize: 12, color: Color(0xFF8B9B95)))
        ])
      ])),
    )));
  }
}
