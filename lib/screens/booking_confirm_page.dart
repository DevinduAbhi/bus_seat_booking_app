import 'package:flutter/material.dart';

class BookingConfirmPage extends StatelessWidget {
  final String bookingId;
  final String from;
  final String to;
  final String date;
  final String time;
  final String seatNo;
  final String name;
  final String phone;

  const BookingConfirmPage({
    super.key,
    required this.bookingId,
    required this.from,
    required this.to,
    required this.date,
    required this.time,
    required this.seatNo,
    required this.name,
    required this.phone,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Booking Confirmed")),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            const Icon(Icons.check_circle, size: 80, color: Colors.green),
            const SizedBox(height: 12),
            const Text(
              "Booking Successful",
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const Divider(),

            _row("Booking ID", bookingId),
            _row("Route", "$from → $to"),
            _row("Date", date),
            _row("Time", time),
            _row("Seat", seatNo),
            _row("Name", name),
            _row("Phone", phone),

            const Spacer(),

            ElevatedButton(
              onPressed: () =>
                  Navigator.popUntil(context, (route) => route.isFirst),
              child: const Text("Back to Home"),
            ),
          ],
        ),
      ),
    );
  }

  Widget _row(String k, String v) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          Expanded(child: Text(k)),
          Expanded(
            child: Text(
              v,
              textAlign: TextAlign.right,
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
          ),
        ],
      ),
    );
  }
}
