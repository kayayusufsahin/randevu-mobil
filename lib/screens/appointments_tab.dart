import 'package:flutter/material.dart';

import '../api_client.dart';
import '../format.dart';
import '../models.dart';
import '../widgets/async_view.dart';

class AppointmentsTab extends StatefulWidget {
  const AppointmentsTab({super.key, required this.api});

  final ApiClient api;

  @override
  State<AppointmentsTab> createState() => _AppointmentsTabState();
}

class _AppointmentsTabState extends State<AppointmentsTab> {
  late Future<List<Appointment>> _appointments = widget.api.appointments();

  void _reload() => setState(() {
    _appointments = widget.api.appointments();
  });

  Future<void> _cancel(Appointment appointment) async {
    final messenger = ScaffoldMessenger.of(context);
    try {
      await widget.api.cancel(appointment.id);
      if (mounted) _reload();
    } on ApiException catch (e) {
      messenger.showSnackBar(SnackBar(content: Text(e.message)));
    }
  }

  @override
  Widget build(BuildContext context) {
    return AsyncList<Appointment>(
      future: _appointments,
      emptyText: 'Henüz randevun yok.',
      onRetry: _reload,
      builder: (items) => ListView(
        children: [
          for (final a in items)
            ListTile(
              title: Text(a.service),
              subtitle: Text('${formatDay(a.start)}, ${formatTime(a.start)}\n${a.staff}'),
              isThreeLine: true,
              trailing: a.isCancelled
                  ? const Text('İptal edildi')
                  : a.start.isAfter(DateTime.now())
                  ? TextButton(onPressed: () => _cancel(a), child: const Text('İptal et'))
                  : null,
            ),
        ],
      ),
    );
  }
}
