import 'package:cloud_firestore/cloud_firestore.dart';

class ScheduleStore {
  static final FirebaseFirestore _db = FirebaseFirestore.instance;
  static final CollectionReference<Map<String, dynamic>> _col =
      _db.collection('schedules');

  static String _safe(String s) =>
      s.trim().toLowerCase().replaceAll(RegExp(r'[^a-z0-9]+'), '_');

  // Unique doc id per route+date+time (prevents duplicates)
  static String _scheduleDocId({
    required String from,
    required String to,
    required String date,
    required String time,
  }) {
    return "${_safe(from)}_${_safe(to)}_${_safe(date)}_${_safe(time)}";
  }

  /// Add schedule (create/overwrite)
  static Future<void> addSchedule({
    required String from,
    required String to,
    required String date,
    required String time,
  }) async {
    final docId = _scheduleDocId(from: from, to: to, date: date, time: time);
    await _col.doc(docId).set({
      'from': from,
      'to': to,
      'date': date,
      'time': time,
      'createdAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));
  }

  /// Delete schedule by docId
  static Future<void> deleteSchedule(String docId) async {
    await _col.doc(docId).delete();
  }

  /// Admin: stream all schedules
  static Stream<QuerySnapshot<Map<String, dynamic>>> streamAllSchedules() {
    return _col.orderBy('createdAt', descending: true).snapshots();
  }

  /// Passenger: stream schedules for selected route
  static Stream<QuerySnapshot<Map<String, dynamic>>> streamRouteSchedules({
    required String from,
    required String to,
  }) {
    return _col
        .where('from', isEqualTo: from)
        .where('to', isEqualTo: to)
        .snapshots();
  }

  /// Passenger: stream routes (unique) from schedules collection
  static Stream<List<Map<String, String>>> streamRoutesFromSchedules() {
    return _col.snapshots().map((snap) {
      final set = <String>{};
      final routes = <Map<String, String>>[];

      for (final doc in snap.docs) {
        final data = doc.data();
        final from = (data['from'] ?? '').toString();
        final to = (data['to'] ?? '').toString();
        if (from.isEmpty || to.isEmpty) continue;

        final key = "$from->$to";
        if (set.add(key)) {
          routes.add({'from': from, 'to': to});
        }
      }

      // optional: sort A-Z
      routes.sort((a, b) =>
          ("${a['from']}->${a['to']}").compareTo("${b['from']}->${b['to']}"));

      return routes;
    });
  }
}
