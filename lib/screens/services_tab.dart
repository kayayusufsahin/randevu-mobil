import 'package:flutter/material.dart';

import '../api_client.dart';
import '../models.dart';
import '../widgets/async_view.dart';
import 'booking_screen.dart';

class ServicesTab extends StatefulWidget {
  const ServicesTab({super.key, required this.api, required this.onBooked});

  final ApiClient api;
  final VoidCallback onBooked;

  @override
  State<ServicesTab> createState() => _ServicesTabState();
}

class _ServicesTabState extends State<ServicesTab> {
  late Future<List<ServiceItem>> _services = widget.api.services();

  Future<void> _open(ServiceItem service) async {
    final booked = await Navigator.of(context).push<bool>(
      MaterialPageRoute(
        builder: (_) => BookingScreen(api: widget.api, service: service),
      ),
    );
    if (booked ?? false) widget.onBooked();
  }

  @override
  Widget build(BuildContext context) {
    return AsyncList<ServiceItem>(
      future: _services,
      emptyText: 'Henüz hizmet eklenmemiş.',
      onRetry: () => setState(() {
        _services = widget.api.services();
      }),
      builder: (services) => ListView(
        children: [
          for (final service in services)
            ListTile(
              title: Text(service.name),
              subtitle: Text('${service.durationMinutes} dakika'),
              trailing: Text('${service.price.toStringAsFixed(0)} ₺'),
              onTap: () => _open(service),
            ),
        ],
      ),
    );
  }
}
