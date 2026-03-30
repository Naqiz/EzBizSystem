import 'package:cloud_firestore/cloud_firestore.dart';

class TransactionModel {
  final String id;
  final String type; // "income" or "expense"
  final double amount;
  final String category;
  final DateTime date;
  final String? note;
  final String? localImagePath; // receipt/profile path on device (optional)
  final DateTime createdAt;

  TransactionModel({
    required this.id,
    required this.type,
    required this.amount,
    required this.category,
    required this.date,
    required this.createdAt,
    this.note,
    this.localImagePath,
  });

  Map<String, dynamic> toMap() {
    return {
      "type": type,
      "amount": amount,
      "category": category,
      "date": Timestamp.fromDate(date),
      "note": note,
      "localImagePath": localImagePath,
      "createdAt": Timestamp.fromDate(createdAt),
    };
  }

  static TransactionModel fromDoc(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;

    return TransactionModel(
      id: doc.id,
      type: (data["type"] ?? "").toString(),
      amount: (data["amount"] as num).toDouble(),
      category: (data["category"] ?? "").toString(),
      date: (data["date"] as Timestamp).toDate(),
      note: data["note"]?.toString(),
      localImagePath: data["localImagePath"]?.toString(),
      createdAt: (data["createdAt"] as Timestamp).toDate(),
    );
  }
}
