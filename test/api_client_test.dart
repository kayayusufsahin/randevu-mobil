import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:randevu_mobil/api_client.dart';

ApiClient clientWith(Future<http.Response> Function(http.Request) handler) =>
    ApiClient(Uri.parse('http://api.test'), MockClient(handler));

http.Response json(Object body, [int status = 200]) => http.Response.bytes(utf8.encode(jsonEncode(body)), status);

void main() {
  test('token is sent after login', () async {
    final headers = <String?>[];
    final api = clientWith((request) async {
      headers.add(request.headers['Authorization']);
      return request.url.path.endsWith('login') ? json({'token': 'abc'}) : json([]);
    });

    await api.login('a@b.c', 'sifre');
    await api.appointments();

    expect(headers, [null, 'Bearer abc']);
  });

  test('slot request uses the date format the API expects', () async {
    late Uri url;
    final api = clientWith((request) async {
      url = request.url;
      return json([
        {'start': '2030-01-07T09:15:00', 'end': '2030-01-07T09:45:00'},
      ]);
    });

    final slots = await api.freeSlots(3, 2, DateTime(2030, 1, 7));

    expect(url.toString(), 'http://api.test/api/staff/3/slots?serviceId=2&date=2030-01-07');
    expect(slots, [DateTime(2030, 1, 7, 9, 15)]);
  });

  test('server message is shown to the user', () {
    final api = clientWith((_) async => json({'detail': 'Seçilen saat uygun değil.'}, 409));

    expect(
      api.book(1, 1, DateTime(2030)),
      throwsA(isA<ApiException>().having((e) => e.message, 'message', 'Seçilen saat uygun değil.')),
    );
  });

  test('connection errors become a readable message', () {
    final api = clientWith((_) async => throw http.ClientException('refused'));

    expect(api.services(), throwsA(isA<ApiException>()));
  });

  test('an expired session logs the user out', () async {
    final api = clientWith(
      (request) async => request.url.path.endsWith('login') ? json({'token': 'abc'}) : http.Response('', 401),
    );
    await api.login('a@b.c', 'sifre');

    await expectLater(api.appointments(), throwsA(isA<ApiException>()));

    expect(api.isLoggedIn, isFalse);
  });
}
