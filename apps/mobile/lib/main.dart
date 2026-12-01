import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'core/theme/app_theme.dart';
import 'core/router/app_router.dart';

void main() {
  runApp(const ProviderScope(child: SportHubApp()));
}

// ConsumerWidget car on a besoin de lire routerProvider
class SportHubApp extends ConsumerWidget {
  const SportHubApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // On lit le router depuis Riverpod
    final router = ref.watch(routerProvider);

    return MaterialApp.router(
      title: 'SportHub',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.darkTheme,
      routerConfig: router,
    );
  }
}
