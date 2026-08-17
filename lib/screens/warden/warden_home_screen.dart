import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../models/models.dart';
import '../../services/data_store.dart';
import '../../widgets/status_chip.dart';
import '../login_screen.dart';

class WardenHomeScreen extends StatefulWidget {
  const WardenHomeScreen({super.key});

  @override
  State<WardenHomeScreen> createState() => _WardenHomeScreenState();
}

class _WardenHomeScreenState extends State<WardenHomeScreen> {
  final _dateFmt = DateFormat('dd MMM yyyy, hh:mm a');

  void _logout() {
    DataStore.instance.logout();
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(builder: (_) => const LoginScreen()),
      (route) => false,
    );
  }

  Future<void> _sign(OutpassRequest o) async {
    if (o.parentApproved != true) {
      final proceed = await showDialog<bool>(
        context: context,
        builder: (ctx) => AlertDialog(
          title: const Text('Parent has not approved'),
          content:
              const Text("This student's parent has not given permission yet. Sign anyway?"),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
            FilledButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Sign Anyway')),
          ],
        ),
      );
      if (proceed != true) return;
    }
    DataStore.instance.signOutpass(o.id);
    setState(() {});
  }

  Widget _requestCard(OutpassRequest o) {
    final store = DataStore.instance;
    final profile = store.profileById(o.studentId);
    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                if (o.isEmergency)
                  const Padding(
                    padding: EdgeInsets.only(right: 6),
                    child: Icon(Icons.warning_amber_rounded, color: Colors.red, size: 18),
                  ),
                Expanded(
                  child: Text(
                    profile?.name.isNotEmpty == true ? profile!.name : 'Unknown Student',
                    style: const TextStyle(fontWeight: FontWeight.w600),
                  ),
                ),
                StatusChip(outpass: o),
              ],
            ),
            const SizedBox(height: 4),
            if (profile != null)
              Text('${profile.hostelName} • Block ${profile.block} • Room ${profile.roomNumber}',
                  style: Theme.of(context).textTheme.bodySmall),
            const SizedBox(height: 6),
            Text('Reason: ${o.reason}'),
            Text('Leaving: ${_dateFmt.format(o.leavingDate)}',
                style: Theme.of(context).textTheme.bodySmall),
            Text('Returning: ${_dateFmt.format(o.returningDate)}',
                style: Theme.of(context).textTheme.bodySmall),
            const SizedBox(height: 4),
            Row(
              children: [
                Icon(
                  o.parentApproved == true
                      ? Icons.check_circle
                      : (o.parentApproved == false ? Icons.cancel : Icons.hourglass_empty),
                  size: 16,
                  color: o.parentApproved == true
                      ? Colors.green
                      : (o.parentApproved == false ? Colors.red : Colors.orange),
                ),
                const SizedBox(width: 4),
                Text(
                  o.parentApproved == true
                      ? 'Parent approved'
                      : (o.parentApproved == false ? 'Parent denied' : 'Parent pending'),
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ],
            ),
            const SizedBox(height: 8),
            if (!o.wardenSigned)
              CheckboxListTile(
                contentPadding: EdgeInsets.zero,
                controlAffinity: ListTileControlAffinity.leading,
                value: false,
                onChanged: (_) => _sign(o),
                title: const Text('Sign Outpass'),
              )
            else
              const Row(
                children: [
                  Icon(Icons.verified, color: Colors.green, size: 18),
                  SizedBox(width: 6),
                  Text('Signed', style: TextStyle(color: Colors.green, fontWeight: FontWeight.w600)),
                ],
              ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final store = DataStore.instance;
    final emergency = store.emergencyOutpasses;
    final regular = store.nonEmergencyOutpasses;
    final signed = store.signedOutpasses;

    return DefaultTabController(
      length: 3,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Warden Dashboard'),
          actions: [IconButton(icon: const Icon(Icons.logout), onPressed: _logout)],
          bottom: TabBar(
            tabs: [
              Tab(text: 'Emergency (${emergency.length})'),
              Tab(text: 'Regular (${regular.length})'),
              Tab(text: 'Signed (${signed.length})'),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            emergency.isEmpty
                ? const Center(child: Text('No emergency requests'))
                : ListView(
                    padding: const EdgeInsets.all(12),
                    children: emergency.map(_requestCard).toList()),
            regular.isEmpty
                ? const Center(child: Text('No pending requests'))
                : ListView(
                    padding: const EdgeInsets.all(12),
                    children: regular.map(_requestCard).toList()),
            signed.isEmpty
                ? const Center(child: Text('No signed outpasses yet'))
                : ListView(
                    padding: const EdgeInsets.all(12),
                    children: signed.map(_requestCard).toList()),
          ],
        ),
      ),
    );
  }
}
