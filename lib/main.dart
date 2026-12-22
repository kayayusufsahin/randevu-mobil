import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

import 'api_client.dart';
import 'screens/home_screen.dart';
import 'screens/login_screen.dart';

// Android emülatöründe bilgisayarın localhost'u 10.0.2.2 adresindedir.
const apiUrl = String.fromEnvironment('API_URL', defaultValue: 'http://10.0.2.2:5080');

void main() => runApp(RandevuApp(api: ApiClient(Uri.parse(apiUrl), http.Client())));

class RandevuApp extends StatelessWidget {
  const RandevuApp({super.key, required this.api});

  final ApiClient api;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Randevu',
      theme: ThemeData(colorSchemeSeed: const Color(0xFF1F5D50)),
      home: ListenableBuilder(
        listenable: api,
        builder: (context, _) => api.isLoggedIn ? HomeScreen(api: api) : LoginScreen(api: api),
      ),
    );
  }
}
