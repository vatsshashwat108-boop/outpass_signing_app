import 'dart:typed_data';

enum UserRole { student, parent, warden }

class AppUser {
  final String id;
  final String username;
  final String password;
  final UserRole role;
  final String? phone; // used by parents to auto-link to their children

  AppUser({
    required this.id,
    required this.username,
    required this.password,
    required this.role,
    this.phone,
  });
}

class StudentProfile {
  final String id;
  final String userId;
  String name;
  String year;
  String hostelName;
  String block;
  String roomNumber;
  String studentPhone;
  String parentPhone;
  Uint8List? idCardBytes;
  String? idCardFileName;

  StudentProfile({
    required this.id,
    required this.userId,
    this.name = '',
    this.year = '',
    this.hostelName = '',
    this.block = '',
    this.roomNumber = '',
    this.studentPhone = '',
    this.parentPhone = '',
    this.idCardBytes,
    this.idCardFileName,
  });
}

/// Lifecycle of an outpass request.
enum OutpassStage { pendingParent, rejectedByParent, pendingWarden, signed }

class OutpassRequest {
  final String id;
  final String studentId; // references StudentProfile.id
  String reason;
  DateTime leavingDate;
  DateTime returningDate;
  bool isEmergency;
  bool? parentApproved; // null = pending, true = approved, false = rejected
  bool wardenSigned;
  final DateTime createdAt;

  OutpassRequest({
    required this.id,
    required this.studentId,
    required this.reason,
    required this.leavingDate,
    required this.returningDate,
    this.isEmergency = false,
    this.parentApproved,
    this.wardenSigned = false,
    DateTime? createdAt,
  }) : createdAt = createdAt ?? DateTime.now();

  OutpassStage get stage {
    if (wardenSigned) return OutpassStage.signed;
    if (parentApproved == false) return OutpassStage.rejectedByParent;
    if (parentApproved == true) return OutpassStage.pendingWarden;
    return OutpassStage.pendingParent;
  }
}
