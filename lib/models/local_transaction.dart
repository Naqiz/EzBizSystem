class Transaction {
  final String category;
  final String type; // "Income" / "Expenses"
  final double amount;
  final DateTime date;

  Transaction({
    required this.category,
    required this.type,
    required this.amount,
    required this.date,
  });
}
