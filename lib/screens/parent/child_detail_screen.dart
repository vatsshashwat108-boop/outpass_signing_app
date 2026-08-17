import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../models/models.dart';
import '../../services/data_store.dart';
import '../../widgets/status_chip.dart';

class ChildDetailScreen extends StatefulWidget {
  final String studentId;
  const ChildDetailScreen({super.key, required this.studentId});

  @override
  State<ChildDetailScreen> createState() => _ChildDetailScreenState();
}

class _ChildDetailScreenState extends State<ChildDetailScreen> {
  final _dateFmt = DateFormat('dd MMM yyyy, hh:mm a');

  Future<void> _decide(OutpassRequest o, bool approve) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(approve ? 'Give Permission?' : 'Deny Permission?'),
        content: Text(
          approve
              ? 'Are you sure you want to permit this outpass request?'
              : 'Are you sure you want to deny this outpass request?',
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
          FilledButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Confirm')),
        ],
      ),
    );
    if (confirmed == true) {
      DataStore.instance.setParentApproval(o.id, approve);
      setState(() {});
    }
  }

  @override
  Widget build(BuildContext context) {
    final store = DataStore.instance;
    final profile = store.profileById(widget.studentId);
    final requests = store.outpassesForStudent(widget.studentId);

    if (profile == null) {
      return const Scaffold(body: Center(child: Text('Student not found')));
    }

    return Scaffold(
      appBar: AppBar(title: Text(profile.name.isEmpty ? 'Student' : profile.name)),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Personal Information', style: Theme.of(context).textTheme.titleMedium),
                  const Divider(),
                  Text('Year: ${profile.year}'),
                  Text('Hostel: ${profile.hostelName}'),
                  Text('Block: ${profile.block}'),
                  Text('Room: ${profile.roomNumber}'),
                  Text('Phone: ${profile.studentPhone}'),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          Text('Outpass Requests', style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 8),
          if (requests.isEmpty) const Text('No requests yet.'),
          ...requests.map((o) {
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
                            child: Text(o.reason,
                                style: const TextStyle(fontWeight: FontWeight.w600))),
                        StatusChip(outpass: o),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text('Leaving: ${_dateFmt.format(o.leavingDate)}',
                        style: Theme.of(context).textTheme.bodySmall),
                    Text('Returning: ${_dateFmt.format(o.returningDate)}',
                        style: Theme.of(context).textTheme.bodySmall),
                    if (o.stage == OutpassStage.pendingParent) ...[
                      const SizedBox(height: 10),
                      Row(
                        children: [
                          Expanded(
                            child: OutlinedButton.icon(
                              onPressed: () => _decide(o, false),
                              icon: const Icon(Icons.close, color: Colors.red),
                              label: const Text('Deny'),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: FilledButton.icon(
                              onPressed: () => _decide(o, true),
                              icon: const Icon(Icons.check),
                              label: const Text('Permit'),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ],
                ),
              ),
            );
          }),
        ],
      ),
    );
  }
}
