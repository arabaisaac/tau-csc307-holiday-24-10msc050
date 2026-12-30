import 'package:flutter/material.dart';

void main() {
  runApp(const ExpenseTrackerApp());
}

class Transaction {
  final String id;
  final String title;
  final double amount;
  final String category;
  final DateTime date;
  final bool isIncome;

  Transaction({
    required this.id,
    required this.title,
    required this.amount,
    required this.category,
    required this.date,
    required this.isIncome,
  });
}

class ExpenseTrackerApp extends StatelessWidget {
  const ExpenseTrackerApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Expense Tracker',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.teal),
        useMaterial3: true,
      ),
      home: const ExpenseHomePage(),
    );
  }
}

class ExpenseHomePage extends StatefulWidget {
  const ExpenseHomePage({super.key});

  @override
  State<ExpenseHomePage> createState() => _ExpenseHomePageState();
}

class _ExpenseHomePageState extends State<ExpenseHomePage> {
  final List<Transaction> transactions = [];

  String selectedFilter = 'All';

  double get totalIncome {
    return transactions
        .where((transaction) => transaction.isIncome)
        .fold(0, (sum, transaction) => sum + transaction.amount);
  }

  double get totalExpenses {
    return transactions
        .where((transaction) => !transaction.isIncome)
        .fold(0, (sum, transaction) => sum + transaction.amount);
  }

  double get balance => totalIncome - totalExpenses;

  List<Transaction> get filteredTransactions {
    if (selectedFilter == 'Income') {
      return transactions.where((t) => t.isIncome).toList();
    }

    if (selectedFilter == 'Expenses') {
      return transactions.where((t) => !t.isIncome).toList();
    }

    return transactions;
  }

  Future<void> addTransaction() async {
    final result = await Navigator.push<Transaction>(
      context,
      MaterialPageRoute(builder: (context) => const AddTransactionPage()),
    );

    if (result != null) {
      setState(() {
        transactions.insert(0, result);
      });
    }
  }

  void deleteTransaction(Transaction transaction) {
    setState(() {
      transactions.remove(transaction);
    });

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('${transaction.title} deleted'),
        action: SnackBarAction(
          label: 'UNDO',
          onPressed: () {
            setState(() {
              transactions.insert(0, transaction);
            });
          },
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Expense & Budget Tracker'),
        centerTitle: true,
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: addTransaction,
        child: const Icon(Icons.add),
      ),
      body: Column(
        children: [
          Card(
            margin: const EdgeInsets.all(16),
            color: Theme.of(context).colorScheme.primaryContainer,
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                children: [
                  const Text('Current Balance'),
                  const SizedBox(height: 8),
                  Text(
                    '₦${balance.toStringAsFixed(2)}',
                    style: Theme.of(context).textTheme.headlineMedium,
                  ),
                  const SizedBox(height: 20),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [
                      Column(
                        children: [
                          const Text('Income'),
                          Text(
                            '₦${totalIncome.toStringAsFixed(2)}',
                            style: const TextStyle(
                              color: Colors.green,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                      Column(
                        children: [
                          const Text('Expenses'),
                          Text(
                            '₦${totalExpenses.toStringAsFixed(2)}',
                            style: const TextStyle(
                              color: Colors.red,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: DropdownButtonFormField<String>(
              initialValue: selectedFilter,
              decoration: const InputDecoration(
                labelText: 'Filter Transactions',
                border: OutlineInputBorder(),
              ),
              items: const [
                DropdownMenuItem(value: 'All', child: Text('All')),
                DropdownMenuItem(value: 'Income', child: Text('Income')),
                DropdownMenuItem(value: 'Expenses', child: Text('Expenses')),
              ],
              onChanged: (value) {
                if (value != null) {
                  setState(() {
                    selectedFilter = value;
                  });
                }
              },
            ),
          ),
          const SizedBox(height: 10),
          Expanded(
            child: filteredTransactions.isEmpty
                ? const Center(
                    child: Text('No transactions yet. Tap + to add one.'),
                  )
                : ListView.builder(
                    itemCount: filteredTransactions.length,
                    itemBuilder: (context, index) {
                      final transaction = filteredTransactions[index];

                      return Dismissible(
                        key: ValueKey(transaction.id),
                        direction: DismissDirection.endToStart,
                        background: Container(
                          color: Colors.red,
                          alignment: Alignment.centerRight,
                          padding: const EdgeInsets.only(right: 20),
                          child: const Icon(Icons.delete, color: Colors.white),
                        ),
                        onDismissed: (_) {
                          deleteTransaction(transaction);
                        },
                        child: ListTile(
                          leading: CircleAvatar(
                            child: Icon(
                              transaction.isIncome
                                  ? Icons.arrow_downward
                                  : Icons.arrow_upward,
                              color: transaction.isIncome
                                  ? Colors.green
                                  : Colors.red,
                            ),
                          ),
                          title: Text(transaction.title),
                          subtitle: Text(
                            '${transaction.category} • '
                            '${transaction.date.day}/'
                            '${transaction.date.month}/'
                            '${transaction.date.year}',
                          ),
                          trailing: Text(
                            '${transaction.isIncome ? '+' : '-'}'
                            '₦${transaction.amount.toStringAsFixed(2)}',
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              color: transaction.isIncome
                                  ? Colors.green
                                  : Colors.red,
                            ),
                          ),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}

class AddTransactionPage extends StatefulWidget {
  const AddTransactionPage({super.key});

  @override
  State<AddTransactionPage> createState() => _AddTransactionPageState();
}

class _AddTransactionPageState extends State<AddTransactionPage> {
  final formKey = GlobalKey<FormState>();

  final titleController = TextEditingController();
  final amountController = TextEditingController();

  String category = 'Food';
  bool isIncome = false;
  DateTime selectedDate = DateTime.now();

  final List<String> categories = [
    'Food',
    'Transport',
    'Education',
    'Bills',
    'Shopping',
    'Salary',
    'Business',
    'Other',
  ];

  Future<void> chooseDate() async {
    final pickedDate = await showDatePicker(
      context: context,
      initialDate: selectedDate,
      firstDate: DateTime(2020),
      lastDate: DateTime(2035),
    );

    if (pickedDate != null) {
      setState(() {
        selectedDate = pickedDate;
      });
    }
  }

  void saveTransaction() {
    if (!formKey.currentState!.validate()) {
      return;
    }

    final transaction = Transaction(
      id: DateTime.now().microsecondsSinceEpoch.toString(),
      title: titleController.text.trim(),
      amount: double.parse(amountController.text),
      category: category,
      date: selectedDate,
      isIncome: isIncome,
    );

    Navigator.pop(context, transaction);
  }

  @override
  void dispose() {
    titleController.dispose();
    amountController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Add Transaction')),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: formKey,
          child: ListView(
            children: [
              DropdownButtonFormField<bool>(
                initialValue: isIncome,
                decoration: const InputDecoration(
                  labelText: 'Transaction Type',
                  border: OutlineInputBorder(),
                ),
                items: const [
                  DropdownMenuItem(value: false, child: Text('Expense')),
                  DropdownMenuItem(value: true, child: Text('Income')),
                ],
                onChanged: (value) {
                  if (value != null) {
                    setState(() {
                      isIncome = value;
                    });
                  }
                },
              ),
              const SizedBox(height: 15),
              TextFormField(
                controller: titleController,
                decoration: const InputDecoration(
                  labelText: 'Transaction Title',
                  hintText: 'e.g. Bought lunch',
                  border: OutlineInputBorder(),
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Please enter a title';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 15),
              TextFormField(
                controller: amountController,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                decoration: const InputDecoration(
                  labelText: 'Amount (₦)',
                  border: OutlineInputBorder(),
                ),
                validator: (value) {
                  final amount = double.tryParse(value ?? '');

                  if (amount == null || amount <= 0) {
                    return 'Enter a valid amount greater than zero';
                  }

                  return null;
                },
              ),
              const SizedBox(height: 15),
              DropdownButtonFormField<String>(
                initialValue: category,
                decoration: const InputDecoration(
                  labelText: 'Category',
                  border: OutlineInputBorder(),
                ),
                items: categories.map((item) {
                  return DropdownMenuItem(value: item, child: Text(item));
                }).toList(),
                onChanged: (value) {
                  if (value != null) {
                    setState(() {
                      category = value;
                    });
                  }
                },
              ),
              const SizedBox(height: 15),
              ListTile(
                title: const Text('Transaction Date'),
                subtitle: Text(
                  '${selectedDate.day}/${selectedDate.month}/'
                  '${selectedDate.year}',
                ),
                trailing: const Icon(Icons.calendar_month),
                onTap: chooseDate,
              ),
              const SizedBox(height: 25),
              FilledButton.icon(
                onPressed: saveTransaction,
                icon: const Icon(Icons.save),
                label: const Text('Save Transaction'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
