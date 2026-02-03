import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../data/schedule_store.dart';
import 'seat_layout_page.dart';

class DateTimePage extends StatelessWidget {
  final String from;
  final String to;

  const DateTimePage({
    super.key,
    required this.from,
    required this.to,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Select Date & Time")),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              "$from → $to",
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 14),
            Expanded(
              child: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
                stream: ScheduleStore.streamRouteSchedules(from: from, to: to),
                builder: (context, snap) {
                  if (!snap.hasData) {
                    return const Center(child: CircularProgressIndicator());
                  }

                  final docs = snap.data!.docs;

                  if (docs.isEmpty) {
                    return const Center(
                      child: Text(
                        "No schedules available for this route",
                        style: TextStyle(fontWeight: FontWeight.w700),
                      ),
                    );
                  }

                  // sort by date then time (basic string sort works for YYYY-MM-DD)
                  docs.sort((a, b) {
                    final ad = (a.data()['date'] ?? '').toString();
                    final bd = (b.data()['date'] ?? '').toString();
                    final cmp = ad.compareTo(bd);
                    if (cmp != 0) return cmp;
                    final at = (a.data()['time'] ?? '').toString();
                    final bt = (b.data()['time'] ?? '').toString();
                    return at.compareTo(bt);
                  });

                  return ListView.builder(
                    itemCount: docs.length,
                    itemBuilder: (context, index) {
                      final data = docs[index].data();
                      final date = (data['date'] ?? '').toString();
                      final time = (data['time'] ?? '').toString();

                      return Card(
                        margin: const EdgeInsets.only(bottom: 12),
                        child: ListTile(
                          leading: const Icon(Icons.schedule),
                          title: Text(
                            time,
                            style: const TextStyle(fontWeight: FontWeight.w700),
                          ),
                          subtitle: Text("Date: $date"),
                          trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => SeatLayoutPage(
                                  from: from,
                                  to: to,
                                  date: date,
                                  time: time,
                                ),
                              ),
                            );
                          },
                        ),
                      );
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
