import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:health_fitness_tracker/data/profile/profile_repository.dart';
import 'package:health_fitness_tracker/domain/api_models.dart';
import 'package:health_fitness_tracker/domain/log_entry.dart';

/// `users/{uid}/logs`, `daily` and `weekly` (PRD-02 §1.2). Logs are
/// client-written; daily/weekly are server-written and only read here.
///
/// Writes return immediately with the new id: with offline persistence the
/// write is applied locally at once and its [Future] (passed to [onSynced])
/// completes only when the server acknowledges it (FB-04/NFR-04).
abstract interface class LogRepository {
  Stream<List<LogEntry>> watchDay(String uid, String dateKey);

  /// Adds a log; [onSynced] fires when the server has the write.
  String add(
    String uid, {
    required LogType type,
    required String dateKey,
    required DateTime loggedAt,
    required Map<String, Object?> value,
    void Function()? onSynced,
  });

  /// Updates the value (and optionally the day) of an existing log.
  void update(
    String uid,
    LogEntry entry, {
    required Map<String, Object?> value,
    String? dateKey,
    void Function()? onSynced,
  });

  void delete(String uid, String logId, {void Function()? onSynced});

  /// Re-creates a deleted log (Undo). `createdAt` is server time again.
  void restore(String uid, LogEntry entry, {void Function()? onSynced});

  Stream<DailyScore?> watchDaily(String uid, String dateKey);

  Stream<WeeklyReport?> watchWeekly(String uid, String weekId);
}

class FirestoreLogRepository implements LogRepository {
  FirestoreLogRepository(this._db);

  final FirebaseFirestore _db;

  CollectionReference<Map<String, dynamic>> _logs(String uid) =>
      _db.collection('users').doc(uid).collection('logs');

  static Object? _revive(Object? v) {
    if (v is Timestamp) return v.toDate();
    if (v is Map) return v.map((k, e) => MapEntry('$k', _revive(e)));
    if (v is List) return v.map(_revive).toList();
    return v;
  }

  static LogEntry? _toEntry(DocumentSnapshot<Map<String, dynamic>> doc) {
    final d = doc.data();
    if (d == null) return null;
    final type = LogType.tryParse(d['type']);
    final loggedAt = d['loggedAt'];
    if (type == null || loggedAt is! Timestamp) return null;
    final created = d['createdAt'];
    return LogEntry(
      id: doc.id,
      type: type,
      dateKey: '${d['dateKey']}',
      loggedAt: loggedAt.toDate(),
      createdAt: created is Timestamp ? created.toDate() : null,
      value: d['value'] is Map
          ? (d['value'] as Map).cast<String, Object?>()
          : const {},
      pending: doc.metadata.hasPendingWrites,
    );
  }

  void _track(Future<void> write, void Function()? onSynced) {
    unawaited(
      write.then((_) => onSynced?.call()).catchError((Object _) {
        // Rejected by the rules or failed permanently: the local snapshot
        // rolls back on its own; nothing to recompute.
      }),
    );
  }

  @override
  Stream<List<LogEntry>> watchDay(String uid, String dateKey) {
    return _logs(uid)
        .where('dateKey', isEqualTo: dateKey)
        .orderBy('loggedAt')
        .snapshots(includeMetadataChanges: true)
        .map((s) => s.docs.map(_toEntry).nonNulls.toList());
  }

  @override
  String add(
    String uid, {
    required LogType type,
    required String dateKey,
    required DateTime loggedAt,
    required Map<String, Object?> value,
    void Function()? onSynced,
  }) {
    final ref = _logs(uid).doc();
    _track(
      ref.set({
        'type': type.name,
        'dateKey': dateKey,
        'loggedAt': Timestamp.fromDate(loggedAt),
        'createdAt': FieldValue.serverTimestamp(),
        'value': value,
      }),
      onSynced,
    );
    return ref.id;
  }

  @override
  void update(
    String uid,
    LogEntry entry, {
    required Map<String, Object?> value,
    String? dateKey,
    void Function()? onSynced,
  }) {
    _track(
      _logs(uid).doc(entry.id).update({'value': value, 'dateKey': ?dateKey}),
      onSynced,
    );
  }

  @override
  void delete(String uid, String logId, {void Function()? onSynced}) {
    _track(_logs(uid).doc(logId).delete(), onSynced);
  }

  @override
  void restore(String uid, LogEntry entry, {void Function()? onSynced}) {
    _track(
      _logs(uid).doc(entry.id).set({
        'type': entry.type.name,
        'dateKey': entry.dateKey,
        'loggedAt': Timestamp.fromDate(entry.loggedAt),
        'createdAt': FieldValue.serverTimestamp(),
        'value': entry.value,
      }),
      onSynced,
    );
  }

  @override
  Stream<DailyScore?> watchDaily(String uid, String dateKey) {
    return _db
        .collection('users')
        .doc(uid)
        .collection('daily')
        .doc(dateKey)
        .snapshots()
        .map((s) => DailyScore.fromApi(_revive(s.data())));
  }

  @override
  Stream<WeeklyReport?> watchWeekly(String uid, String weekId) {
    return _db
        .collection('users')
        .doc(uid)
        .collection('weekly')
        .doc(weekId)
        .snapshots()
        .map((s) => WeeklyReport.fromApi(_revive(s.data()), week: weekId));
  }
}

final logRepositoryProvider = Provider<LogRepository>(
  (ref) => FirestoreLogRepository(ref.watch(firestoreProvider)),
);
