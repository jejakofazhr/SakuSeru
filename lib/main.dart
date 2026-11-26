import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'core/bootstrap/app_bootstrap.dart';
import 'core/design_system/design_system.dart';
import 'core/providers/domain_providers.dart';
import 'core/router/app_router.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final bootstrap = await AppBootstrap.load();

  runApp(
    ProviderScope(
      overrides: [
        appDatabaseProvider.overrideWithValue(bootstrap.db),
        merchantDictionaryProvider.overrideWithValue(bootstrap.dictionary),
      ],
      child: const SakuSeruApp(),
    ),
  );
}

class SakuSeruApp extends ConsumerWidget {
  const SakuSeruApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final router = ref.watch(appRouterProvider);
    return MaterialApp.router(
      debugShowCheckedModeBanner: false,
      title: 'SakuSeru',
      theme: NeoTheme.lightThemeData(),
      routerConfig: router,
    );
  }
}
