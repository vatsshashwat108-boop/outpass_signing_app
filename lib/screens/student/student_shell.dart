import 'package:flutter/material.dart';
import '../../services/data_store.dart';
import '../login_screen.dart';
import 'student_profile_screen.dart';
import 'student_outpass_screen.dart';

class StudentShell extends StatefulWidget {
  const StudentShell({super.key});

  @override
  State<StudentShell> createState() => _StudentShellState();
}

class _StudentShellState extends State<StudentShell> {
  int _index = 0;

  void _logout() {
    DataStore.instance.logout();
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(builder: (_) => const LoginScreen()),
      (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    const pages = [StudentProfileScreen(), StudentOutpassScreen()];
    return Scaffold(
      appBar: AppBar(
        title: Text(_index == 0 ? 'My Profile' : 'My Outpasses'),
        actions: [IconButton(icon: const Icon(Icons.logout), onPressed: _logout)],
      ),
      body: pages[_index],
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: (i) => setState(() => _index = i),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.person_outline), label: 'Profile'),
          NavigationDestination(icon: Icon(Icons.assignment_outlined), label: 'Outpass'),
        ],
      ),
    );
  }
}
