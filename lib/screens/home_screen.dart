import 'package:flutter/material.dart';

import '../api_client.dart';
import 'appointments_tab.dart';
import 'services_tab.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key, required this.api});

  final ApiClient api;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _tab = 0;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_tab == 0 ? 'Hizmetler' : 'Randevularım'),
        actions: [IconButton(onPressed: widget.api.logout, tooltip: 'Çıkış yap', icon: const Icon(Icons.logout))],
      ),
      body: _tab == 0
          ? ServicesTab(api: widget.api, onBooked: () => setState(() => _tab = 1))
          : AppointmentsTab(api: widget.api),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _tab,
        onDestinationSelected: (i) => setState(() => _tab = i),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.content_cut), label: 'Hizmetler'),
          NavigationDestination(icon: Icon(Icons.event), label: 'Randevularım'),
        ],
      ),
    );
  }
}
