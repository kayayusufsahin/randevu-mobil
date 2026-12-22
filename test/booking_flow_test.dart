import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:randevu_mobil/api_client.dart';
import 'package:randevu_mobil/main.dart';

void main() {
  testWidgets('user logs in, books a slot and sees it in the list', (tester) async {
    final booked = <Map<String, dynamic>>[];

    http.Response reply(Object body, [int status = 200]) => http.Response.bytes(utf8.encode(jsonEncode(body)), status);

    final server = MockClient((request) async {
      switch ('${request.method} ${request.url.path}') {
        case 'POST /api/auth/login':
          return reply({'token': 'abc'});
        case 'GET /api/services':
          return reply([
            {'id': 2, 'name': 'Saç kesimi', 'durationMinutes': 30, 'price': 400},
          ]);
        case 'GET /api/staff':
          return reply([
            {'id': 3, 'fullName': 'Deniz Aksoy'},
          ]);
        case 'GET /api/staff/3/slots':
          return reply([
            {'start': '2090-01-02T10:00:00', 'end': '2090-01-02T10:30:00'},
          ]);
        case 'POST /api/appointments':
          booked.add(jsonDecode(request.body) as Map<String, dynamic>);
          return reply({'id': 1}, 201);
        case 'GET /api/appointments':
          return reply([
            for (final b in booked)
              {'id': 1, 'service': 'Saç kesimi', 'staff': 'Deniz Aksoy', 'start': b['start'], 'status': 'Booked'},
          ]);
      }
      return http.Response('', 404);
    });

    await tester.pumpWidget(RandevuApp(api: ApiClient(Uri.parse('http://api.test'), server)));

    await tester.enterText(find.byType(TextFormField).first, 'ayse@test.local');
    await tester.enterText(find.byType(TextFormField).last, 'uzun-sifre-1');
    await tester.tap(find.text('Devam et'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Saç kesimi'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Deniz Aksoy'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('10:00'));
    await tester.pumpAndSettle();

    expect(booked.single, containsPair('staffId', 3));
    expect(find.textContaining('2 Ocak Pazartesi, 10:00'), findsOneWidget);
    expect(find.text('İptal et'), findsOneWidget);
  });

  testWidgets('invalid e-mail is caught before calling the server', (tester) async {
    final server = MockClient((_) async => fail('sunucuya istek gitmemeliydi'));
    await tester.pumpWidget(RandevuApp(api: ApiClient(Uri.parse('http://api.test'), server)));

    await tester.enterText(find.byType(TextFormField).first, 'eposta-degil');
    await tester.tap(find.text('Devam et'));
    await tester.pump();

    expect(find.text('Geçerli bir e-posta yaz'), findsOneWidget);
  });
}
