import 'package:flutter/foundation.dart';
import '../models/models.dart';

/// Simple in-memory "backend". Everything resets when the app restarts.
/// Swap this class for real API/Firebase calls later without touching the
/// screens much — they only ever talk to DataStore.instance.
class DataStore extends ChangeNotifier {
  DataStore._internal() {
    // Seed one warden account so there's always a way to log in as staff.
    users.add(AppUser(
      id: 'u_warden_default',
      username: 'warden',
      password: 'warden123',
      role: UserRole.warden,
    ));
  }
  static final DataStore instance = DataStore._internal();

  final List<AppUser> users = [];
  final List<StudentProfile> profiles = [];
  final List<OutpassRequest> outpasses = [];

  AppUser? currentUser;

  int _idCounter = 0;
  String _nextId(String prefix) =>
      '${prefix}_${_idCounter++}_${DateTime.now().millisecondsSinceEpoch}';

  // ---------------- AUTH ----------------

  String? register({
    required String username,
    required String password,
    required UserRole role,
    String? phone,
  }) {
    final exists =
        users.any((u) => u.username.toLowerCase() == username.toLowerCase());
    if (exists) return 'Username already taken';
    users.add(AppUser(
      id: _nextId('u'),
      username: username,
      password: password,
      role: role,
      phone: phone,
    ));
    notifyListeners();
    return null; // success
  }

  String? login(String username, String password) {
    final user = users.firstWhere(
      (u) =>
          u.username.toLowerCase() == username.toLowerCase() &&
          u.password == password,
      orElse: () =>
          AppUser(id: '', username: '', password: '', role: UserRole.student),
    );
    if (user.id.isEmpty) return 'Invalid username or password';
    currentUser = user;
    notifyListeners();
    return null;
  }

  void logout() {
    currentUser = null;
    notifyListeners();
  }

  // ---------------- STUDENT PROFILE ----------------

  StudentProfile? profileForUser(String userId) {
    try {
      return profiles.firstWhere((p) => p.userId == userId);
    } catch (_) {
      return null;
    }
  }

  StudentProfile? profileById(String id) {
    try {
      return profiles.firstWhere((p) => p.id == id);
    } catch (_) {
      return null;
    }
  }

  StudentProfile ensureProfile(String userId) {
    var p = profileForUser(userId);
    if (p == null) {
      p = StudentProfile(id: _nextId('p'), userId: userId);
      profiles.add(p);
    }
    return p;
  }

  void saveProfile(StudentProfile profile) {
    final idx = profiles.indexWhere((p) => p.userId == profile.userId);
    if (idx >= 0) {
      profiles[idx] = profile;
    } else {
      profiles.add(profile);
    }
    notifyListeners();
  }

  // ---------------- PARENT LINKING ----------------

  /// A parent is linked to a child simply by matching phone numbers:
  /// the number the student entered as "parent's phone" must equal the
  /// phone number the parent registered with.
  List<StudentProfile> childrenForParentPhone(String phone) {
    final cleaned = phone.trim();
    if (cleaned.isEmpty) return [];
    return profiles.where((p) => p.parentPhone.trim() == cleaned).toList();
  }

  // ---------------- OUTPASS ----------------

  OutpassRequest createOutpass({
    required String studentId,
    required String reason,
    required DateTime leavingDate,
    required DateTime returningDate,
    required bool isEmergency,
  }) {
    final req = OutpassRequest(
      id: _nextId('o'),
      studentId: studentId,
      reason: reason,
      leavingDate: leavingDate,
      returningDate: returningDate,
      isEmergency: isEmergency,
    );
    outpasses.add(req);
    notifyListeners();
    return req;
  }

  List<OutpassRequest> outpassesForStudent(String studentId) {
    return outpasses.where((o) => o.studentId == studentId).toList()
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
  }

  void setParentApproval(String outpassId, bool approved) {
    final o = outpasses.firstWhere((o) => o.id == outpassId);
    o.parentApproved = approved;
    notifyListeners();
  }

  void signOutpass(String outpassId) {
    final o = outpasses.firstWhere((o) => o.id == outpassId);
    o.wardenSigned = true;
    notifyListeners();
  }

  List<OutpassRequest> get allOutpasses =>
      outpasses.toList()..sort((a, b) => b.createdAt.compareTo(a.createdAt));

  List<OutpassRequest> get emergencyOutpasses => allOutpasses
      .where((o) => o.isEmergency && !o.wardenSigned)
      .toList();

  List<OutpassRequest> get nonEmergencyOutpasses => allOutpasses
      .where((o) => !o.isEmergency && !o.wardenSigned)
      .toList();

  List<OutpassRequest> get signedOutpasses =>
      allOutpasses.where((o) => o.wardenSigned).toList();
}
