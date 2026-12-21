import 'package:flutter/material.dart';
import 'package:intl/intl.dart' as intl;
import '../bank_api.dart';

class StatementsScreen extends StatefulWidget {
  final BankApi api;
  const StatementsScreen({super.key, required this.api});
  @override State<StatementsScreen> createState() => _StatementsScreenState();
}

class _StatementsScreenState extends State<StatementsScreen> {
  String _filter = 'الكل';
  static const _filters = ['الكل', 'داخل', 'خارج'];

  @override Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('كشف الحساب')),
    body: FutureBuilder<List<Transaction>>(future: widget.api.fetchTransactions(), builder: (context, snap) {
      if (snap.connectionState == ConnectionState.waiting) {
        return const Center(child: CircularProgressIndicator());
      }
      if (snap.hasError) {
        return Center(child: Column(mainAxisSize: MainAxisSize.min, children: [
          const Icon(Icons.error_outline, size: 48, color: Colors.grey),
          const SizedBox(height: 10),
          const Text('تعذر تحميل العمليات'),
          const SizedBox(height: 10),
          FilledButton(onPressed: () => setState(() {}), child: const Text('إعادة المحاولة')),
        ]));
      }
      final all = snap.data ?? const <Transaction>[];
      final tx = _filter == 'الكل' ? all : all.where((t) => _filter == 'داخل' ? t.isIncoming : !t.isIncoming).toList();
      return Column(children: [
        Padding(padding: const EdgeInsets.fromLTRB(18, 10, 18, 6), child: Row(children: _filters.map((f) => Padding(
          padding: const EdgeInsetsDirectional.only(end: 8),
          child: ChoiceChip(label: Text(f), selected: _filter == f,
            onSelected: (_) => setState(() => _filter = f),
            selectedColor: const Color(0xFF075B50), labelStyle: TextStyle(color: _filter == f ? Colors.white : const Color(0xFF315B51), fontWeight: FontWeight.bold),
            backgroundColor: const Color(0xFFE8F2EE), side: BorderSide.none, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))))).toList())),
        Expanded(child: tx.isEmpty
          ? const Center(child: Text('لا توجد عمليات مطابقة', style: TextStyle(color: Colors.grey)))
          : ListView.builder(padding: const EdgeInsets.fromLTRB(18, 8, 18, 24), itemCount: tx.length, itemBuilder: (context, i) {
              final t = tx[i];
              final d = intl.DateFormat('d MMMM yyyy', 'ar').format(t.date);
              final time = intl.DateFormat('HH:mm').format(t.date);
              return Container(margin: const EdgeInsets.only(bottom: 10), padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16), border: Border.all(color: const Color(0xFFE8EEEB))),
                child: Row(children: [
                  Container(width: 46, height: 46, decoration: BoxDecoration(color: t.isIncoming ? const Color(0xFFE8F2EE) : const Color(0xFFFBEEEC), borderRadius: BorderRadius.circular(13)),
                    child: Icon(t.isIncoming ? Icons.arrow_downward_rounded : Icons.arrow_upward_rounded, color: t.isIncoming ? const Color(0xFF08715F) : const Color(0xFFB5543E))),
                  const SizedBox(width: 12),
                  Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text(t.title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14.5)),
                    const SizedBox(height: 3),
                    Text('$d • $time', style: const TextStyle(color: Colors.grey, fontSize: 11.5)),
                  ])),
                  Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
                    Text('${t.isIncoming ? '+' : '-'}${t.amount.toStringAsFixed(2)} MRU',
                      style: TextStyle(fontWeight: FontWeight.w900, color: t.isIncoming ? const Color(0xFF08715F) : const Color(0xFFB5543E), fontSize: 14.5)),
                    const SizedBox(height: 3),
                    Text(t.status, style: const TextStyle(color: Colors.grey, fontSize: 11)),
                  ]),
                ]));
            })),
      ]);
    }));
}
