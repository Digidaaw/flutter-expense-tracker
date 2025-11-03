import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/transaction.dart';

// ENUM Untuk Filter Tipe
enum TransactionFilterType { all, income, expense }

class TransactionService with ChangeNotifier {
  static const double _usdToIdrRate = 16250.0;
  Currency _displayCurrency = Currency.IDR;

  // ==============
  // STATE FILTER
  // ==============
  DateTime? _startDate;
  DateTime? _endDate;
  TransactionFilterType _filterType = TransactionFilterType.all;

  final List<Transaction> _transactions = [
    Transaction(
      title: 'Gaji Bulanan',
      amount: 500,
      type: TransactionType.income,
      currency: Currency.USD,
      category: 'Gaji',
      date: DateTime(2025, 11, 1),
    ),
    Transaction(
      title: 'Makan Siang',
      amount: 25000,
      type: TransactionType.expense,
      currency: Currency.IDR,
      category: 'Makanan',
      date: DateTime(2025, 11, 5),
    ),
    Transaction(
      title: 'Beli Kopi',
      amount: 3,
      type: TransactionType.expense,
      currency: Currency.USD,
      category: 'Makanan',
      date: DateTime(2025, 11, 6),
    ),
  ];

  final List<String> _defaultCategories = [
    'Makanan',
    'Transportasi',
    'Tagihan',
    'Hiburan',
    'Gaji',
    'Lainnya',
  ];

  // ==============
  // GETTERS
  // ==============
  List<String> get categories => _defaultCategories;
  Currency get displayCurrency => _displayCurrency;
  DateTime? get activeStartDate => _startDate;
  DateTime? get activeEndDate => _endDate;
  TransactionFilterType get activeFilterType => _filterType;

  List<Transaction> get filteredTransactions {
    List<Transaction> tempTxs;

    // Filter by Date
    // Jika tidak ada Filter
    if (_startDate == null || _endDate == null) {
      tempTxs = _transactions;
    } else {
      //Jika ada filter
      final inclusiveEndDate = _endDate!.add(Duration(days: 1));
      tempTxs = _transactions.where((tx) {
        return !tx.date.isBefore(_startDate!) &&
            tx.date.isBefore(inclusiveEndDate);
      }).toList();
    }

    // Filter by Type Input
    if (_filterType == TransactionFilterType.income) {
      return tempTxs.where((tx) => tx.type == TransactionType.income).toList();
    }
    if (_filterType == TransactionFilterType.expense) {
      return tempTxs.where((tx) => tx.type == TransactionType.expense).toList();
    }

    // Jika ingin memilih kedua type input
    return tempTxs;
  }

  // ==============
  // FOR
  // ==============

  // Logika Total Saldo
  double get totalBalance {
    double total = 0.0;
    for (var tx in filteredTransactions) {
      double amount = _getConvertedAmount(tx.amount, tx.currency);
      if (tx.type == TransactionType.income) {
        total += amount;
      } else {
        total -= amount;
      }
    }
    return total;
  }

  // Logika Total Pemasukan
  double get totalIncome {
    return filteredTransactions
        .where((tx) => tx.type == TransactionType.income)
        .fold(
          0.0,
          (sum, tx) => sum + _getConvertedAmount(tx.amount, tx.currency),
        );
  }

  // Logika Total Pengeluaran
  double get totalExpense {
    return filteredTransactions
        .where((tx) => tx.type == TransactionType.expense)
        .fold(
          0.0,
          (sum, tx) => sum + _getConvertedAmount(tx.amount, tx.currency),
        );
  }

  // Logika menghitung total pengeluaran yang dikelompokkan berdasarkan kategori.
  Map<String, double> get expenseByCategory {
    final Map<String, double> stats = {};
    filteredTransactions
        .where((tx) => tx.type == TransactionType.expense)
        .forEach((tx) {
          double amount = _getConvertedAmount(tx.amount, tx.currency);
          stats.update(
            tx.category,
            (existingValue) => existingValue + amount,
            ifAbsent: () => amount,
          );
        });
    return stats;
  }

  // Logika untuk menampilkan nilai sesuai Konversi Kurs
  double _getConvertedAmount(double amount, Currency currency) {
    if (currency == _displayCurrency) {
      return amount;
    }
    if (currency == Currency.USD && _displayCurrency == Currency.IDR) {
      return amount * _usdToIdrRate;
    }
    if (currency == Currency.IDR && _displayCurrency == Currency.USD) {
      return amount / _usdToIdrRate;
    }
    return amount;
  }

  String formatDisplayCurrency(double amount) {
    if (_displayCurrency == Currency.IDR) {
      return NumberFormat.currency(
        locale: 'id_ID',
        symbol: 'Rp ',
        decimalDigits: 0,
      ).format(amount);
    } else {
      return NumberFormat.currency(
        locale: 'en_US',
        symbol: '\$',
        decimalDigits: 2,
      ).format(amount);
    }
  }

  String formatAmountByCurrency(double amount, Currency currency) {
    if (currency == Currency.IDR) {
      return NumberFormat.currency(
        locale: 'id_ID',
        symbol: 'Rp ',
        decimalDigits: 0,
      ).format(amount);
    } else {
      return NumberFormat.currency(
        locale: 'en_US',
        symbol: '\$',
        decimalDigits: 2,
      ).format(amount);
    }
  }

  int calculateBudgetEndDays({
    required double currentSpent,
    required double budget,
    required double dailySpend,
  }) {
    if (budget <= currentSpent) {
      return 0;
    }
    if (dailySpend <= 0) {
      return -1;
    }

    double remainingBudget = budget - currentSpent;
    int daysCounter = 0;

    // ==============
    // WHILE
    // ==============
    while (remainingBudget > 0) {
      remainingBudget -= dailySpend;
      daysCounter++;

      if (daysCounter > 5000) {
        break;
      }
    }

    return daysCounter;
  }

  // ==============
  // FUNGSI AKSI
  // ==============
  void toggleDisplayCurrency() {
    _displayCurrency = (_displayCurrency == Currency.IDR)
        ? Currency.USD
        : Currency.IDR;
    notifyListeners();
  }

  void setFilterDateRange(DateTime start, DateTime end) {
    _startDate = start;
    _endDate = end;
    notifyListeners();
  }

  void clearFilterDateRange() {
    _startDate = null;
    _endDate = null;
    notifyListeners();
  }

  void setFilterType(TransactionFilterType type) {
    _filterType = type;
    notifyListeners();
  }

  void addOrUpdateTransaction({
    required String title,
    required double amount,
    required TransactionType type,
    required Currency currency,
    required String category,
    required DateTime date,
    required bool isNewCategory,
    Transaction? txToEdit,
  }) {
    final newTransaction = Transaction(
      title: title,
      amount: amount,
      type: type,
      currency: currency,
      category: category,
      date: date,
    );
    if (txToEdit != null) {
      final index = _transactions.indexOf(txToEdit);
      if (index != -1) {
        _transactions[index] = newTransaction;
      }
    } else {
      _transactions.add(newTransaction);
    }
    if (isNewCategory) {
      _defaultCategories.insert(_defaultCategories.length - 1, category);
    }
    notifyListeners();
  }

  void deleteTransaction(Transaction tx) {
    _transactions.remove(tx);
    notifyListeners();
  }
}
