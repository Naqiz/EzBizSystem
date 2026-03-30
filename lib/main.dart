import 'package:flutter/material.dart';
import 'package:assignment_1/pages/Add_Expense.dart';
import 'package:assignment_1/pages/Transaction_History.dart';
import 'package:assignment_1/pages/Expense_analysis.dart';
import 'package:assignment_1/pages/Profile.dart';
import 'package:assignment_1/pages/CurrencyPage.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';
import 'models/local_transaction.dart';
import 'services/transaction_service.dart';
import 'models/transaction_model.dart';
import 'services/notification_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  await NotificationService.init();

  if (kIsWeb) {
    await Firebase.initializeApp(
      options: const FirebaseOptions(
        apiKey: "AIzaSyALCIpWVLCIow8Tz0UTGhrtyod9IQB0VVg",
        appId: "1:315657283467:web:1d16004cd0fa259f6c718e",
        messagingSenderId: "315657283467",
        projectId: "expensetrackercsc2813",
        storageBucket: "expensetrackercsc2813.firebasestorage.app",
      ),
    );
  } else {
    await Firebase.initializeApp();
  }

  runApp(const MyApp());
}

class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  ThemeMode _themeMode = ThemeMode.system; // Changed to system for automatic dark mode

  void _toggleTheme(bool isDark) {
    setState(() {
      _themeMode = isDark ? ThemeMode.dark : ThemeMode.light;
    });
  }

  void _resetAllSettings() {
    setState(() {
      _themeMode = ThemeMode.system; // Reset to system mode
    });
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Finance Tracker',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.indigo),
        useMaterial3: true,
      ),
      darkTheme: ThemeData.dark(useMaterial3: true),
      themeMode: _themeMode,
      home: Builder(
        builder: (context) {
          // Detect if dark mode is active (either via manual override or system setting)
          final bool isDarkModeActive = _themeMode == ThemeMode.system
              ? MediaQuery.platformBrightnessOf(context) == Brightness.dark
              : _themeMode == ThemeMode.dark;

          return MyHomePage(
            onThemeChanged: _toggleTheme,
            isDarkMode: isDarkModeActive,
            onResetAllSettings: _resetAllSettings,
          );
        }
      ),
    );
  }
}

class MyHomePage extends StatefulWidget {
  final Function(bool) onThemeChanged;
  final bool isDarkMode;
  final VoidCallback onResetAllSettings;

  const MyHomePage({
    super.key,
    required this.onThemeChanged,
    required this.isDarkMode,
    required this.onResetAllSettings,
  });

  @override
  State<MyHomePage> createState() => _MyHomePageState();
}

class _MyHomePageState extends State<MyHomePage> {
  int _selectedIndex = 1;
  double _savingsGoal = 0.00; 
  final TransactionService _transactionService = TransactionService();

  void _resetData() {
    setState(() {
      _savingsGoal = 0.00;
      widget.onResetAllSettings();
    });
  }

  void _updateSavingsGoal(double newGoal) {
    setState(() {
      _savingsGoal = newGoal;
    });
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<List<TransactionModel>>(
      stream: _transactionService.streamTransactions(),
      builder: (context, snapshot) {
        double balance = 0.0;
        double income = 0.0;
        double expenses = 0.0;
        List<Transaction> legacyTransactions = [];

        if (snapshot.hasData) {
          for (var tx in snapshot.data!) {
            if (tx.type == 'income') {
              balance += tx.amount;
              income += tx.amount;
            } else {
              balance -= tx.amount;
              expenses += tx.amount;
            }
            legacyTransactions.add(Transaction(
              category: tx.category,
              type: tx.type == 'income' ? 'Income' : 'Expenses',
              amount: tx.amount,
              date: tx.date,
            ));
          }
        }

        final List<Widget> pages = [
          const CurrencyPage(),
          HomeView(
            balance: balance,
            income: income,
            expenses: expenses,
            savingsGoal: _savingsGoal,
            transactions: legacyTransactions,
            onResetData: _resetData,
            onUpdateSavingsGoal: _updateSavingsGoal,
            isDarkMode: widget.isDarkMode,
            onThemeChanged: widget.onThemeChanged,
          ),
          AddExpensePage(onSave: (amount, type, category, date) {
            // Firestore handled in AddExpensePage
          }),
          ExpenseAnalysisPage(transactions: legacyTransactions),
          TransactionHistoryPage(),
        ];

        return Scaffold(
          body: pages[_selectedIndex],
          bottomNavigationBar: BottomNavigationBar(
            type: BottomNavigationBarType.fixed,
            currentIndex: _selectedIndex,
            onTap: (index) {
              setState(() {
                _selectedIndex = index;
              });
            },
            items: const [
              BottomNavigationBarItem(icon: Icon(Icons.currency_exchange), label: 'Currency'),
              BottomNavigationBarItem(icon: Icon(Icons.home), label: 'Home'),
              BottomNavigationBarItem(icon: Icon(Icons.add_circle_outline), label: 'Add'),
              BottomNavigationBarItem(icon: Icon(Icons.pie_chart), label: 'Expenses'),
              BottomNavigationBarItem(icon: Icon(Icons.history), label: 'History'),
            ],
          ),
        );
      }
    );
  }
}

// --- Page 1: Home View ---
class HomeView extends StatelessWidget {
  final double balance;
  final double income;
  final double expenses;
  final double savingsGoal;
  final List<Transaction> transactions;
  final VoidCallback onResetData;
  final Function(double) onUpdateSavingsGoal;
  final bool isDarkMode;
  final Function(bool) onThemeChanged;

  const HomeView({
    super.key,
    required this.balance,
    required this.income,
    required this.expenses,
    required this.savingsGoal,
    required this.transactions,
    required this.onResetData,
    required this.onUpdateSavingsGoal,
    required this.isDarkMode,
    required this.onThemeChanged,
  });

  double _getTodayAmount() {
    final today = DateTime.now();
    double totalToday = 0;
    for (var tx in transactions) {
      if (tx.date.year == today.year && tx.date.month == today.month && tx.date.day == today.day) {
        if (tx.type == 'Expenses') {
          totalToday -= tx.amount;
        } else {
          totalToday += tx.amount;
        }
      }
    }
    return totalToday;
  }

  void _showNotificationInbox(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Notification Inbox', style: TextStyle(fontWeight: FontWeight.bold)),
        content: const SizedBox(
          height: 100,
          child: Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.notifications_off_outlined, size: 40, color: Colors.grey),
                SizedBox(height: 8),
                Text('No notifications yet', style: TextStyle(color: Colors.grey)),
              ],
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final bool isDark = Theme.of(context).brightness == Brightness.dark;
    double progress = (balance > 0 && savingsGoal > 0) ? (balance / savingsGoal).clamp(0.0, 1.0) : 0.0;
    double todayAmount = _getTodayAmount();

    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Finance Overview', 
          style: TextStyle(
            color: isDark ? Colors.white : Colors.black, 
            fontWeight: FontWeight.bold
          )
        ),
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
        leading: IconButton(
          onPressed: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => ProfilePage(
                  onResetData: onResetData,
                  savingsGoal: savingsGoal,
                  onUpdateSavingsGoal: onUpdateSavingsGoal,
                  isDarkMode: isDarkMode,
                  onThemeChanged: onThemeChanged,
                ),
              ),
            );
          },
          icon: Icon(Icons.account_circle, color: isDark ? Colors.white : Colors.black),
        ),
        actions: [
          IconButton(
            onPressed: () => _showNotificationInbox(context),
            icon: Icon(Icons.notifications_none, color: isDark ? Colors.white : Colors.black),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Card(
              elevation: 4,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              color: isDark ? Colors.grey.shade900 : Theme.of(context).colorScheme.primary,
              child: Padding(
                padding: const EdgeInsets.all(24.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Current Balance', style: TextStyle(color: Colors.white70, fontSize: 16)),
                    const SizedBox(height: 8),
                    Text(
                      'RM ${balance.toStringAsFixed(2)}',
                      style: const TextStyle(color: Colors.white, fontSize: 32, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 20),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text('Savings Goal Progress', style: TextStyle(color: Colors.white70, fontSize: 14)),
                            Text('${(progress * 100).toStringAsFixed(0)}%', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                          ],
                        ),
                        const SizedBox(height: 8),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(10),
                          child: LinearProgressIndicator(
                            value: progress,
                            backgroundColor: Colors.white24,
                            valueColor: const AlwaysStoppedAnimation<Color>(Colors.greenAccent),
                            minHeight: 8,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Goal: RM ${savingsGoal.toStringAsFixed(0)}',
                          style: const TextStyle(color: Colors.white70, fontSize: 12),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),
            Row(
              children: [
                Expanded(child: _buildInfoCard(context, title: 'Income', amount: 'RM ${income.toStringAsFixed(2)}', icon: Icons.arrow_downward, iconColor: Colors.green)),
                const SizedBox(width: 12),
                Expanded(child: _buildInfoCard(context, title: 'Expenses', amount: 'RM ${expenses.toStringAsFixed(2)}', icon: Icons.arrow_upward, iconColor: Colors.red)),
              ],
            ),
            const SizedBox(height: 24),
            Text(
              'Simple Summary', 
              style: TextStyle(
                fontSize: 18, 
                fontWeight: FontWeight.bold,
                color: isDark ? Colors.white : Colors.black,
              )
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: _buildSummaryCard(
                    context,
                    'Today', 
                    '${todayAmount >= 0 ? '' : '-'}RM ${todayAmount.abs().toStringAsFixed(2)}', 
                    Icons.today
                  )
                ),
                const SizedBox(width: 12),
                Expanded(child: _buildSummaryCard(context, 'This Month', '-RM ${expenses.toStringAsFixed(2)}', Icons.calendar_month)),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoCard(BuildContext context, {required String title, required String amount, required IconData icon, required Color iconColor}) {
    final bool isDark = Theme.of(context).brightness == Brightness.dark;
    return Card(
      elevation: 2,
      color: isDark ? Colors.grey.shade900 : Colors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            CircleAvatar(backgroundColor: iconColor.withOpacity(0.1), child: Icon(icon, color: iconColor)),
            const SizedBox(height: 8),
            Text(title, style: const TextStyle(color: Colors.grey)),
            Text(
              amount, 
              style: TextStyle(
                fontSize: 16, 
                fontWeight: FontWeight.bold,
                color: isDark ? Colors.white : Colors.black,
              )
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSummaryCard(BuildContext context, String period, String amount, IconData icon) {
    final bool isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isDark ? Colors.grey.shade900 : Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: isDark ? Colors.black.withOpacity(0.5) : Colors.grey.withOpacity(0.1), 
            spreadRadius: 1, 
            blurRadius: 4, 
            offset: const Offset(0, 2)
          )
        ],
      ),
      child: Row(
        children: [
          Icon(icon, size: 20, color: Colors.indigo),
          const SizedBox(width: 12),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(period, style: const TextStyle(fontSize: 12, color: Colors.grey)),
              Text(
                amount, 
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  color: isDark ? Colors.white : Colors.black,
                )
              ),
            ],
          )
        ],
      ),
    );
  }
}
