import 'dart:math';
import 'package:cloud_firestore/cloud_firestore.dart';

class BookingStore {
  static final FirebaseFirestore _db = FirebaseFirestore.instance;
  static final CollectionReference<Map<String, dynamic>> _col =
      _db.collection('bookings');

  // Generate BK-xxxxxx (for UI)
  static String _newBookingId() {
    final rand = Random().nextInt(900000) + 100000;
    return "BK-$rand";
  }

  // Unique document id per seat+schedule (prevents double booking)
  static String _seatDocId({
    required String from,
    required String to,
    required String date,
    required String time,
    required String seatNo,
  }) {
    String safe(String s) =>
        s.trim().toLowerCase().replaceAll(RegExp(r'[^a-z0-9]+'), '_');

    return "${safe(from)}_${safe(to)}_${safe(date)}_${safe(time)}_${safe(seatNo)}";
  }

  /// Create booking (transaction-safe, no double booking)
  /// Returns bookingId (BK-xxxxxx)
  static Future<String> createBooking({
    required String from,
    required String to,
    required String date,
    required String time,
    required String seatNo,
    required String name,
    required String phone,
  }) async {
    final bookingId = _newBookingId();
    final docId = _seatDocId(
      from: from,
      to: to,
      date: date,
      time: time,
      seatNo: seatNo,
    );

    final docRef = _col.doc(docId);

    await _db.runTransaction((tx) async {
      final snap = await tx.get(docRef);

      // If already active booking exists -> block
      if (snap.exists) {
        final data = snap.data() as Map<String, dynamic>;
        final status = (data['status'] ?? '').toString();
        if (status == 'active') {
          throw StateError('Seat already booked');
        }
      }

      // Create / overwrite booking doc (if previously cancelled, allow rebook)
      tx.set(docRef, {
        'bookingId': bookingId,
        'from': from,
        'to': to,
        'date': date,
        'time': time,
        'seatNo': seatNo,
        'name': name,
        'phone': phone,
        'status': 'active',
        'createdAt': FieldValue.serverTimestamp(),
        'cancelledAt': null,
      });
    });

    return bookingId;
  }

  /// Stream booked seats for seat layout (active only)
  static Stream<Set<String>> bookedSeats({
    required String from,
    required String to,
    required String date,
    required String time,
  }) {
    return _col
        .where('from', isEqualTo: from)
        .where('to', isEqualTo: to)
        .where('date', isEqualTo: date)
        .where('time', isEqualTo: time)
        .where('status', isEqualTo: 'active')
        .snapshots()
        .map((snap) {
      final seats = <String>{};
      for (final d in snap.docs) {
        final seat = (d.data()['seatNo'] ?? '').toString();
        if (seat.isNotEmpty) seats.add(seat);
      }
      return seats;
    });
  }

  /// Admin streams
  static Stream<QuerySnapshot<Map<String, dynamic>>> streamAllBookings() {
    return _col.orderBy('createdAt', descending: true).snapshots();
  }

  static Stream<QuerySnapshot<Map<String, dynamic>>> streamBookingsByStatus(
      String status) {
    return _col
        .where('status', isEqualTo: status)
        .orderBy('createdAt', descending: true)
        .snapshots();
  }

  static Stream<QuerySnapshot<Map<String, dynamic>>> streamActiveBookings() =>
      streamBookingsByStatus('active');

  static Stream<QuerySnapshot<Map<String, dynamic>>> streamCancelledBookings() =>
      streamBookingsByStatus('cancelled');

  /// Cancel booking by document id
  static Future<void> cancelBookingDoc(String docId) async {
    await _col.doc(docId).update({
      'status': 'cancelled',
      'cancelledAt': FieldValue.serverTimestamp(),
    });
  }
}
