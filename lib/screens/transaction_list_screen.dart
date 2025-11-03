// lib/screens/transaction_list_screen.dart

// ignore_for_file: prefer_const_constructors

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../models/transaction.dart';
import '../services/transaction_service.dart';

class TransactionListScreen extends StatelessWidget {
  final List<Transaction> transactions;
  final void Function(Transaction) onEdit;
  final void Function(Transaction) onDelete;

  const TransactionListScreen({
    Key? key,
    required this.transactions,
    required this.onEdit,
    required this.onDelete,
  }) : super(key: key);

  void _showDeleteConfirmDialog(BuildContext context, Transaction tx) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('Hapus Transaksi?'),
        content: Text(
          'Anda yakin ingin menghapus transaksi "${tx.title}" secara permanen?',
        ),
        actions: [
          TextButton(
            child: Text('Batal'),
            onPressed: () => Navigator.of(ctx).pop(),
          ),
          TextButton(
            child: Text('Hapus', style: TextStyle(color: Colors.redAccent)),
            onPressed: () {
              Navigator.of(ctx).pop();
              onDelete(tx);
            },
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    // Ambil provider HANYA untuk cek status filter
    final provider = Provider.of<TransactionService>(context, listen: false);

    if (transactions.isEmpty) {
      // PERBARUI PESAN KOSONG
      final bool isFilterActive =
          provider.activeStartDate != null ||
          provider.activeFilterType != TransactionFilterType.all;

      final String message = isFilterActive
          ? 'Tidak ada transaksi untuk filter ini.'
          : 'Belum ada transaksi.\nCoba tambahkan satu!';

      return Center(
        child: Text(
          message, // Gunakan pesan dinamis
          textAlign: TextAlign.center,
          style: TextStyle(fontSize: 18, color: Colors.grey.shade500),
        ),
      );
    }

    // Urutkan berdasarkan tanggal (terbaru di atas)
    final sortedList = List<Transaction>.from(transactions);
    sortedList.sort((a, b) => b.date.compareTo(a.date));

    return ListView.builder(
      itemCount: sortedList.length,
      itemBuilder: (context, index) {
        final tx = sortedList[index];
        final isIncome = tx.type == TransactionType.income;

        return InkWell(
          onTap: () => onEdit(tx),
          onLongPress: () => _showDeleteConfirmDialog(context, tx),
          // ==============
          // CONTAINER
          // ==============
          child: Container(
            margin: EdgeInsets.symmetric(horizontal: 10, vertical: 5),
            padding: EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.grey.shade800,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      tx.title,
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                    ),
                    SizedBox(height: 2),
                    Text(
                      tx.category,
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.grey.shade400,
                        fontStyle: FontStyle.italic,
                      ),
                    ),
                  ],
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      '${isIncome ? '+' : '-'}${provider.formatAmountByCurrency(tx.amount, tx.currency)}',
                      style: TextStyle(
                        color: isIncome ? Colors.greenAccent : Colors.redAccent,
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                    ),
                    SizedBox(height: 2),
                    Text(
                      DateFormat.yMMMd('id_ID').format(tx.date),
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.grey.shade400,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
