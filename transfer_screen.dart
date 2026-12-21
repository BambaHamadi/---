import 'package:flutter/material.dart';
import '../bank_api.dart';

class TransferScreen extends StatefulWidget {
  final BankApi api;
  const TransferScreen({super.key, required this.api});
  @override State<TransferScreen> createState() => _TransferScreenState();
}

class _TransferScreenState extends State<TransferScreen> {
  final _form = GlobalKey<FormState>();
  final _name = TextEditingController(), _account = TextEditingController(), _amount = TextEditingController(), _note = TextEditingController();
  bool _busy = false;
  @override void dispose() { _name.dispose(); _account.dispose(); _amount.dispose(); _note.dispose(); super.dispose(); }

  Future<void> _confirm() async {
    if (!_form.currentState!.validate()) return;
    final amount = double.tryParse(_amount.text.trim()) ?? 0;
    final ok = await showDialog<bool>(context: context, builder: (_) => AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      title: const Text('تأكيد التحويل', textAlign: TextAlign.center, style: TextStyle(fontWeight: FontWeight.bold)),
      content: Column(mainAxisSize: MainAxisSize.min, children: [
        const Icon(Icons.send_rounded, color: Color(0xFF08715F), size: 44),
        const SizedBox(height: 12),
        Text('إلى: ${_name.text.trim()}', style: const TextStyle(fontSize: 15)),
        const SizedBox(height: 5),
        Text('المبلغ: ${amount.toStringAsFixed(2)} MRU', style: const TextStyle(fontSize: 19, fontWeight: FontWeight.w900, color: Color(0xFF075B50))),
        const SizedBox(height: 8),
        const Text('هذه عملية تجريبية، لن يتم تحويل مال حقيقي.', textAlign: TextAlign.center, style: TextStyle(color: Colors.grey, fontSize: 12, height: 1.4)),
      ]),
      actionsAlignment: MainAxisAlignment.center,
      actions: [
        OutlinedButton(onPressed: () => Navigator.pop(context, false), child: const Text('إلغاء')),
        const SizedBox(width: 8),
        FilledButton(onPressed: () => Navigator.pop(context, true), child: const Text('تأكيد')),
      ]));
    if (ok == true) await _send();
  }

  Future<void> _send() async {
    setState(() => _busy = true);
    try {
      final ref = await widget.api.transfer(_account.text.trim(), double.parse(_amount.text.trim()), note: _note.text.trim().isEmpty ? null : _note.text.trim());
      if (!mounted) return;
      await showDialog<void>(context: context, builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text('تم التحويل بنجاح ✅', textAlign: TextAlign.center),
        content: Column(mainAxisSize: MainAxisSize.min, children: [
          Text('رقم العملية: $ref', style: const TextStyle(fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          const Text('نتيجة تجريبية — لم يُحوّل أي مال حقيقي.', style: TextStyle(color: Colors.grey, fontSize: 12)),
        ]),
        actions: [TextButton(onPressed: () => Navigator.pop(context), child: const Text('حسناً'))]));
      if (mounted) { Navigator.pop(context); }
    } catch (_) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('تعذر إتمام التحويل، حاول مجدداً.')));
    } finally { if (mounted) setState(() => _busy = false); }
  }

  @override Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('تحويل جديد')),
    body: SingleChildScrollView(padding: const EdgeInsets.all(24), child: Form(key: _form, child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      Container(padding: const EdgeInsets.all(16), decoration: BoxDecoration(color: const Color(0xFFE8F2EE), borderRadius: BorderRadius.circular(16)),
        child: const Row(children: [Icon(Icons.info_outline, color: Color(0xFF075B50)), SizedBox(width: 10), Expanded(child: Text('تحويل تجريبي — الخدمة غير مفعّلة حتى الربط بالبنك.', style: TextStyle(color: Color(0xFF315B51), fontSize: 12.5, height: 1.5)))])),
      const SizedBox(height: 24),
      TextFormField(controller: _name, decoration: const InputDecoration(labelText: 'اسم المستفيد', prefixIcon: Icon(Icons.person_outline)),
        validator: (v) => (v == null || v.trim().length < 3) ? 'أدخل اسم المستفيد' : null),
      const SizedBox(height: 14),
      TextFormField(controller: _account, keyboardType: TextInputType.number, textDirection: TextDirection.ltr,
        decoration: const InputDecoration(labelText: 'رقم الحساب / الهاتف', prefixIcon: Icon(Icons.account_balance_rounded)),
        validator: (v) => (v == null || v.trim().length < 5) ? 'أدخل رقم حساب صحيحاً' : null),
      const SizedBox(height: 14),
      TextFormField(controller: _amount, keyboardType: const TextInputType.numberWithOptions(decimal: true), textDirection: TextDirection.ltr,
        decoration: const InputDecoration(labelText: 'المبلغ (MRU)', prefixIcon: Icon(Icons.payments_outlined)),
        validator: (v) {
          final a = double.tryParse((v ?? '').trim());
          if (a == null || a <= 0) return 'أدخل مبلغاً صحيحاً';
          if (a > 12450) return 'المبلغ أكبر من الرصيد المتاح';
          return null;
        }),
      const SizedBox(height: 14),
      TextFormField(controller: _note, maxLength: 60, decoration: const InputDecoration(labelText: 'ملاحظة (اختياري)', prefixIcon: Icon(Icons.edit_note_rounded), counterText: '')),
      const SizedBox(height: 26),
      FilledButton(onPressed: _busy ? null : _confirm, child: _busy ? const CircularProgressIndicator(color: Colors.white) : const Text('مراجعة وإرسال')),
    ]))));
}
