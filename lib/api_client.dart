import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

import 'format.dart';
import 'models.dart';

class ApiException implements Exception {
  const ApiException(this.message);

  final String message;

  @override
  String toString() => message;
}

/// API çağrıları ve oturum. Oturum açılıp kapandığında dinleyenlere haber verir.
class ApiClient extends ChangeNotifier {
  ApiClient(this._base, this._http);

  final Uri _base;
  final http.Client _http;
  String? _token;

  bool get isLoggedIn => _token != null;

  Future<void> login(String email, String password) =>
      _authenticate('api/auth/login', {'email': email, 'password': password});

  Future<void> register(String email, String fullName, String password) =>
      _authenticate('api/auth/register', {'email': email, 'fullName': fullName, 'password': password});

  void logout() {
    _token = null;
    notifyListeners();
  }

  Future<List<ServiceItem>> services() async => _list(await _send('GET', 'api/services'), ServiceItem.fromJson);

  Future<List<Staff>> staff() async => _list(await _send('GET', 'api/staff'), Staff.fromJson);

  Future<List<DateTime>> freeSlots(int staffId, int serviceId, DateTime day) async {
    final data = await _send(
      'GET',
      'api/staff/$staffId/slots',
      query: {'serviceId': '$serviceId', 'date': isoDate(day)},
    );
    return _list(data, (json) => DateTime.parse(json['start'] as String));
  }

  Future<void> book(int staffId, int serviceId, DateTime start) => _send(
    'POST',
    'api/appointments',
    body: {'staffId': staffId, 'serviceId': serviceId, 'start': start.toIso8601String()},
  );

  Future<List<Appointment>> appointments() async => _list(await _send('GET', 'api/appointments'), Appointment.fromJson);

  Future<void> cancel(int appointmentId) => _send('DELETE', 'api/appointments/$appointmentId');

  Future<void> _authenticate(String path, Map<String, String> body) async {
    final data = await _send('POST', path, body: body) as Map<String, dynamic>;
    _token = data['token'] as String;
    notifyListeners();
  }

  Future<Object?> _send(String method, String path, {Object? body, Map<String, String>? query}) async {
    final request = http.Request(method, _base.resolve(path).replace(queryParameters: query));
    if (_token != null) request.headers['Authorization'] = 'Bearer $_token';
    if (body != null) {
      request.headers['Content-Type'] = 'application/json';
      request.body = jsonEncode(body);
    }

    final http.Response response;
    try {
      response = await http.Response.fromStream(await _http.send(request).timeout(const Duration(seconds: 15)));
    } on Exception {
      throw const ApiException('Sunucuya ulaşılamadı. Bağlantını kontrol et.');
    }

    final text = utf8.decode(response.bodyBytes);
    if (response.statusCode < 300) return text.isEmpty ? null : jsonDecode(text);

    if (response.statusCode == 401 && isLoggedIn) {
      logout();
      throw const ApiException('Oturumun süresi doldu, tekrar giriş yap.');
    }
    throw ApiException(_problemMessage(text) ?? 'Beklenmeyen bir hata oluştu (${response.statusCode}).');
  }

  static String? _problemMessage(String text) {
    try {
      final problem = jsonDecode(text) as Map<String, dynamic>;
      return problem['detail'] as String?;
    } on Object {
      return null;
    }
  }

  static List<T> _list<T>(Object? data, T Function(Map<String, dynamic>) convert) =>
      (data! as List).cast<Map<String, dynamic>>().map(convert).toList();
}
