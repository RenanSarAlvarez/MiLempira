import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/financial_transaction.dart';

final transactionRepositoryProvider =
    Provider<TransactionRepository>((ref) {
  return TransactionRepository(
    FirebaseFirestore.instance,
  );
});

final transactionsProvider = StreamProvider.autoDispose
    .family<List<FinancialTransaction>, String>((ref, uid) {
  return ref
      .watch(transactionRepositoryProvider)
      .watchTransactions(uid);
});

class TransactionRepository {
  final FirebaseFirestore _firestore;

  TransactionRepository(this._firestore);

  CollectionReference<Map<String, dynamic>> _collection(
    String uid,
  ) {
    return _firestore
        .collection('users')
        .doc(uid)
        .collection('transactions');
  }

  Stream<List<FinancialTransaction>> watchTransactions(
    String uid,
  ) {
    return _collection(uid)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs.map((document) {
        return FinancialTransaction.fromMap(
          document.id,
          document.data(),
        );
      }).toList();
    });
  }

  Future<void> addTransaction({
    required String uid,
    required String type,
    required int amountMinor,
    required String description,
    required String categoryId,
  }) async {
    final cleanDescription = description.trim();

    if (type != 'income' && type != 'expense') {
      throw ArgumentError('Tipo de transacción inválido.');
    }

    if (amountMinor <= 0 || amountMinor > 100000000) {
      throw ArgumentError('Monto inválido.');
    }

    if (cleanDescription.isEmpty ||
        cleanDescription.length > 120) {
      throw ArgumentError('Descripción inválida.');
    }

    final categories = type == 'income'
        ? FinancialTransaction.incomeCategories
        : FinancialTransaction.expenseCategories;

    if (!categories.containsKey(categoryId)) {
      throw ArgumentError('Categoría inválida.');
    }

    await _collection(uid).add({
      'type': type,
      'amountMinor': amountMinor,
      'description': cleanDescription,
      'categoryId': categoryId,
      'currency': 'HNL',
      'source': 'manual',
      'date': FieldValue.serverTimestamp(),
      'createdAt': FieldValue.serverTimestamp(),
    });
  }

  Future<void> deleteTransaction({
    required String uid,
    required String transactionId,
  }) async {
    await _collection(uid).doc(transactionId).delete();
  }
}