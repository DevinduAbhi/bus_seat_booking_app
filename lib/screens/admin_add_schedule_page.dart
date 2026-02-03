import 'package:flutter/material.dart';
import '../data/schedule_store.dart';

class AdminAddSchedulePage extends StatefulWidget {
  const AdminAddSchedulePage({super.key});

  @override
  State<AdminAddSchedulePage> createState() => _AdminAddSchedulePageState();
}

class _AdminAddSchedulePageState extends State<AdminAddSchedulePage> {
  final _formKey = GlobalKey<FormState>();
  final _fromCtrl = TextEditingController();
  final _toCtrl = TextEditingController();
  final _dateCtrl = TextEditingController();
  final _timeCtrl = TextEditingController();

  bool _saving = false;

  @override
  void dispose() {
    _fromCtrl.dispose();
    _toCtrl.dispose();
    _dateCtrl.dispose();
    _timeCtrl.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (_saving) return;
    if (!_formKey.currentState!.validate()) return;

    setState(() => _saving = true);

    try {
      await ScheduleStore.addSchedule(
        from: _fromCtrl.text.trim(),
        to: _toCtrl.text.trim(),
        date: _dateCtrl.text.trim(),
        time: _timeCtrl.text.trim(),
      );

      if (!mounted) return;
      Navigator.pop(context);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Failed to save schedule")),
      );
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Add Schedule")),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              TextFormField(
                controller: _fromCtrl,
                decoration: const InputDecoration(
                  labelText: "From",
                  prefixIcon: Icon(Icons.location_on_outlined),
                ),
                validator: (v) => (v ?? '').trim().isEmpty ? "Required" : null,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _toCtrl,
                decoration: const InputDecoration(
                  labelText: "To",
                  prefixIcon: Icon(Icons.flag_outlined),
                ),
                validator: (v) => (v ?? '').trim().isEmpty ? "Required" : null,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _dateCtrl,
                decoration: const InputDecoration(
                  labelText: "Date (YYYY-MM-DD)",
                  prefixIcon: Icon(Icons.date_range),
                ),
                validator: (v) => (v ?? '').trim().isEmpty ? "Required" : null,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _timeCtrl,
                decoration: const InputDecoration(
                  labelText: "Time (ex: 08:00 AM)",
                  prefixIcon: Icon(Icons.schedule),
                ),
                validator: (v) => (v ?? '').trim().isEmpty ? "Required" : null,
              ),
              const SizedBox(height: 20),
              ElevatedButton(
                onPressed: _saving ? null : _save,
                child: _saving
                    ? const SizedBox(
                        width: 22,
                        height: 22,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Text("Save"),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
