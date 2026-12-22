import 'package:flutter/material.dart';

import '../api_client.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key, required this.api});

  final ApiClient api;

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _form = GlobalKey<FormState>();
  final _email = TextEditingController();
  final _name = TextEditingController();
  final _password = TextEditingController();
  bool _registering = false;
  bool _busy = false;
  String? _error;

  @override
  void dispose() {
    _email.dispose();
    _name.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_form.currentState!.validate()) return;
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      final email = _email.text.trim();
      if (_registering) {
        await widget.api.register(email, _name.text.trim(), _password.text);
      } else {
        await widget.api.login(email, _password.text);
      }
    } on ApiException catch (e) {
      if (mounted) setState(() => _error = e.message);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(_registering ? 'Kayıt ol' : 'Giriş yap')),
      body: Form(
        key: _form,
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            TextFormField(
              controller: _email,
              keyboardType: TextInputType.emailAddress,
              autofillHints: const [AutofillHints.email],
              decoration: const InputDecoration(labelText: 'E-posta'),
              validator: (v) => v!.contains('@') ? null : 'Geçerli bir e-posta yaz',
            ),
            if (_registering)
              TextFormField(
                controller: _name,
                decoration: const InputDecoration(labelText: 'Ad soyad'),
                validator: (v) => v!.trim().length >= 2 ? null : 'Adını yaz',
              ),
            TextFormField(
              controller: _password,
              obscureText: true,
              decoration: const InputDecoration(labelText: 'Şifre'),
              validator: (v) => !_registering || v!.length >= 8 ? null : 'En az 8 karakter olmalı',
            ),
            if (_error != null)
              Padding(
                padding: const EdgeInsets.only(top: 16),
                child: Text(_error!, style: TextStyle(color: Theme.of(context).colorScheme.error)),
              ),
            const SizedBox(height: 24),
            FilledButton(onPressed: _busy ? null : _submit, child: Text(_registering ? 'Hesap oluştur' : 'Devam et')),
            TextButton(
              onPressed: _busy ? null : () => setState(() => _registering = !_registering),
              child: Text(_registering ? 'Hesabım var' : 'Yeni hesap oluştur'),
            ),
          ],
        ),
      ),
    );
  }
}
