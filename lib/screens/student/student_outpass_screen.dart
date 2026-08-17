import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../services/data_store.dart';
import '../../widgets/status_chip.dart';

class StudentOutpassScreen extends StatefulWidget {
  const StudentOutpassScreen({super.key});

  @override
  State<StudentOutpassScreen> createState() => _StudentOutpassScreenState();
}

class _StudentOutpassScreenState extends State<StudentOutpassScreen> {
  final _dateFmt = DateFormat('dd MMM yyyy, hh:mm a');

  Future<void> _newOutpassDialog() async {
    final store = DataStore.instance;
    final profile = store.ensureProfile(store.currentUser!.id);
    final reasonController = TextEditingController();
    DateTime leaving = DateTime.now();
    DateTime returning = DateTime.now().add(const Duration(hours: 3));
    bool emergency = false;

    await showDialog(
      context: context,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (ctx, setDialogState) {
            Future<void> pickDateTime(bool isLeaving) async {
              final date = await showDatePicker(
                context: ctx,
                initialDate: isLeaving ? leaving : returning,
                firstDate: DateTime.now().subtract(const Duration(days: 1)),
                lastDate: DateTime.now().add(const Duration(days: 60)),
              );
              if (date == null) return;
              final time = await showTimePicker(
                context: ctx,
                initialTime: TimeOfDay.fromDateTime(isLeaving ? leaving : returning),
              );
              if (time == null) return;
              final combined =
                  DateTime(date.year, date.month, date.day, time.hour, time.minute);
              setDialogState(() {
                if (isLeaving) {
                  leaving = combined;
                } else {
                  returning = combined;
                }
              });
            }

            return AlertDialog(
              title: const Text('New Outpass Request'),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    TextField(
                      controller: reasonController,
                      maxLines: 2,
                      decoration: const InputDecoration(
                          labelText: 'Reason for leaving', border: OutlineInputBorder()),
                    ),
                    const SizedBox(height: 12),
                    ListTile(
                      contentPadding: EdgeInsets.zero,
                      title: const Text('Leaving on'),
                      subtitle: Text(_dateFmt.format(leaving)),
                      trailing: const Icon(Icons.edit_calendar_outlined),
                      onTap: () => pickDateTime(true),
                    ),
                    ListTile(
                      contentPadding: EdgeInsets.zero,
                      title: const Text('Returning on'),
                      subtitle: Text(_dateFmt.format(returning)),
                      trailing: const Icon(Icons.edit_calendar_outlined),
                      onTap: () => pickDateTime(false),
                    ),
                    CheckboxListTile(
                      contentPadding: EdgeInsets.zero,
                      value: emergency,
                      onChanged: (v) => setDialogState(() => emergency = v ?? false),
                      title: const Text('Mark as Emergency'),
                      subtitle: const Text('Wardens will see this on top of their list'),
                      controlAffinity: ListTileControlAffinity.leading,
                    ),
                  ],
                ),
              ),
              actions: [
                TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
                FilledButton(
                  onPressed: () {
                    if (reasonController.text.trim().isEmpty) return;
                    store.createOutpass(
                      studentId: profile.id,
                      reason: reasonController.text.trim(),
                      leavingDate: leaving,
                      returningDate: returning,
                      isEmergency: emergency,
                    );
                    Navigator.pop(ctx);
                    setState(() {});
                  },
                  child: const Text('Submit'),
                ),
              ],
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final store = DataStore.instance;
    final profile = store.ensureProfile(store.currentUser!.id);
    final requests = store.outpassesForStudent(profile.id);

    return Scaffold(
      body: requests.isEmpty
          ? const Center(child: Text('No outpass requests yet.'))
          : ListView.builder(
              padding: const EdgeInsets.all(12),
              itemCount: requests.length,
              itemBuilder: (ctx, i) {
                final o = requests[i];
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
                                child: Icon(Icons.warning_amber_rounded,
                                    color: Colors.red, size: 18),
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
                      ],
                    ),
                  ),
                );
              },
            ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _newOutpassDialog,
        icon: const Icon(Icons.add),
        label: const Text('New Outpass'),
      ),
    );
  }
}
