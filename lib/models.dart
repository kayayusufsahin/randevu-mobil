class ServiceItem {
  const ServiceItem({required this.id, required this.name, required this.durationMinutes, required this.price});

  factory ServiceItem.fromJson(Map<String, dynamic> json) => ServiceItem(
    id: json['id'] as int,
    name: json['name'] as String,
    durationMinutes: json['durationMinutes'] as int,
    price: json['price'] as num,
  );

  final int id;
  final String name;
  final int durationMinutes;
  final num price;
}

class Staff {
  const Staff({required this.id, required this.fullName});

  factory Staff.fromJson(Map<String, dynamic> json) =>
      Staff(id: json['id'] as int, fullName: json['fullName'] as String);

  final int id;
  final String fullName;
}

class Appointment {
  const Appointment({
    required this.id,
    required this.service,
    required this.staff,
    required this.start,
    required this.isCancelled,
  });

  factory Appointment.fromJson(Map<String, dynamic> json) => Appointment(
    id: json['id'] as int,
    service: json['service'] as String,
    staff: json['staff'] as String,
    start: DateTime.parse(json['start'] as String),
    isCancelled: json['status'] == 'Cancelled',
  );

  final int id;
  final String service;
  final String staff;
  final DateTime start;
  final bool isCancelled;
}
