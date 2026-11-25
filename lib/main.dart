import 'package:material_ui/material_ui.dart';

void main() {
  runApp(const SakuSeruBootstrapApp());
}

class SakuSeruBootstrapApp extends StatelessWidget {
  const SakuSeruBootstrapApp({super.key});

  @override
  Widget build(BuildContext context) {
    return const MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'SakuSeru',
      home: Scaffold(
        body: Center(
          child: Text('SakuSeru Offline Foundation'),
        ),
      ),
    );
  }
}
