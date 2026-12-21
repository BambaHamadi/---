import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../bank_api.dart';

class OpenAccountScreen extends StatefulWidget {
  final BankApi api;
  const OpenAccountScreen({super.key, required this.api});
  @override State<OpenAccountScreen> createState() => _OpenAccountScreenState();
}
class _OpenAccountScreenState extends State<OpenAccountScreen> {
  final _form = GlobalKey<FormState>();
  final _name = TextEditingController(), _nid = TextEditingController(), _phone = TextEditingController();
  DateTime? _dob; XFile? _idImage, _selfie; bool _terms = false, _busy = false; int _step = 0;
  @override void dispose() { _name.dispose(); _nid.dispose(); _phone.dispose(); super.dispose(); }
  Future<void> _pick(bool id) async {
    final f = await ImagePicker().pickImage(source: ImageSource.gallery, imageQuality: 80);
    if (f != null) setState(() { if (id) { _idImage = f; } else { _selfie = f; } });
  }
  Future<void> _date() async {
    final n = DateTime.now();
    final d = await showDatePicker(context: context, initialDate: DateTime(n.year - 25), firstDate: DateTime(1920), lastDate: DateTime(n.year - 18, n.month, n.day));
    if (d != null) setState(() => _dob = d);
  }
  void _next() {
    if (_step == 0) {
      if (!_form.currentState!.validate()) return;
      if (_dob == null) { _msg('اختر تاريخ الميلاد'); return; }
    }
    if (_step == 1 && (_idImage == null || _selfie == null)) { _msg('يرجى رفع صورة الهوية والصورة الشخصية'); return; }
    setState(() => _step++);
  }
  void _msg(String s) => ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(s)));
  Future<void> _submit() async {
    if (!_terms) { _msg('يجب الموافقة على الشروط أولاً'); return; }
    setState(() => _busy = true);
    try {
      final ref = await widget.api.openAccount(OpenAccountRequest(fullName: _name.text.trim(), dateOfBirth: _dob!, nationalId: _nid.text.trim(), phone: _phone.text.trim(), idImagePath: _idImage!.path, selfiePath: _selfie!.path));
      if (!mounted) return;
      await showDialog<void>(context: context, builder: (_) => AlertDialog(
        title: const Text('تم استلام طلبك بنجاح'),
        content: Text('رقم الطلب: $ref\nهذه نتيجة تجريبية، ولم يُرسل الطلب إلى بنك حقيقي.'),
        actions: [TextButton(onPressed: () => Navigator.pop(context), child: const Text('حسناً'))]));
      if (mounted) Navigator.pop(context);
    } catch (_) { if (mounted) _msg('تعذر إرسال الطلب. حاول لاحقاً'); }
    finally { if (mounted) setState(() => _busy = false); }
  }
  @override Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('فتح حساب جديد')),
    body: Column(children: [
      Padding(padding: const EdgeInsets.fromLTRB(20, 12, 20, 18), child: Row(children: List.generate(3, (i) => Expanded(child: Container(margin: const EdgeInsets.symmetric(horizontal: 4), height: 5, decoration: BoxDecoration(color: i <= _step ? const Color(0xFF08715F) : const Color(0xFFE0E8E4), borderRadius: BorderRadius.circular(8))))))),
      Expanded(child: SingleChildScrollView(padding: const EdgeInsets.symmetric(horizontal: 20), child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Text(['بياناتك الشخصية', 'التحقق من الهوية', 'مراجعة الطلب'][_step], style: const TextStyle(fontSize: 23, fontWeight: FontWeight.bold)),
        const SizedBox(height: 6), Text('الخطوة ${_step + 1} من 3', style: const TextStyle(color: Colors.grey)),
        const SizedBox(height: 22),
        if (_step == 0) Form(key: _form, child: Column(children: [
          TextFormField(controller: _name, decoration: const InputDecoration(labelText: 'الاسم الكامل كما في الهوية', prefixIcon: Icon(Icons.person_outline)), validator: (v) => (v == null || v.trim().length < 6) ? 'أدخل الاسم الكامل' : null),
          const SizedBox(height: 13),
          TextFormField(controller: _nid, decoration: const InputDecoration(labelText: 'رقم الهوية الوطنية', prefixIcon: Icon(Icons.badge_outlined)), validator: (v) => (v == null || v.trim().isEmpty) ? 'أدخل رقم الهوية' : null),
          const SizedBox(height: 13),
          TextFormField(controller: _phone, keyboardType: TextInputType.phone, textDirection: TextDirection.ltr, decoration: const InputDecoration(labelText: 'رقم الهاتف', prefixIcon: Icon(Icons.phone_outlined)), validator: (v) => (v == null || v.trim().isEmpty) ? 'أدخل رقم الهاتف' : null),
          const SizedBox(height: 13),
          OutlinedButton.icon(onPressed: _date, icon: const Icon(Icons.calendar_month), label: Text(_dob == null ? 'اختيار تاريخ الميلاد' : '${_dob!.day}/${_dob!.month}/${_dob!.year}'), style: OutlinedButton.styleFrom(minimumSize: const Size.fromHeight(52)))
        ])),
        if (_step == 1) Column(children: [
          _PhotoTile(title: 'صورة الهوية الوطنية', file: _idImage, onTap: () => _pick(true)),
          const SizedBox(height: 14), _PhotoTile(title: 'صورة شخصية واضحة', file: _selfie, onTap: () => _pick(false)),
          const SizedBox(height: 12), const Text('تأكد من وضوح الصور قبل إرسال الطلب.', style: TextStyle(color: Colors.grey))
        ]),
        if (_step == 2) Container(padding: const EdgeInsets.all(18), decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(18)), child: Column(children: [
          const Icon(Icons.fact_check_outlined, color: Color(0xFF08715F), size: 45),
          const SizedBox(height: 12), const Text('راجع معلوماتك ثم وافق على الشروط لإرسال الطلب.', textAlign: TextAlign.center, style: TextStyle(height: 1.5)),
          const SizedBox(height: 14), CheckboxListTile(value: _terms, onChanged: (v) => setState(() => _terms = v ?? false), controlAffinity: ListTileControlAffinity.leading, title: const Text('أوافق على شروط الاستخدام وسياسة الخصوصية'))
        ]))
      ]))),
      Padding(padding: const EdgeInsets.all(20), child: Row(children: [
        if (_step > 0) Expanded(child: OutlinedButton(onPressed: _busy ? null : () => setState(() => _step--), child: const Text('رجوع'))),
        if (_step > 0) const SizedBox(width: 10),
        Expanded(flex: 2, child: FilledButton(onPressed: _busy ? null : (_step == 2 ? _submit : _next), child: _busy ? const CircularProgressIndicator(color: Colors.white) : Text(_step == 2 ? 'إرسال الطلب' : 'التالي')))
      ]))
    ]));
}
class _PhotoTile extends StatelessWidget {
  final String title; final XFile? file; final VoidCallback onTap;
  const _PhotoTile({required this.title, required this.file, required this.onTap});
  @override Widget build(BuildContext context) => InkWell(onTap: onTap, borderRadius: BorderRadius.circular(18),
    child: Container(padding: const EdgeInsets.all(14), decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(18), border: Border.all(color: const Color(0xFFE3EBE7))),
      child: Row(children: [
        ClipRRect(borderRadius: BorderRadius.circular(12), child: file == null ? Container(width: 62, height: 62, color: const Color(0xFFE8F2EE), child: const Icon(Icons.add_a_photo_outlined, color: Color(0xFF08715F))) : FutureBuilder<Uint8List>(future: file!.readAsBytes(), builder: (context, snap) => snap.hasData ? Image.memory(snap.data!, width: 62, height: 62, fit: BoxFit.cover) : const SizedBox(width: 62, height: 62))),
        const SizedBox(width: 13), Expanded(child: Text(title, style: const TextStyle(fontWeight: FontWeight.bold))),
        Text(file == null ? 'إضافة' : 'تغيير', style: const TextStyle(color: Color(0xFF08715F), fontWeight: FontWeight.bold))
      ])));
}
