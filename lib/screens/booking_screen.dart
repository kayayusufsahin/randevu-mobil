import 'package:flutter/material.dart';

import '../api_client.dart';
import '../format.dart';
import '../models.dart';
import '../widgets/async_view.dart';

class BookingScreen extends StatefulWidget {
  const BookingScreen({super.key, required this.api, required this.service});

  final ApiClient api;
  final ServiceItem service;

  @override
  State<BookingScreen> createState() => _BookingScreenState();
}

class _BookingScreenState extends State<BookingScreen> {
  late Future<List<Staff>> _staff = widget.api.staff();
  Future<List<DateTime>>? _slots;
  Staff? _selectedStaff;
  DateTime _day = DateUtils.dateOnly(DateTime.now());
  bool _busy = false;

  void _loadSlots() {
    final staff = _selectedStaff;
    if (staff == null) return;
    setState(() {
      _slots = widget.api.freeSlots(staff.id, widget.service.id, _day);
    });
  }

  Future<void> _pickDay() async {
    final today = DateUtils.dateOnly(DateTime.now());
    final picked = await showDatePicker(
      context: context,
      initialDate: _day,
      firstDate: today,
      lastDate: today.add(const Duration(days: 60)),
    );
    if (picked == null || !mounted) return;
    setState(() => _day = picked);
    _loadSlots();
  }

  Future<void> _book(DateTime start) async {
    final messenger = ScaffoldMessenger.of(context);
    setState(() => _busy = true);
    try {
      await widget.api.book(_selectedStaff!.id, widget.service.id, start);
      if (mounted) Navigator.of(context).pop(true);
    } on ApiException catch (e) {
      messenger.showSnackBar(SnackBar(content: Text(e.message)));
      // Saat bu arada dolmuş olabilir, liste yenilensin.
      if (mounted) _loadSlots();
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(widget.service.name)),
      body: AsyncList<Staff>(
        future: _staff,
        emptyText: 'Randevu alınabilecek personel yok.',
        onRetry: () => setState(() {
          _staff = widget.api.staff();
        }),
        builder: (staff) => ListView(
          padding: const EdgeInsets.all(20),
          children: [
            Text('Personel', style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              children: [
                for (final person in staff)
                  ChoiceChip(
                    label: Text(person.fullName),
                    selected: person.id == _selectedStaff?.id,
                    onSelected: (_) {
                      _selectedStaff = person;
                      _loadSlots();
                    },
                  ),
              ],
            ),
            const SizedBox(height: 20),
            OutlinedButton.icon(
              onPressed: _pickDay,
              icon: const Icon(Icons.calendar_today),
              label: Text(formatDay(_day)),
            ),
            const SizedBox(height: 20),
            if (_slots case final slots?)
              SizedBox(
                height: 320,
                child: AsyncList<DateTime>(
                  future: slots,
                  emptyText: 'Bu gün boş saat yok.',
                  onRetry: _loadSlots,
                  builder: (times) => SingleChildScrollView(
                    child: Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        for (final time in times)
                          FilledButton.tonal(
                            onPressed: _busy ? null : () => _book(time),
                            child: Text(formatTime(time)),
                          ),
                      ],
                    ),
                  ),
                ),
              )
            else
              const Text('Boş saatleri görmek için personel seç.'),
          ],
        ),
      ),
    );
  }
}
