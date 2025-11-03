import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../models/transaction.dart';
import '../services/transaction_service.dart';
import 'transaction_list_screen.dart';
import 'statistics_screen.dart';
import 'settings_screen.dart';
import 'help_screen.dart';

class MyHomePage extends StatefulWidget {
  const MyHomePage({Key? key, required this.title}) : super(key: key);
  final String title;

  @override
  State<MyHomePage> createState() => _MyHomePageState();
}

class _MyHomePageState extends State<MyHomePage> {
  final _pageController = PageController();
  final _titleController = TextEditingController();
  final _amountController = TextEditingController();
  final _customCategoryController = TextEditingController();

  TransactionType _selectedType = TransactionType.expense;
  Currency _inputCurrency = Currency.IDR;
  String _selectedCategory = 'Makanan';

  @override
  void dispose() {
    _pageController.dispose();
    _titleController.dispose();
    _amountController.dispose();
    _customCategoryController.dispose();
    super.dispose();
  }

  // Filter Rentang Tanggal Inputan
  Future<void> _showFilterDateRangePicker(BuildContext context) async {
    final provider = Provider.of<TransactionService>(context, listen: false);
    final DateTimeRange? picked = await showDateRangePicker(
      context: context,
      initialDateRange: DateTimeRange(
        start: provider.activeStartDate ?? DateTime.now(),
        end: provider.activeEndDate ?? DateTime.now(),
      ),
      firstDate: DateTime(2020),
      lastDate: DateTime.now().add(Duration(days: 365)),
    );
    if (picked != null) {
      provider.setFilterDateRange(picked.start, picked.end);
    }
  }

  void _submitTransaction({
    required TransactionService provider,
    required DateTime selectedDate,
    Transaction? txToEdit,
  }) {
    final title = _titleController.text;
    final amount = double.tryParse(_amountController.text) ?? 0.0;
    final String category;
    // Fitur Membuat Kategori (Category) Baru
    bool isNewCategory = false;
    if (_selectedCategory == 'Lainnya') {
      final newCustomCategory = _customCategoryController.text.trim();
      if (newCustomCategory.isNotEmpty) {
        category = newCustomCategory;
        if (!provider.categories.any(
          (cat) => cat.toLowerCase() == newCustomCategory.toLowerCase(),
        )) {
          isNewCategory = true;
        }
      } else {
        category = '';
      }
    } else {
      category = _selectedCategory;
    }
    if (title.isEmpty || amount <= 0 || category.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Semua field (termasuk kategori) harus diisi!'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }
    provider.addOrUpdateTransaction(
      title: title,
      amount: amount,
      type: _selectedType,
      currency: _inputCurrency,
      category: category,
      date: selectedDate,
      isNewCategory: isNewCategory,
      txToEdit: txToEdit,
    );
    Navigator.pop(context);
    ScaffoldMessenger.of(context).showSnackBar(
      // ==============
      // SNACK BAR
      // ==============
      SnackBar(
        content: Text(
          txToEdit != null ? 'Transaksi diperbarui!' : 'Transaksi ditambahkan!',
        ),
        backgroundColor: Colors.green,
      ),
    );
  }

  void _showTransactionDialog({
    required BuildContext context,
    Transaction? txToEdit,
  }) {
    final provider = Provider.of<TransactionService>(context, listen: false);
    bool isEditing = txToEdit != null;
    DateTime _selectedDate;
    // Mengedit Inputan Transaksi
    if (isEditing) {
      _titleController.text = txToEdit.title;
      _amountController.text = txToEdit.amount.toString();
      _selectedType = txToEdit.type;
      _inputCurrency = txToEdit.currency;
      _selectedDate = txToEdit.date;
      if (provider.categories.contains(txToEdit.category)) {
        _selectedCategory = txToEdit.category;
        _customCategoryController.clear();
      } else {
        _selectedCategory = 'Lainnya';
        _customCategoryController.text = txToEdit.category;
      }
    } else {
      _titleController.clear();
      _amountController.clear();
      _customCategoryController.clear();
      _selectedType = TransactionType.expense;
      _inputCurrency = Currency.IDR;
      _selectedCategory = provider.categories.first;
      _selectedDate = DateTime.now();
    }
    showDialog(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            Future<void> _pickDate() async {
              final DateTime? picked = await showDatePicker(
                context: context,
                initialDate: _selectedDate,
                firstDate: DateTime(2020),
                lastDate: DateTime.now().add(Duration(days: 365)),
              );
              if (picked != null && picked != _selectedDate) {
                setDialogState(() {
                  _selectedDate = picked;
                });
              }
            }

            return AlertDialog(
              title: Text(
                isEditing ? 'Edit Transaksi' : 'Tambah Transaksi Baru',
              ),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    DropdownButtonFormField<String>(
                      value: _selectedCategory,
                      items: provider.categories
                          .map(
                            (cat) =>
                                DropdownMenuItem(value: cat, child: Text(cat)),
                          )
                          .toList(),
                      onChanged: (value) {
                        setDialogState(() => _selectedCategory = value!);
                      },
                      decoration: InputDecoration(labelText: 'Kategori'),
                    ),
                    if (_selectedCategory == 'Lainnya')
                      TextField(
                        controller: _customCategoryController,
                        decoration: InputDecoration(
                          labelText: 'Kategori Custom',
                        ),
                      ),
                    SizedBox(height: 10),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text('Tanggal:', style: TextStyle(fontSize: 16)),
                        TextButton.icon(
                          icon: Icon(Icons.calendar_today_outlined, size: 20),
                          label: Text(
                            DateFormat.yMMMd('id_ID').format(_selectedDate),
                            style: TextStyle(fontWeight: FontWeight.bold),
                          ),
                          onPressed: _pickDate,
                        ),
                      ],
                    ),
                    SizedBox(height: 10),
                    TextField(
                      controller: _titleController,
                      decoration: InputDecoration(labelText: 'Judul'),
                    ),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Radio<Currency>(
                          value: Currency.IDR,
                          groupValue: _inputCurrency,
                          onChanged: (value) =>
                              setDialogState(() => _inputCurrency = value!),
                        ),
                        Text('IDR'),
                        Radio<Currency>(
                          value: Currency.USD,
                          groupValue: _inputCurrency,
                          onChanged: (value) =>
                              setDialogState(() => _inputCurrency = value!),
                        ),
                        Text('USD'),
                      ],
                    ),
                    TextField(
                      controller: _amountController,
                      decoration: InputDecoration(
                        labelText:
                            'Jumlah (${_inputCurrency == Currency.IDR ? 'Rp' : '\$'})',
                      ),
                      keyboardType: TextInputType.number,
                    ),
                    SizedBox(height: 10),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Radio<TransactionType>(
                          value: TransactionType.expense,
                          groupValue: _selectedType,
                          onChanged: (value) =>
                              setDialogState(() => _selectedType = value!),
                        ),
                        Text('Pengeluaran'),
                        Radio<TransactionType>(
                          value: TransactionType.income,
                          groupValue: _selectedType,
                          onChanged: (value) =>
                              setDialogState(() => _selectedType = value!),
                        ),
                        Text('Pemasukan'),
                      ],
                    ),
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: Text('Batal'),
                ),
                ElevatedButton(
                  onPressed: () => _submitTransaction(
                    provider: provider,
                    selectedDate: _selectedDate,
                    txToEdit: txToEdit,
                  ),
                  child: Text(isEditing ? 'Simpan' : 'Tambah'),
                ),
              ],
            );
          },
        );
      },
    );
  }

  Widget _buildSummaryCard(TransactionService provider) {
    final totalBalance = provider.totalBalance;
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(20),
      margin: EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: totalBalance >= 0 ? Colors.indigo.shade800 : Colors.red.shade800,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'TOTAL SALDO',
            style: TextStyle(
              fontSize: 14,
              color: Colors.white70,
              letterSpacing: 1.2,
            ),
          ),
          SizedBox(height: 5),
          Text(
            provider.formatDisplayCurrency(totalBalance),
            style: TextStyle(
              fontSize: 32,
              color: Colors.white,
              fontWeight: FontWeight.bold,
            ),
          ),
          Consumer<TransactionService>(
            builder: (context, provider, child) {
              String filterInfo = '';
              // Info Tipe
              if (provider.activeFilterType == TransactionFilterType.income) {
                filterInfo = ' (Hanya Pemasukan)';
              } else if (provider.activeFilterType ==
                  TransactionFilterType.expense) {
                filterInfo = ' (Hanya Pengeluaran)';
              }

              // Info Tanggal
              if (provider.activeStartDate != null &&
                  provider.activeEndDate != null) {
                final start = DateFormat.yMMMd(
                  'id_ID',
                ).format(provider.activeStartDate!);
                final end = DateFormat.yMMMd(
                  'id_ID',
                ).format(provider.activeEndDate!);
                return Text(
                  'Rentang: $start - $end$filterInfo',
                  style: TextStyle(fontSize: 12, color: Colors.amber.shade200),
                );
              }
              // Tampilkan info tipe meskipun tidak ada filter tanggal
              if (filterInfo.isNotEmpty) {
                return Text(
                  filterInfo.trim(),
                  style: TextStyle(fontSize: 12, color: Colors.amber.shade200),
                );
              }

              return Text(
                'Ditampilkan dalam ${provider.displayCurrency == Currency.IDR ? 'Rupiah' : 'Dollar'}',
                style: TextStyle(fontSize: 12, color: Colors.white54),
              );
            },
          ),
        ],
      ),
    );
  }

  // ==============
  // METHOD BUILD
  // ==============
  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: Text(widget.title),
          actions: [
            // Tombol Toggle Mata Uang
            Consumer<TransactionService>(
              builder: (context, provider, child) {
                return IconButton(
                  icon: Icon(Icons.swap_horiz),
                  tooltip: 'Ganti Mata Uang Total',
                  onPressed: () {
                    provider.toggleDisplayCurrency();
                  },
                );
              },
            ),
            // ==============
            // POP UP MENU BUTTON
            // ==============
            PopupMenuButton(
              icon: Icon(Icons.more_vert),
              onSelected: (value) {
                if (value == 'settings') {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (context) => SettingsScreen()),
                  );
                } else if (value == 'help') {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (context) => HelpScreen()),
                  );
                }
              },
              itemBuilder: (context) => [
                PopupMenuItem(
                  value: 'settings',
                  child: Row(
                    children: [
                      Icon(Icons.settings),
                      SizedBox(width: 8),
                      Text('Settings'),
                    ],
                  ),
                ),
                PopupMenuItem(
                  value: 'help',
                  child: Row(
                    children: [
                      Icon(Icons.help),
                      SizedBox(width: 8),
                      Text('Help'),
                    ],
                  ),
                ),
              ],
            ),
          ],
          bottom: TabBar(
            onTap: (index) {
              _pageController.animateToPage(
                index,
                duration: Duration(milliseconds: 300),
                curve: Curves.ease,
              );
            },
            tabs: [
              Tab(icon: Icon(Icons.list_alt), text: 'Rekam Jejak'),
              Tab(icon: Icon(Icons.pie_chart), text: 'Statistik'),
            ],
          ),
        ),

        // ==============
        // DRAWER
        // ==============
        drawer: Drawer(
          // ==============
          // LIST VIEW
          // ==============
          child: ListView(
            padding: EdgeInsets.zero,
            children: [
              DrawerHeader(
                decoration: BoxDecoration(color: Colors.indigo),
                child: Text(
                  'Menu MyWallet',
                  style: TextStyle(color: Colors.white, fontSize: 24),
                ),
              ),
              ListTile(
                leading: Icon(Icons.home),
                title: const Text('Home'),
                onTap: () {
                  Navigator.pop(context);
                },
              ),
              ListTile(
                leading: Icon(Icons.settings),
                title: const Text('Settings'),
                onTap: () {
                  Navigator.pop(context);
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (context) => SettingsScreen()),
                  );
                },
              ),

              Divider(),
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16.0,
                  vertical: 8.0,
                ),
                child: Text(
                  'Filter Transaksi',
                  style: TextStyle(
                    color: Colors.grey.shade400,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),

              Consumer<TransactionService>(
                builder: (context, provider, child) {
                  return Column(
                    children: [
                      // Tombol Rentang Tanggal
                      ListTile(
                        leading: Icon(Icons.calendar_today),
                        title: Text('Rentang Tanggal'),
                        subtitle: (provider.activeStartDate != null)
                            ? Text(
                                '${DateFormat.yMMMd('id_ID').format(provider.activeStartDate!)} - ${DateFormat.yMMMd('id_ID').format(provider.activeEndDate!)}',
                              )
                            : Text('Tidak diatur'),
                        onTap: () {
                          Navigator.pop(context);
                          _showFilterDateRangePicker(context);
                        },
                      ),

                      // Tombol Hapus Filter Tanggal
                      if (provider.activeStartDate != null)
                        ListTile(
                          leading: Icon(Icons.clear_all, color: Colors.amber),
                          title: Text('Hapus Filter Tanggal'),
                          onTap: () {
                            provider.clearFilterDateRange();
                          },
                        ),

                      Divider(),

                      // Tombol Tipe Transaksi
                      RadioListTile<TransactionFilterType>(
                        title: Text('Semua Transaksi'),
                        value: TransactionFilterType.all,
                        groupValue: provider.activeFilterType,
                        onChanged: (value) {
                          if (value != null) provider.setFilterType(value);
                        },
                      ),
                      RadioListTile<TransactionFilterType>(
                        title: Text('Hanya Pemasukan'),
                        value: TransactionFilterType.income,
                        groupValue: provider.activeFilterType,
                        onChanged: (value) {
                          if (value != null) provider.setFilterType(value);
                        },
                      ),
                      RadioListTile<TransactionFilterType>(
                        title: Text('Hanya Pengeluaran'),
                        value: TransactionFilterType.expense,
                        groupValue: provider.activeFilterType,
                        onChanged: (value) {
                          if (value != null) provider.setFilterType(value);
                        },
                      ),
                    ],
                  );
                },
              ),
            ],
          ),
        ),

        body: Consumer<TransactionService>(
          builder: (context, provider, child) {
            return Builder(
              builder: (BuildContext builderContext) {
                return Column(
                  children: [
                    _buildSummaryCard(provider),
                    Expanded(
                      // ==============
                      // PAGE VIEW
                      // ==============
                      child: PageView(
                        controller: _pageController,
                        onPageChanged: (index) {
                          DefaultTabController.of(
                            builderContext,
                          ).animateTo(index);
                        },
                        children: [
                          TransactionListScreen(
                            transactions: provider.filteredTransactions,
                            onEdit: (tx) {
                              _showTransactionDialog(
                                context: context,
                                txToEdit: tx,
                              );
                            },
                            onDelete: (tx) {
                              provider.deleteTransaction(tx);
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text(
                                    'Transaksi "${tx.title}" dihapus.',
                                  ),
                                  backgroundColor: Colors.orange,
                                ),
                              );
                            },
                          ),
                          StatisticsScreen(
                            totalIncome: provider.totalIncome,
                            totalExpense: provider.totalExpense,
                            expenseStats: provider.expenseByCategory,
                            formatCurrency: provider.formatDisplayCurrency,
                          ),
                        ],
                      ),
                    ),
                  ],
                );
              },
            );
          },
        ),
        floatingActionButton: FloatingActionButton(
          onPressed: () => _showTransactionDialog(context: context),
          tooltip: 'Tambah Transaksi',
          child: Icon(Icons.add),
        ),
      ),
    );
  }
}
