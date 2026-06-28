// lib/firestore_service.dart

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:kashly/components/settings_page.dart';

class FirestoreService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  String get _uid => FirebaseAuth.instance.currentUser!.uid;

  // ---- Add a new transaction ----
  Future<void> addTransaction({
    required double amount,
    required String type,
    required String category,
    required DateTime date,
    required String description,
  }) {
    return _firestore
        .collection('users')
        .doc(_uid)
        .collection('transactions')
        .add({
          'amount': amount,
          'type': type,
          'category': category,
          'date': Timestamp.fromDate(date),
          'description': description,
          'createdAt': FieldValue.serverTimestamp(),
        });
  }

  // ---- Get a stream of transactions ordered by date (descending) ----
  Stream<QuerySnapshot<Map<String, dynamic>>> transactionsStream() {
    return _firestore
        .collection('users')
        .doc(_uid)
        .collection('transactions')
        .orderBy('date', descending: true)
        .snapshots();
  }

  // ---- Add a budget ----
  Future<void> setBudget({
    required String category,
    required double limit,
    required String period,
  }) {
    return _firestore
        .collection('users')
        .doc(_uid)
        .collection('budgets')
        .doc(period + '_' + category) // e.g. "2025-06_Food"
        .set({
          'category': category,
          'limit': limit,
          'period': period,
          'createdAt': FieldValue.serverTimestamp(),
        });
  }

  // ---- Stream for budgets ----
  Stream<QuerySnapshot<Map<String, dynamic>>> budgetsStream({
    required String period,
  }) {
    return _firestore
        .collection('users')
        .doc(_uid)
        .collection('budgets')
        .where('period', isEqualTo: period)
        .snapshots();
  }

  // ---- Add/update a savings plan ----
  Future<void> upsertSavingsPlan({
    required String planId, // e.g. a random ID or docRef.id
    required String title,
    required double targetAmount,
    required double currentAmount,
    required DateTime dueDate,
  }) {
    return _firestore
        .collection('users')
        .doc(_uid)
        .collection('savingsPlans')
        .doc(planId)
        .set({
          'title': title,
          'targetAmount': targetAmount,
          'currentAmount': currentAmount,
          'dueDate': Timestamp.fromDate(dueDate),
          'createdAt': FieldValue.serverTimestamp(),
        });
  }

  // ---- Stream for savings plans ----
  Stream<QuerySnapshot<Map<String, dynamic>>> savingsPlansStream() {
    return _firestore
        .collection('users')
        .doc(_uid)
        .collection('savingsPlans')
        .orderBy('dueDate')
        .snapshots();
  }

  /// Stream of "cards" documents under users/{uid}/cards
  Stream<QuerySnapshot<Map<String, dynamic>>> cardsStream() {
    return _firestore
        .collection('users')
        .doc(_uid)
        .collection('cards')
        .orderBy('name')
        .snapshots();
  }

  /// Add a new card (with masked number) under users/{uid}/cards
  Future<void> addCard({required String name, required String maskedNumber}) {
    return _firestore.collection('users').doc(_uid).collection('cards').add({
      'name': name,
      'number': maskedNumber,
      'createdAt': FieldValue.serverTimestamp(),
    });
  }

  /// Delete a card document by its ID
  Future<void> deleteCard(String cardId) {
    return _firestore
        .collection('users')
        .doc(_uid)
        .collection('cards')
        .doc(cardId)
        .delete();
  }

  /// Persist a user profile change (displayName, email) under /users/{uid}
  Future<void> updateUserProfile({
    required String displayName,
    required String email,
  }) {
    return _firestore.collection('users').doc(_uid).set({
      'displayName': displayName,
      'email': email,
      'updatedAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));
  }

  /// Persist the user's chosen theme under /users/{uid}/settings/theme
  Future<void> setUserTheme(AppTheme theme) {
    final modeString = {
      AppTheme.light: 'light',
      AppTheme.dark: 'dark',
      AppTheme.system: 'system',
    }[theme]!;

    return _firestore
        .collection('users')
        .doc(_uid)
        .collection('settings')
        .doc('theme')
        .set({
          'mode': modeString,
          'updatedAt': FieldValue.serverTimestamp(),
        }, SetOptions(merge: true));
  }

  /// Retrieve the user's saved theme
  Future<AppTheme?> getUserTheme() async {
    final docSnap = await _firestore
        .collection('users')
        .doc(_uid)
        .collection('settings')
        .doc('theme')
        .get();

    if (!docSnap.exists) return null;
    final data = docSnap.data()!;
    final mode = data['mode'] as String?;
    switch (mode) {
      case 'light':
        return AppTheme.light;
      case 'dark':
        return AppTheme.dark;
      case 'system':
        return AppTheme.system;
      default:
        return null;
    }
  }

  /// Persist a notification setting (spendingAlerts or billReminders)
  Future<void> setNotificationSetting({
    required String field, // 'spendingAlerts' or 'billReminders'
    required bool value,
  }) {
    return _firestore
        .collection('users')
        .doc(_uid)
        .collection('settings')
        .doc('notifications')
        .set({
          field: value,
          'updatedAt': FieldValue.serverTimestamp(),
        }, SetOptions(merge: true));
  }

  /// Retrieve notification settings as a map
  Future<Map<String, dynamic>?> getUserNotificationSettings() async {
    final docSnap = await _firestore
        .collection('users')
        .doc(_uid)
        .collection('settings')
        .doc('notifications')
        .get();

    if (!docSnap.exists) return null;
    return docSnap.data();
  }

  /// Stream of transactions in the date range [start, end)
  Stream<QuerySnapshot<Map<String, dynamic>>> monthlyTransactionsStream({
    required DateTime start,
    required DateTime end,
  }) {
    return _firestore
        .collection('users')
        .doc(_uid)
        .collection('transactions')
        .where('date', isGreaterThanOrEqualTo: Timestamp.fromDate(start))
        .where('date', isLessThan: Timestamp.fromDate(end))
        .orderBy('date', descending: true)
        .snapshots();
  }

  /// ---- Persist "manual income" for the dashboard under /users/{uid}/settings/dashboard ----
  Future<void> setDashboardIncome(double income) {
    return _firestore
        .collection('users')
        .doc(_uid)
        .collection('settings')
        .doc('dashboard')
        .set({
          'manualIncome': income,
          'updatedAt': FieldValue.serverTimestamp(),
        }, SetOptions(merge: true));
  }

  /// Retrieve the stored "manual income" (if any) for the dashboard
  Future<double?> getDashboardIncome() async {
    final docSnap = await _firestore
        .collection('users')
        .doc(_uid)
        .collection('settings')
        .doc('dashboard')
        .get();
    if (!docSnap.exists) return null;
    final data = docSnap.data()!;
    final mi = data['manualIncome'] as num?;
    return mi?.toDouble();
  }

  /// ---- New: Stream all account balances under /users/{uid}/accounts ----
  Stream<QuerySnapshot<Map<String, dynamic>>> accountsStream() {
    return _firestore
        .collection('users')
        .doc(_uid)
        .collection('accounts')
        .snapshots();
  }

  /// Write a single account’s balance under /users/{uid}/accounts/{accountName} ----
  Future<void> setAccountBalance({
    required String accountName, // e.g. "wallet" or "bank"
    required double balance,
  }) {
    return _firestore
        .collection('users')
        .doc(_uid)
        .collection('accounts')
        .doc(accountName)
        .set({'balance': balance, 'updatedAt': FieldValue.serverTimestamp()});
  }
}
