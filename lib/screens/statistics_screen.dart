// lib/screens/statistics_screen.dart

// ignore_for_file: prefer_const_constructors

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../services/transaction_service.dart';

class StatisticsScreen extends StatelessWidget {
  final double totalIncome;
  final double totalExpense;
  final Map<String, double> expenseStats;
  final String Function(double) formatCurrency;

  const StatisticsScreen({
    Key? key,
    required this.totalIncome,
    required this.totalExpense,
    required this.expenseStats,
    required this.formatCurrency,
  }) : super(key: key);

  // ==============
  // DIALOG (Untuk "Set Budget")
  // ==============
  void _showBudgetDialog(
    BuildContext context,
    String category,
    double currentSpent,
  ) {
    final provider = Provider.of<TransactionService>(context, listen: false);
    final budgetController = TextEditingController();
    final dailySpendController = TextEditingController();

    showDialog(
      context: context,
      builder: (ctx) {
        return AlertDialog(
          title: Text('Simulasi Budget: $category'),
          // ==============
          // COLUMN (KOLOM)
          // ==============
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'Saat ini Anda sudah menghabiskan ${formatCurrency(currentSpent)} untuk kategori ini.',
              ),
              SizedBox(height: 15),
              TextField(
                controller: budgetController,
                decoration: InputDecoration(
                  labelText: 'Total Budget (cth: 500000)',
                  prefixText: 'Rp ',
                ),
                keyboardType: TextInputType.number,
              ),
              TextField(
                controller: dailySpendController,
                decoration: InputDecoration(
                  labelText: 'Rata-rata Pengeluaran/Hari (cth: 25000)',
                  prefixText: 'Rp ',
                ),
                keyboardType: TextInputType.number,
              ),
            ],
          ),
          actions: [
            TextButton(
              child: Text('Batal'),
              onPressed: () => Navigator.of(ctx).pop(),
            ),
            ElevatedButton(
              child: Text('Hitung Simulasi'),
              onPressed: () {
                final budget = double.tryParse(budgetController.text) ?? 0;
                final dailySpend =
                    double.tryParse(dailySpendController.text) ?? 0;

                final daysLeft = provider.calculateBudgetEndDays(
                  currentSpent: currentSpent,
                  budget: budget,
                  dailySpend: dailySpend,
                );

                Navigator.of(ctx).pop();

                _showResultDialog(context, daysLeft, dailySpend);
              },
            ),
          ],
        );
      },
    );
  }

  void _showResultDialog(
    BuildContext context,
    int daysLeft,
    double dailySpend,
  ) {
    String title;
    String content;
    //////
    // STATEMENT CONTROL (IF/ELSE IF/ELSE)
    /////
    if (daysLeft == 0) {
      title = 'Budget Habis!';
      content = 'Anda sudah menghabiskan lebih dari budget yang Anda tentukan.';
    } else if (daysLeft == -1) {
      title = 'Budget Aman!';
      content = 'Dengan pengeluaran harian Rp 0, budget Anda tidak akan habis.';
    } else {
      title = 'Hasil Simulasi';
      content =
          'Dengan pengeluaran harian ${formatCurrency(dailySpend)}, budget Anda akan bertahan selama $daysLeft hari lagi.';
    }

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(title),
        content: Text(content),
        actions: [
          TextButton(
            child: Text('OK'),
            onPressed: () => Navigator.of(ctx).pop(),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<TransactionService>(context, listen: false);

    final statsList = expenseStats.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));

    return ListView(
      padding: EdgeInsets.all(10),
      children: [
        // Kartu Total Pemasukan
        Card(
          color: Colors.green.shade800,
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'TOTAL PEMASUKAN',
                  style: TextStyle(
                    fontSize: 14,
                    color: Colors.white70,
                    letterSpacing: 1.2,
                  ),
                ),
                SizedBox(height: 5),
                Text(
                  formatCurrency(totalIncome),
                  style: TextStyle(
                    fontSize: 28,
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
        ),
        SizedBox(height: 10),

        // Kartu Total Pengeluaran
        Card(
          color: Colors.red.shade800,
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'TOTAL PENGELUARAN',
                  style: TextStyle(
                    fontSize: 14,
                    color: Colors.white70,
                    letterSpacing: 1.2,
                  ),
                ),
                SizedBox(height: 5),
                Text(
                  formatCurrency(totalExpense),
                  style: TextStyle(
                    fontSize: 28,
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
        ),
        SizedBox(height: 20),
        Text(
          'Pengeluaran per Kategori',
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
        Divider(),

        // Tampilkan daftar statistik jika ada
        if (statsList.isEmpty)
          Padding(
            padding: const EdgeInsets.all(20.0),
            child: Center(
              child: Text(
                'Belum ada data pengeluaran.',
                style: TextStyle(color: Colors.grey.shade400, fontSize: 16),
              ),
            ),
          )
        else
          // Jika ingin di jadikan Kolom (Column) ganti menjadi ListView
          // ==============
          // ROW (BARIS) GRID VIEW
          // ==============
          GridView.builder(
            shrinkWrap: true,
            physics: NeverScrollableScrollPhysics(),

            // Hapus bagian gridDelegate jika ingin menjadikannya kolom (column)
            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2, // Mengatur Jumlah kolom (Column)
              crossAxisSpacing: 10,
              mainAxisSpacing: 10,
              childAspectRatio: 3 / 2,
            ),

            itemCount: statsList.length,
            itemBuilder: (context, index) {
              final item = statsList[index];
              final categoryName = item.key;
              final amountSpent = item.value;

              return Card(
                color: Colors.grey.shade800,
                child: Padding(
                  padding: const EdgeInsets.all(12.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      // Baris Atas (Nama & Tombol Menu (titik tiga))
                      // ==============
                      // ROW (BARIS)
                      // ==============
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(
                            child: Text(
                              categoryName,
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 16,
                              ),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),

                          // ==============
                          // POP UP MENU BUTTON
                          // ==============
                          PopupMenuButton(
                            icon: Icon(Icons.more_vert, size: 20.0),
                            onSelected: (value) {
                              if (value == 'simulasi') {
                                _showBudgetDialog(
                                  context,
                                  categoryName,
                                  amountSpent,
                                );
                              }
                            },
                            itemBuilder: (context) => [
                              PopupMenuItem(
                                value: 'simulasi',
                                child: Row(
                                  children: [
                                    Icon(Icons.calculate_outlined, size: 20.0),
                                    SizedBox(width: 10),
                                    Text('Simulasi Budget'),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),

                      // Jumlah Pengeluaran
                      Text(
                        formatCurrency(amountSpent),
                        style: TextStyle(
                          color: Colors.redAccent,
                          fontWeight: FontWeight.bold,
                          fontSize: 18,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
      ],
    );
  }
}
