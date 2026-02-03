import 'package:flutter/material.dart';
import '../data/booking_store.dart';
import 'passenger_details_page.dart';

class SeatLayoutPage extends StatefulWidget {
  final String from;
  final String to;
  final String date;
  final String time;

  const SeatLayoutPage({
    super.key,
    required this.from,
    required this.to,
    required this.date,
    required this.time,
  });

  @override
  State<SeatLayoutPage> createState() => _SeatLayoutPageState();
}

class _SeatLayoutPageState extends State<SeatLayoutPage> {
  String? selectedSeat;

  final seatMap = const [
    ["A1", "A2", null, "A3", "A4"],
    ["B1", "B2", null, "B3", "B4"],
    ["C1", "C2", null, "C3", "C4"],
    ["D1", "D2", null, "D3", "D4"],
    ["E1", "E2", null, "E3", "E4"],
  ];

  @override
  Widget build(BuildContext context) {
    final routeText = "${widget.from} → ${widget.to}";

    return Scaffold(
      appBar: AppBar(title: const Text("Select Seat")),
      body: StreamBuilder<Set<String>>(
        stream: BookingStore.bookedSeats(
          from: widget.from,
          to: widget.to,
          date: widget.date,
          time: widget.time,
        ),
        builder: (context, snapshot) {
          // ✅ Loading
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          // ✅ Error
          if (snapshot.hasError) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Text(
                  "Failed to load seats.\n${snapshot.error}",
                  textAlign: TextAlign.center,
                ),
              ),
            );
          }

          final bookedSeats = snapshot.data ?? {};

          // ✅ If selected seat became booked (someone else booked), clear it
          if (selectedSeat != null && bookedSeats.contains(selectedSeat)) {
            WidgetsBinding.instance.addPostFrameCallback((_) {
              if (mounted) setState(() => selectedSeat = null);
            });
          }

          return Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  routeText,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                const SizedBox(height: 6),

                // ✅ SHOW SCHEDULE HERE (this is what was missing)
                Text(
                  "Date: ${widget.date}   Time: ${widget.time}",
                  style: const TextStyle(
                    color: Color(0xFF64748B),
                    fontWeight: FontWeight.w700,
                  ),
                ),

                const SizedBox(height: 14),

                // ✅ Legend
                Row(
                  children: [
                    _legendBox(Colors.green, "Available"),
                    const SizedBox(width: 12),
                    _legendBox(Colors.red, "Booked"),
                    const SizedBox(width: 12),
                    _legendBox(Colors.blue, "Selected"),
                  ],
                ),

                const SizedBox(height: 14),

                Expanded(
                  child: Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: seatMap.map((row) {
                        return Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: row.map((seat) {
                            if (seat == null) {
                              return const SizedBox(width: 28); // aisle gap
                            }

                            final isBooked = bookedSeats.contains(seat);
                            final isSelected = seat == selectedSeat;

                            Color color = Colors.green;
                            if (isBooked) color = Colors.red;
                            if (isSelected) color = Colors.blue;

                            return Padding(
                              padding: const EdgeInsets.all(6),
                              child: GestureDetector(
                                onTap: isBooked
                                    ? null
                                    : () => setState(() => selectedSeat = seat),
                                child: Container(
                                  width: 52,
                                  height: 52,
                                  alignment: Alignment.center,
                                  decoration: BoxDecoration(
                                    color: color,
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                  child: Text(
                                    seat,
                                    style: TextStyle(
                                      color: Colors.white,
                                      fontWeight: FontWeight.w900,
                                      decoration: isBooked
                                          ? TextDecoration.lineThrough
                                          : null,
                                    ),
                                  ),
                                ),
                              ),
                            );
                          }).toList(),
                        );
                      }).toList(),
                    ),
                  ),
                ),

                if (selectedSeat != null) ...[
                  const SizedBox(height: 8),
                  Text(
                    "Selected Seat: $selectedSeat",
                    style: const TextStyle(
                      fontWeight: FontWeight.w800,
                      color: Color(0xFF0F172A),
                    ),
                  ),
                ],

                const SizedBox(height: 10),

                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: selectedSeat == null
                        ? null
                        : () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => PassengerDetailsPage(
                                  from: widget.from,
                                  to: widget.to,
                                  date: widget.date,
                                  time: widget.time,
                                  seatNo: selectedSeat!,
                                ),
                              ),
                            );
                          },
                    child: Text(selectedSeat == null ? "Select a Seat" : "Continue"),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _legendBox(Color color, String label) {
    return Row(
      children: [
        Container(
          width: 14,
          height: 14,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(4),
          ),
        ),
        const SizedBox(width: 6),
        Text(
          label,
          style: const TextStyle(
            color: Color(0xFF475569),
            fontWeight: FontWeight.w700,
          ),
        ),
      ],
    );
  }
}
