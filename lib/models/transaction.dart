// lib/models/transaction.dart

enum Currency { IDR, USD }

enum TransactionType { income, expense }

class Transaction {
  final String title;
  final double amount;
  final TransactionType type;
  final Currency currency;
  final String category;
  final DateTime date;

  Transaction({
    required this.title,
    required this.amount,
    required this.type,
    required this.currency,
    required this.category,
    required this.date,
  });
}
