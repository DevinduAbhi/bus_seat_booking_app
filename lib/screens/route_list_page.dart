import 'package:flutter/material.dart';
import '../data/schedule_store.dart';
import 'date_time_page.dart';
import 'admin_login_page.dart';

class RouteListPage extends StatelessWidget {
  const RouteListPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Select Route"),
        backgroundColor: Theme.of(context).colorScheme.primaryContainer,
        foregroundColor: Theme.of(context).colorScheme.onPrimaryContainer,
        elevation: 2,
        actions: [
          IconButton(
            tooltip: "Admin Login",
            icon: const Icon(Icons.admin_panel_settings),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const AdminLoginPage()),
              );
            },
          ),
        ],
      ),
      body: StreamBuilder<List<Map<String, String>>>(
        stream: ScheduleStore.streamRoutesFromSchedules(),
        builder: (context, snap) {
          if (!snap.hasData) {
            return const Center(child: CircularProgressIndicator());
          }

          final routes = snap.data!;
          if (routes.isEmpty) {
            return const Center(
              child: Text(
                "No routes available.\nAdmin must add schedules first.",
                textAlign: TextAlign.center,
                style: TextStyle(fontWeight: FontWeight.w700),
              ),
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: routes.length,
            itemBuilder: (context, index) {
              final route = routes[index];

              return Card(
                margin: const EdgeInsets.only(bottom: 12),
                child: ListTile(
                  leading: const Icon(Icons.directions_bus),
                  title: Text(
                    "${route['from']} → ${route['to']}",
                    style: const TextStyle(fontWeight: FontWeight.w700),
                  ),
                  subtitle: const Text("Tap to select date & time"),
                  trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => DateTimePage(
                          from: route['from']!,
                          to: route['to']!,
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
    );
  }
}
