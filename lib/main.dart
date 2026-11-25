import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'core/design_system/design_system.dart';

void main() {
  runApp(
    const ProviderScope(
      child: SakuSeruApp(),
    ),
  );
}

class SakuSeruApp extends StatelessWidget {
  const SakuSeruApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'SakuSeru',
      theme: NeoTheme.lightThemeData(),
      home: const NeoCatalogScreen(),
    );
  }
}
