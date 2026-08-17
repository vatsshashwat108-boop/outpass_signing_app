import 'package:flutter/material.dart';
import '../models/models.dart';

class StatusChip extends StatelessWidget {
  final OutpassRequest outpass;
  const StatusChip({super.key, required this.outpass});

  @override
  Widget build(BuildContext context) {
    late Color color;
    late String label;
    switch (outpass.stage) {
      case OutpassStage.pendingParent:
        color = Colors.orange;
        label = 'Waiting for Parent';
        break;
      case OutpassStage.rejectedByParent:
        color = Colors.red;
        label = 'Rejected by Parent';
        break;
      case OutpassStage.pendingWarden:
        color = Colors.blue;
        label = 'Waiting for Warden';
        break;
      case OutpassStage.signed:
        color = Colors.green;
        label = 'Signed';
        break;
    }
    return Chip(
      label: Text(label, style: const TextStyle(color: Colors.white, fontSize: 12)),
      backgroundColor: color,
      visualDensity: VisualDensity.compact,
      padding: EdgeInsets.zero,
      materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
    );
  }
}
