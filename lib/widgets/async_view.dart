import 'package:flutter/material.dart';

/// Yükleniyor, hata ve boş liste durumlarını tek yerde gösterir.
class AsyncList<T> extends StatelessWidget {
  const AsyncList({
    super.key,
    required this.future,
    required this.emptyText,
    required this.onRetry,
    required this.builder,
  });

  final Future<List<T>> future;
  final String emptyText;
  final VoidCallback onRetry;
  final Widget Function(List<T> items) builder;

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<List<T>>(
      future: future,
      builder: (context, snapshot) {
        if (snapshot.connectionState != ConnectionState.done) {
          return const Center(child: CircularProgressIndicator());
        }
        if (snapshot.hasError) {
          return Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text('${snapshot.error}', textAlign: TextAlign.center),
                const SizedBox(height: 12),
                FilledButton.tonal(onPressed: onRetry, child: const Text('Tekrar dene')),
              ],
            ),
          );
        }
        final items = snapshot.data!;
        return items.isEmpty ? Center(child: Text(emptyText)) : builder(items);
      },
    );
  }
}
