
import 'package:flutter/material.dart';
import 'services/expense_api.dart';
import 'screens/login_screen.dart';

void main() {
  runApp(const SpendWiseApp());
}

class SpendWiseApp extends StatelessWidget {
  const SpendWiseApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'SpendWise',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.teal),
        useMaterial3: true,
      ),
      home: const LoginScreen(),
    );
  }
}

class Expense {
  int id;
  String title;
  String category;
  double amount;
  String date;

  Expense({
    required this.id,
    required this.title,
    required this.category,
    required this.amount,
    required this.date,
  });

  factory Expense.fromJson(Map<String, dynamic> json) {
    return Expense(
      id: json['id'],
      title: json['title'],
      category: json['category'],
      amount: double.parse(json['amount'].toString()),
      date: json['date']?.toString() ?? '',
    );
  }
}

class Income {
  int id;
  String title;
  String category;
  double amount;
  String date;

  Income({
    required this.id,
    required this.title,
    required this.category,
    required this.amount,
    required this.date,
  });

  factory Income.fromJson(Map<String, dynamic> json) {
    return Income(
      id: json['id'],
      title: json['title'],
      category: json['category'],
      amount: double.parse(json['amount'].toString()),
      date: json['date']?.toString() ?? '',
    );
  }
}

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  List<Expense> expenses = [];
  List<Income> incomes = [];

  double startingBalance = 0;
  bool isLoading = true;

  double get totalExpenses =>
      expenses.fold(0, (sum, item) => sum + item.amount);

  double get totalIncome =>
      incomes.fold(0, (sum, item) => sum + item.amount);

  double get balance => startingBalance + totalIncome - totalExpenses;

  @override
  void initState() {
    super.initState();
    loadData();
  }

  Future<void> loadData() async {
    setState(() {
      isLoading = true;
    });

    try {
      final expenseData = await ExpenseApi.getExpenses();
      final incomeData = await ExpenseApi.getIncome();
      final profile = await ExpenseApi.getProfile();

      if (!mounted) return;

      setState(() {
        expenses =
            expenseData.map((item) => Expense.fromJson(item)).toList();

        incomes =
            incomeData.map((item) => Income.fromJson(item)).toList();

        startingBalance =
            double.parse(profile['starting_balance'].toString());
      });
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Could not load data: $e')),
      );
    } finally {
      if (mounted) {
        setState(() {
          isLoading = false;
        });
      }
    }
  }

  Future<void> showOpeningBalanceForm() async {
    final controller = TextEditingController(
      text: startingBalance == 0 ? '' : startingBalance.toString(),
    );

    final result = await showDialog<double>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Set Opening Balance'),
          content: TextField(
            controller: controller,
            keyboardType: const TextInputType.numberWithOptions(
              decimal: true,
            ),
            decoration: const InputDecoration(
              labelText: 'Opening Balance',
              prefixText: '₹ ',
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () {
                final amount = double.tryParse(controller.text);

                if (amount == null || amount < 0) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Enter a valid opening balance'),
                    ),
                  );
                  return;
                }

                Navigator.pop(dialogContext, amount);
              },
              child: const Text('Save'),
            ),
          ],
        );
      },
    );

    controller.dispose();

    if (result == null) return;

    try {
      await ExpenseApi.updateStartingBalance(result);
      await loadData();

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Opening balance updated')),
      );
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Update failed: $e')),
      );
    }
  }

  Future<void> showExpenseForm({Expense? existingExpense}) async {
    final titleController =
        TextEditingController(text: existingExpense?.title ?? '');

    final categoryController =
        TextEditingController(text: existingExpense?.category ?? '');

    final amountController = TextEditingController(
      text: existingExpense?.amount.toString() ?? '',
    );

    final isEditing = existingExpense != null;

    final result = await showDialog<Map<String, dynamic>>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: Text(isEditing ? 'Edit Expense' : 'Add Expense'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: titleController,
                decoration: const InputDecoration(
                  labelText: 'Description',
                ),
              ),
              TextField(
                controller: categoryController,
                decoration: const InputDecoration(
                  labelText: 'Category',
                ),
              ),
              TextField(
                controller: amountController,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                decoration: const InputDecoration(
                  labelText: 'Amount',
                  prefixText: '₹ ',
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () {
                final amount = double.tryParse(amountController.text);

                if (titleController.text.trim().isEmpty ||
                    categoryController.text.trim().isEmpty ||
                    amount == null ||
                    amount <= 0) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Enter valid expense details'),
                    ),
                  );
                  return;
                }

                Navigator.pop(dialogContext, {
                  'title': titleController.text.trim(),
                  'category': categoryController.text.trim(),
                  'amount': amount,
                });
              },
              child: Text(isEditing ? 'Update' : 'Save'),
            ),
          ],
        );
      },
    );

    titleController.dispose();
    categoryController.dispose();
    amountController.dispose();

    if (result == null) return;

    try {
      if (isEditing) {
        await ExpenseApi.updateExpense(
          existingExpense.id,
          result['title'],
          result['category'],
          result['amount'],
        );
      } else {
        await ExpenseApi.addExpense(
          result['title'],
          result['category'],
          result['amount'],
        );
      }

      await loadData();

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            isEditing
                ? 'Expense updated successfully'
                : 'Expense added successfully',
          ),
        ),
      );
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Operation failed: $e')),
      );
    }
  }

  Future<void> showIncomeForm({Income? existingIncome}) async {
    final titleController =
        TextEditingController(text: existingIncome?.title ?? '');

    final categoryController =
        TextEditingController(text: existingIncome?.category ?? '');

    final amountController = TextEditingController(
      text: existingIncome?.amount.toString() ?? '',
    );

    final isEditing = existingIncome != null;

    final result = await showDialog<Map<String, dynamic>>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: Text(isEditing ? 'Edit Income' : 'Add Income'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: titleController,
                decoration: const InputDecoration(
                  labelText: 'Description',
                ),
              ),
              TextField(
                controller: categoryController,
                decoration: const InputDecoration(
                  labelText: 'Category',
                ),
              ),
              TextField(
                controller: amountController,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                decoration: const InputDecoration(
                  labelText: 'Amount',
                  prefixText: '₹ ',
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () {
                final amount = double.tryParse(amountController.text);

                if (titleController.text.trim().isEmpty ||
                    categoryController.text.trim().isEmpty ||
                    amount == null ||
                    amount <= 0) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Enter valid income details'),
                    ),
                  );
                  return;
                }

                Navigator.pop(dialogContext, {
                  'title': titleController.text.trim(),
                  'category': categoryController.text.trim(),
                  'amount': amount,
                });
              },
              child: Text(isEditing ? 'Update' : 'Save'),
            ),
          ],
        );
      },
    );

    titleController.dispose();
    categoryController.dispose();
    amountController.dispose();

    if (result == null) return;

    try {
      if (isEditing) {
        await ExpenseApi.updateIncome(
          existingIncome.id,
          result['title'],
          result['category'],
          result['amount'],
        );
      } else {
        await ExpenseApi.addIncome(
          result['title'],
          result['category'],
          result['amount'],
        );
      }

      await loadData();

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            isEditing
                ? 'Income updated successfully'
                : 'Income added successfully',
          ),
        ),
      );
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Operation failed: $e')),
      );
    }
  }

  Future<void> deleteExpense(Expense expense) async {
    try {
      await ExpenseApi.deleteExpense(expense.id);
      await loadData();

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Expense deleted')),
      );
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Delete failed: $e')),
      );
    }
  }

  Future<void> deleteIncome(Income income) async {
    try {
      await ExpenseApi.deleteIncome(income.id);
      await loadData();

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Income deleted')),
      );
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Delete failed: $e')),
      );
    }
  }

  Widget summaryCard(
    String title,
    String amount,
    Color color,
    IconData icon,
  ) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.08),
            blurRadius: 8,
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: color),
          const SizedBox(height: 10),
          Text(title, style: const TextStyle(color: Colors.grey)),
          const SizedBox(height: 5),
          Text(
            amount,
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
        ],
      ),
    );
  }

  Widget transactionTile({
    required String title,
    required String category,
    required double amount,
    required bool isIncome,
    required VoidCallback onEdit,
    required VoidCallback onDelete,
  }) {
    final color = isIncome ? Colors.green : Colors.red;

    return Card(
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: color.withValues(alpha: 0.12),
          child: Icon(
            isIncome ? Icons.arrow_downward : Icons.arrow_upward,
            color: color,
          ),
        ),
        title: Text(title),
        subtitle: Text(category),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              '${isIncome ? '+' : '-'} ₹${amount.toStringAsFixed(2)}',
              style: TextStyle(
                color: color,
                fontWeight: FontWeight.bold,
              ),
            ),
            PopupMenuButton<String>(
              onSelected: (value) {
                if (value == 'edit') {
                  onEdit();
                } else if (value == 'delete') {
                  onDelete();
                }
              },
              itemBuilder: (context) => const [
                PopupMenuItem(
                  value: 'edit',
                  child: Text('Edit'),
                ),
                PopupMenuItem(
                  value: 'delete',
                  child: Text('Delete'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final transactions = [
      ...incomes.map((item) => {
            'date': item.date,
            'isIncome': true,
            'item': item,
          }),
      ...expenses.map((item) => {
            'date': item.date,
            'isIncome': false,
            'item': item,
          }),
    ];

    transactions.sort((a, b) {
      return (b['date'] as String).compareTo(a['date'] as String);
    });

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'SpendWise',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        actions: [
          IconButton(
            onPressed: loadData,
            icon: const Icon(Icons.refresh),
            tooltip: 'Refresh',
          ),
        ],
      ),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(24),
                    decoration: BoxDecoration(
                      color: Colors.teal,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Current Balance',
                          style: TextStyle(color: Colors.white70),
                        ),
                        const SizedBox(height: 10),
                        Text(
                          '₹${balance.toStringAsFixed(2)}',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 32,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 12),

                  InkWell(
                    onTap: showOpeningBalanceForm,
                    child: Row(
                      children: [
                        const Icon(
                          Icons.account_balance_wallet_outlined,
                          color: Colors.teal,
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            'Opening Balance: ₹${startingBalance.toStringAsFixed(2)}',
                            style: const TextStyle(
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                        const Icon(Icons.edit, size: 18),
                      ],
                    ),
                  ),

                  const SizedBox(height: 20),

                  Row(
                    children: [
                      Expanded(
                        child: summaryCard(
                          'Income',
                          '₹${totalIncome.toStringAsFixed(2)}',
                          Colors.green,
                          Icons.arrow_downward,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: summaryCard(
                          'Expenses',
                          '₹${totalExpenses.toStringAsFixed(2)}',
                          Colors.red,
                          Icons.arrow_upward,
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 16),

                  Row(
                    children: [
                      Expanded(
                        child: ElevatedButton.icon(
                          onPressed: () => showIncomeForm(),
                          icon: const Icon(Icons.add),
                          label: const Text('Add Income'),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.green,
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.all(14),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: ElevatedButton.icon(
                          onPressed: () => showExpenseForm(),
                          icon: const Icon(Icons.remove),
                          label: const Text('Add Expense'),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.teal,
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.all(14),
                          ),
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 25),

                  const Text(
                    'Recent Transactions',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),

                  const SizedBox(height: 10),

                  Expanded(
                    child: transactions.isEmpty
                        ? const Center(
                            child: Text('No transactions added yet'),
                          )
                        : ListView.builder(
                            itemCount: transactions.length,
                            itemBuilder: (context, index) {
                              final transaction = transactions[index];
                              final isIncome =
                                  transaction['isIncome'] as bool;

                              if (isIncome) {
                                final income =
                                    transaction['item'] as Income;

                                return transactionTile(
                                  title: income.title,
                                  category: income.category,
                                  amount: income.amount,
                                  isIncome: true,
                                  onEdit: () => showIncomeForm(
                                    existingIncome: income,
                                  ),
                                  onDelete: () => deleteIncome(income),
                                );
                              }

                              final expense =
                                  transaction['item'] as Expense;

                              return transactionTile(
                                title: expense.title,
                                category: expense.category,
                                amount: expense.amount,
                                isIncome: false,
                                onEdit: () => showExpenseForm(
                                  existingExpense: expense,
                                ),
                                onDelete: () => deleteExpense(expense),
                              );
                            },
                          ),
                  ),
                ],
              ),
            ),
    );
  }
}
