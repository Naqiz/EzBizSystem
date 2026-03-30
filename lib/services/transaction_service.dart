import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/transaction_model.dart';

class TransactionService {
  final _col = FirebaseFirestore.instance.collection("transactions");

  Stream<List<TransactionModel>> streamTransactions() {
    return _col
        .orderBy("date", descending: true)
        .snapshots()
        .map((snapshot) =>
        snapshot.docs.map((doc) => TransactionModel.fromDoc(doc)).toList());
  }

  Future<void> addTransaction({
    required String type,
    required double amount,
    required String category,
    required DateTime date,
    String? note,
    String? localImagePath,
  }) async {
    final model = TransactionModel(
      id: "",
      type: type,
      amount: amount,
      category: category,
      date: date,
      note: note,
      localImagePath: localImagePath,
      createdAt: DateTime.now(),
    );

    await _col.add(model.toMap());
  }

  Future<void> updateTransaction({
    required String id,
    required String type,
    required double amount,
    required String category,
    required DateTime date,
    String? note,
    String? localImagePath,
  }) async {
    await _col.doc(id).update({
      "type": type,
      "amount": amount,
      "category": category,
      "date": Timestamp.fromDate(date),
      "note": note,
      "localImagePath": localImagePath,
    });
  }

  Future<void> deleteTransaction(String id) async {
    await _col.doc(id).delete();
  }
}
