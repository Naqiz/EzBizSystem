import 'package:flutter/material.dart';
import '../services/transaction_service.dart';
import '../models/transaction_model.dart';
import '../services/notification_service.dart';

class AddExpensePage extends StatefulWidget {
  final Function(double amount, String type, String category, DateTime date) onSave;
  final TransactionModel? existing;

  const AddExpensePage({
    super.key,
    required this.onSave,
    this.existing,
  });

  @override
  State<AddExpensePage> createState() => _AddExpensePageState();
}


class _AddExpensePageState extends State<AddExpensePage> {
  final _amountController = TextEditingController();
  String _selectedType = 'Expenses';
  String _selectedCategory = 'Food';
  DateTime _selectedDate = DateTime.now();
  final TransactionService _service = TransactionService();
  bool _isSaving = false;

  final List<String> _types = ['Income', 'Expenses'];
  final List<String> _categories = ['Food', 'Transport', 'Bills', 'Shopping'];

  Future<void> _pickDate() async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(2000),
      lastDate: DateTime(2101),
    );
    if (picked != null && picked != _selectedDate) {
      setState(() {
        _selectedDate = picked;
      });
    }
  }
  @override
  void initState() {
    super.initState();

    final ex = widget.existing;
    if (ex != null) {
      _amountController.text = ex.amount.toStringAsFixed(2);
      _selectedType = ex.type == 'income' ? 'Income' : 'Expenses';
      _selectedCategory = ex.category;
      _selectedDate = ex.date;
    }
  }

  @override
  Widget build(BuildContext context) {
    bool isIncome = _selectedType == 'Income';

    return Scaffold(
      appBar: AppBar(
        title: const Text('Add Transaction', style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold)),
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text('Amount', style: TextStyle(fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            TextField(
              controller: _amountController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                prefixText: 'RM ',
                border: OutlineInputBorder(),
                hintText: '0.00',
              ),
            ),
            const SizedBox(height: 20),
            const Text('Transaction Type', style: TextStyle(fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            DropdownButtonFormField<String>(
              value: _selectedType,
              items: _types.map((type) => DropdownMenuItem(value: type, child: Text(type))).toList(),
              onChanged: (value) {
                setState(() {
                  _selectedType = value!;
                  if (_selectedType == 'Income') {
                    _selectedCategory = 'Income'; 
                  } else {
                    _selectedCategory = 'Food';
                  }
                });
              },
              decoration: const InputDecoration(border: OutlineInputBorder()),
            ),
            if (!isIncome) ...[
              const SizedBox(height: 20),
              const Text('Category', style: TextStyle(fontWeight: FontWeight.bold)),
              const SizedBox(height: 8),
              DropdownButtonFormField<String>(
                value: _selectedCategory,
                items: _categories.map((cat) => DropdownMenuItem(value: cat, child: Text(cat))).toList(),
                onChanged: (value) => setState(() => _selectedCategory = value!),
                decoration: const InputDecoration(border: OutlineInputBorder()),
              ),
            ],
            const SizedBox(height: 20),
            const Text('Date', style: TextStyle(fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            InkWell(
              onTap: _pickDate,
              child: Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  border: Border.all(color: Colors.grey),
                  borderRadius: BorderRadius.circular(4),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text("${_selectedDate.toLocal()}".split(' ')[0]),
                    const Icon(Icons.calendar_today, size: 20),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 40),
            ElevatedButton(
              onPressed: _isSaving ? null : () async {
                final double? amount = double.tryParse(_amountController.text);

                if (amount == null || amount <= 0) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Please enter a valid amount')),
                  );
                  return;
                }

                setState(() => _isSaving = true);

                try {
                  final bool isIncomeType = _selectedType == 'Income';
                  final String finalCategory = _selectedCategory;


                  // Save to Firestore
                  if (widget.existing == null) {
                    await _service.addTransaction(
                      type: isIncomeType ? 'income' : 'expense',
                      amount: amount,
                      category: finalCategory,
                      date: _selectedDate,
                      note: null,
                      localImagePath: null,
                    );
                    
                    // Show Notification
                    await NotificationService.showNotification(
                      'Transaction Added',
                      '${isIncomeType ? 'Income' : 'Expense'} RM ${amount.toStringAsFixed(2)} successfully added'
                    );
                  } else {
                    await _service.updateTransaction(
                      id: widget.existing!.id,
                      type: isIncomeType ? 'income' : 'expense',
                      amount: amount,
                      category: finalCategory,
                      date: _selectedDate,
                      note: null,
                      localImagePath: null,
                    );
                  }


                  if (!mounted) return;

                  if (widget.existing == null) {
                    _amountController.clear();
                  }


                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(widget.existing == null
                          ? 'Transaction Saved'
                          : 'Transaction Updated'),
                    ),
                  );
                  if (widget.existing != null) {
                    Navigator.pop(context);
                  }


                  widget.onSave(amount, _selectedType, finalCategory, _selectedDate);



                } catch (e) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('Failed to save: $e')),
                  );
                } finally {
                  if (mounted) setState(() => _isSaving = false);
                }
              },

              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 16),
                backgroundColor: Theme.of(context).colorScheme.primary,
                foregroundColor: Colors.white,
              ),
              child: Text(_isSaving
                  ? 'Saving...'
                  : (widget.existing == null ? 'Save Transaction' : 'Update Transaction')),


            ),
          ],

        ),
      ),
    );
  }
}
