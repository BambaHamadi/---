class OpenAccountRequest {
  final String fullName, nationalId, phone, idImagePath, selfiePath;
  final DateTime dateOfBirth;
  const OpenAccountRequest({required this.fullName, required this.dateOfBirth,
    required this.nationalId, required this.phone, required this.idImagePath, required this.selfiePath});
}

class Transaction {
  final String title, status;
  final double amount;
  final bool isIncoming;
  final DateTime date;
  const Transaction({required this.title, required this.amount, required this.isIncoming,
    required this.date, this.status = 'مكتملة'});
}

abstract class BankApi {
  Future<void> requestOtp(String phone);
  Future<bool> verifyOtp(String phone, String code);
  Future<String> openAccount(OpenAccountRequest request);
  Future<double> fetchBalance();
  Future<String> transfer(String toAccount, double amount, {String? note});
  Future<List<Transaction>> fetchTransactions();
}

// واجهة تجريبية فقط. استبدلها بواجهة البنك الرسمية قبل الإطلاق.
class MockBankApi implements BankApi {
  static final List<Transaction> _tx = [
    Transaction(title: 'إيداع راتب', amount: 3500, isIncoming: true, date: DateTime(2026, 12, 1, 9, 30)),
    Transaction(title: 'تحويل إلى محمد ولد أحمد', amount: 250, isIncoming: false, date: DateTime(2026, 12, 3, 14, 10)),
    Transaction(title: 'دفعة فاتورة كهرباء', amount: 68.50, isIncoming: false, date: DateTime(2026, 12, 5, 11, 45)),
    Transaction(title: 'استلام حوالة من خديجة', amount: 1200, isIncoming: true, date: DateTime(2026, 12, 8, 16, 20)),
    Transaction(title: 'شراء عبر الإنترنت', amount: 430.75, isIncoming: false, date: DateTime(2026, 12, 10, 20, 5), status: 'قيد المعالجة'),
    Transaction(title: 'سحب نقدي من الصراف', amount: 800, isIncoming: false, date: DateTime(2026, 12, 14, 12, 0)),
    Transaction(title: 'استرداد مبلغ', amount: 95.25, isIncoming: true, date: DateTime(2026, 12, 16, 8, 55)),
    Transaction(title: 'تحويل إلى أحمد المختار', amount: 500, isIncoming: false, date: DateTime(2026, 12, 18, 18, 40)),
  ];

  @override Future<void> requestOtp(String phone) async => Future.delayed(const Duration(milliseconds: 500));
  @override Future<bool> verifyOtp(String phone, String code) async {
    await Future.delayed(const Duration(milliseconds: 500)); return code == '123456';
  }
  @override Future<String> openAccount(OpenAccountRequest request) async {
    await Future.delayed(const Duration(seconds: 1)); return 'RF-${DateTime.now().millisecondsSinceEpoch}';
  }
  @override Future<double> fetchBalance() async {
    await Future.delayed(const Duration(milliseconds: 700)); return 12450.00;
  }
  @override Future<String> transfer(String toAccount, double amount, {String? note}) async {
    await Future.delayed(const Duration(seconds: 1));
    return 'TX-${DateTime.now().millisecondsSinceEpoch}';
  }
  @override Future<List<Transaction>> fetchTransactions() async {
    await Future.delayed(const Duration(milliseconds: 700));
    return List.unmodifiable(_tx);
  }
}
