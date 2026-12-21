import 'package:flutter/material.dart';
import '../bank_api.dart';
import 'statements_screen.dart';
import 'transfer_screen.dart';

class HomeScreen extends StatefulWidget {
  final BankApi api;
  const HomeScreen({super.key, required this.api});
  @override State<HomeScreen> createState() => _HomeScreenState();
}
class _HomeScreenState extends State<HomeScreen> {
  bool _visible = true;
  @override Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('رفيقي'), actions: [
      IconButton(onPressed: () => ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('الإشعارات غير مفعّلة في النسخة التجريبية'))), icon: const Icon(Icons.notifications_none_rounded)),
      const SizedBox(width: 8)
    ]),
    body: FutureBuilder<double>(future: widget.api.fetchBalance(), builder: (context, snap) {
      return RefreshIndicator(onRefresh: () async { setState(() {}); await widget.api.fetchBalance(); },
        child: ListView(padding: const EdgeInsets.fromLTRB(18, 8, 18, 28), children: [
          const Text('أهلاً بك في رفيقي 👋', style: TextStyle(fontSize: 23, fontWeight: FontWeight.w900, color: Color(0xFF173E36))),
          const SizedBox(height: 5), const Text('إليك ملخص حسابك اليوم', style: TextStyle(color: Colors.grey)),
          const SizedBox(height: 22),
          Container(padding: const EdgeInsets.all(22), decoration: BoxDecoration(
            gradient: const LinearGradient(colors: [Color(0xFF075B50), Color(0xFF0D8870)], begin: Alignment.topRight, end: Alignment.bottomLeft),
            borderRadius: BorderRadius.circular(25), boxShadow: [BoxShadow(color: const Color(0xFF075B50).withOpacity(.18), blurRadius: 20, offset: const Offset(0, 9))]),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                const Text('الرصيد المتاح', style: TextStyle(color: Colors.white70, fontSize: 15)),
                IconButton(onPressed: () => setState(() => _visible = !_visible), icon: Icon(_visible ? Icons.visibility_outlined : Icons.visibility_off_outlined, color: Colors.white))
              ]),
              const SizedBox(height: 9),
              Text(snap.connectionState == ConnectionState.waiting ? '...' : snap.hasError ? 'تعذر تحميل الرصيد' : _visible ? '${(snap.data ?? 0).toStringAsFixed(2)} MRU' : '••••••',
                style: const TextStyle(color: Colors.white, fontSize: 31, fontWeight: FontWeight.w900)),
              const SizedBox(height: 22),
              const Row(children: [Icon(Icons.verified_user_outlined, color: Colors.white70, size: 17), SizedBox(width: 7), Text('حساب تجريبي', style: TextStyle(color: Colors.white70))])
            ])),
          const SizedBox(height: 25),
          const Text('الخدمات', style: TextStyle(fontSize: 19, fontWeight: FontWeight.bold, color: Color(0xFF173E36))),
          const SizedBox(height: 14),
          GridView.count(shrinkWrap: true, physics: const NeverScrollableScrollPhysics(), crossAxisCount: 2, mainAxisSpacing: 12, crossAxisSpacing: 12, childAspectRatio: 1.35,
            children: [
              _Service(icon: Icons.swap_horiz_rounded, title: 'التحويلات', subtitle: 'إرسال واستقبال', onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => TransferScreen(api: widget.api)))),
              _Service(icon: Icons.receipt_long_outlined, title: 'كشف الحساب', subtitle: 'متابعة العمليات', onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => StatementsScreen(api: widget.api)))),
              _Service(icon: Icons.credit_card_rounded, title: 'البطاقات', subtitle: 'إدارة بطاقاتك', onTap: () => ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('إدارة البطاقات غير متاحة في النسخة التجريبية')))),
              _Service(icon: Icons.support_agent_rounded, title: 'المساعدة', subtitle: 'تواصل معنا', onTap: () => ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('الدعم غير متاح في النسخة التجريبية')))),
            ]),
          const SizedBox(height: 22),
          Container(padding: const EdgeInsets.all(16), decoration: BoxDecoration(color: const Color(0xFFE8F2EE), borderRadius: BorderRadius.circular(18)),
            child: const Row(children: [Icon(Icons.info_outline, color: Color(0xFF075B50)), SizedBox(width: 10), Expanded(child: Text('هذه واجهة تجريبية. الخدمات المالية غير مفعّلة حتى الربط بالبنك.', style: TextStyle(color: Color(0xFF315B51), height: 1.5, fontSize: 13)))]))
        ]));
    }));
}
class _Service extends StatelessWidget {
  final IconData icon; final String title, subtitle; final VoidCallback onTap;
  const _Service({required this.icon, required this.title, required this.subtitle, required this.onTap});
  @override Widget build(BuildContext context) => InkWell(onTap: onTap, borderRadius: BorderRadius.circular(19),
    child: Container(padding: const EdgeInsets.all(15),
    decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(19), border: Border.all(color: const Color(0xFFE8EEEB))),
    child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisAlignment: MainAxisAlignment.center, children: [
      Icon(icon, color: const Color(0xFF08715F), size: 27), const SizedBox(height: 8),
      Text(title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
      const SizedBox(height: 3), Text(subtitle, style: const TextStyle(color: Colors.grey, fontSize: 11))
    ])));
}
