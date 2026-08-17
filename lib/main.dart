import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'services/data_store.dart';
import 'screens/login_screen.dart';

void main() {
  runApp(const OutpassApp());
}

class OutpassApp extends StatelessWidget {
  const OutpassApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider.value(
      value: DataStore.instance,
      child: MaterialApp(
        title: 'Outpass Signing',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          useMaterial3: true,
          colorSchemeSeed: const Color(0xFF2E5AAC),
        ),
        home: const LoginScreen(),
      ),
    );
  }
}
