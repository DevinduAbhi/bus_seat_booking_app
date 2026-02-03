import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../data/booking_store.dart';

class AdminBookingsPage extends StatelessWidget {
  const AdminBookingsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 3,
      child: Scaffold(
        appBar: AppBar(
          title: const Text("Passenger Bookings"),
          bottom: const TabBar(
            tabs: [
              Tab(text: "Active"),
              Tab(text: "Cancelled"),
              Tab(text: "All"),
            ],
          ),
        ),
        body: const TabBarView(
          children: [
            _BookingsTab(streamType: _StreamType.active),
            _BookingsTab(streamType: _StreamType.cancelled),
            _BookingsTab(streamType: _StreamType.all),
          ],
        ),
      ),
    );
  }
}

enum _StreamType { active, cancelled, all }

class _BookingsTab extends StatelessWidget {
  final _StreamType streamType;
  const _BookingsTab({required this.streamType});

  Stream<QuerySnapshot<Map<String, dynamic>>> _stream() {
    switch (streamType) {
      case _StreamType.active:
        return BookingStore.streamActiveBookings();
      case _StreamType.cancelled:
        return BookingStore.streamCancelledBookings();
      case _StreamType.all:
        return BookingStore.streamAllBookings();
    }
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
      stream: _stream(),
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return Center(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Text(
                "Error: ${snapshot.error}\n\nIf it mentions an index, open the link provided and create the index once.",
                textAlign: TextAlign.center,
                style: const TextStyle(fontWeight: FontWeight.w600),
              ),
            ),
          );
        }

        if (!snapshot.hasData) {
          return const Center(child: CircularProgressIndicator());
        }

        final docs = snapshot.data!.docs;

        if (docs.isEmpty) {
          final label = switch (streamType) {
            _StreamType.active => "No active bookings",
            _StreamType.cancelled => "No cancelled bookings",
            _StreamType.all => "No bookings",
          };
          return Center(
            child: Text(
              label,
              style: const TextStyle(fontWeight: FontWeight.w700),
            ),
          );
        }

        return ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: docs.length,
          itemBuilder: (context, index) {
            final d = docs[index];
            final data = d.data();

            final from = (data['from'] ?? '').toString();
            final to = (data['to'] ?? '').toString();
            final date = (data['date'] ?? '').toString();
            final time = (data['time'] ?? '').toString();
            final seat = (data['seatNo'] ?? '').toString();
            final name = (data['name'] ?? '').toString();
            final phone = (data['phone'] ?? '').toString();
            final bookingId = (data['bookingId'] ?? '').toString();
            final status = (data['status'] ?? '').toString();

            final isActive = status == 'active';

            return Card(
              margin: const EdgeInsets.only(bottom: 12),
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Top row: Route + Seat chip
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            "$from → $to",
                            style: const TextStyle(
                              fontWeight: FontWeight.w900,
                              fontSize: 15,
                            ),
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 5,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.blue.shade50,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Text(
                            "Seat $seat",
                            style: const TextStyle(fontWeight: FontWeight.w800),
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 8),
                    Text(
                      "Date: $date   Time: $time",
                      style: const TextStyle(fontWeight: FontWeight.w600),
                    ),

                    const SizedBox(height: 6),
                    Text(
                      "Passenger: $name",
                      style: const TextStyle(fontWeight: FontWeight.w800),
                    ),
                    Text("Phone: $phone"),

                    const Divider(height: 18),

                    // Bottom row: Booking ID + Status + Cancel button (only active)
                    Row(
                      children: [
                        const Text(
                          "ID:",
                          style: TextStyle(
                            color: Color(0xFF64748B),
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: SelectableText(
                            bookingId.isEmpty ? "(no id)" : bookingId,
                            style: const TextStyle(fontWeight: FontWeight.w900),
                          ),
                        ),
                        _StatusChip(status: status),
                        const SizedBox(width: 8),
                        if (isActive && streamType != _StreamType.cancelled)
                          IconButton(
                            tooltip: "Cancel Booking",
                            icon: const Icon(Icons.cancel, color: Colors.red),
                            onPressed: () => _confirmCancel(context, d.id),
                          ),
                      ],
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  Future<void> _confirmCancel(BuildContext context, String docId) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text("Cancel Booking"),
        content: const Text(
          "Are you sure you want to cancel this booking?\nThis will free the seat again.",
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text("No"),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text("Yes, Cancel"),
          ),
        ],
      ),
    );

    if (ok != true) return;

    await BookingStore.cancelBookingDoc(docId);

    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text("Booking cancelled")),
    );
  }
}

class _StatusChip extends StatelessWidget {
  final String status;
  const _StatusChip({required this.status});

  @override
  Widget build(BuildContext context) {
    final isActive = status == 'active';

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: isActive ? Colors.green.shade50 : Colors.grey.shade200,
        borderRadius: BorderRadius.circular(999),
        border: Border.all(
          color: isActive ? Colors.green.shade200 : Colors.grey.shade400,
        ),
      ),
      child: Text(
        isActive ? "Active" : "Cancelled",
        style: TextStyle(
          fontWeight: FontWeight.w900,
          fontSize: 12,
          color: isActive ? Colors.green.shade800 : Colors.grey.shade800,
        ),
      ),
    );
  }
}
