import 'package:flutter/material.dart';
import '../../models/models.dart';
import '../../services/data_store.dart';
import '../login_screen.dart';
import 'child_detail_screen.dart';

class ParentHomeScreen extends StatefulWidget {
  const ParentHomeScreen({super.key});

  @override
  State<ParentHomeScreen> createState() => _ParentHomeScreenState();
}

class _ParentHomeScreenState extends State<ParentHomeScreen> {
  void _logout() {
    DataStore.instance.logout();
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(builder: (_) => const LoginScreen()),
      (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    final store = DataStore.instance;
    final phone = store.currentUser!.phone ?? '';
    final children = store.childrenForParentPhone(phone);

    return Scaffold(
      appBar: AppBar(
        title: const Text('My Children'),
        actions: [IconButton(icon: const Icon(Icons.logout), onPressed: _logout)],
      ),
      body: children.isEmpty
          ? const Center(
              child: Padding(
                padding: EdgeInsets.all(24),
                child: Text(
                  'No child found for this phone number yet.\n'
                  'Ask your child to add your phone number in their profile.',
                  textAlign: TextAlign.center,
                ),
              ),
            )
          : ListView.builder(
              padding: const EdgeInsets.all(12),
              itemCount: children.length,
              itemBuilder: (ctx, i) {
                final child = children[i];
                final pendingCount = store
                    .outpassesForStudent(child.id)
                    .where((o) => o.stage == OutpassStage.pendingParent)
                    .length;
                return Card(
                  margin: const EdgeInsets.only(bottom: 10),
                  child: ListTile(
                    leading: const CircleAvatar(child: Icon(Icons.person_outline)),
                    title: Text(child.name.isEmpty ? '(Profile incomplete)' : child.name),
                    subtitle:
                        Text('${child.hostelName} • Block ${child.block} • Room ${child.roomNumber}'),
                    trailing: pendingCount > 0
                        ? Badge(label: Text('$pendingCount'), child: const Icon(Icons.chevron_right))
                        : const Icon(Icons.chevron_right),
                    onTap: () => Navigator.of(context).push(
                        MaterialPageRoute(builder: (_) => ChildDetailScreen(studentId: child.id))),
                  ),
                );
              },
            ),
    );
  }
}
