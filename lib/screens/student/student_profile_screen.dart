import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../../models/models.dart';
import '../../services/data_store.dart';

class StudentProfileScreen extends StatefulWidget {
  const StudentProfileScreen({super.key});

  @override
  State<StudentProfileScreen> createState() => _StudentProfileScreenState();
}

class _StudentProfileScreenState extends State<StudentProfileScreen> {
  late StudentProfile _profile;

  final _name = TextEditingController();
  final _year = TextEditingController();
  final _hostel = TextEditingController();
  final _block = TextEditingController();
  final _room = TextEditingController();
  final _studentPhone = TextEditingController();
  final _parentPhone = TextEditingController();

  @override
  void initState() {
    super.initState();
    final store = DataStore.instance;
    _profile = store.ensureProfile(store.currentUser!.id);
    _name.text = _profile.name;
    _year.text = _profile.year;
    _hostel.text = _profile.hostelName;
    _block.text = _profile.block;
    _room.text = _profile.roomNumber;
    _studentPhone.text = _profile.studentPhone;
    _parentPhone.text = _profile.parentPhone;
  }

  Future<void> _pickIdCard() async {
    final picker = ImagePicker();
    final file = await picker.pickImage(source: ImageSource.gallery, imageQuality: 80);
    if (file == null) return;
    final bytes = await file.readAsBytes();
    setState(() {
      _profile.idCardBytes = bytes;
      _profile.idCardFileName = file.name;
    });
  }

  void _save() {
    _profile.name = _name.text.trim();
    _profile.year = _year.text.trim();
    _profile.hostelName = _hostel.text.trim();
    _profile.block = _block.text.trim();
    _profile.roomNumber = _room.text.trim();
    _profile.studentPhone = _studentPhone.text.trim();
    _profile.parentPhone = _parentPhone.text.trim();
    DataStore.instance.saveProfile(_profile);
    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Profile saved')));
  }

  Widget _field(TextEditingController c, String label, {TextInputType? type}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: TextField(
        controller: c,
        keyboardType: type,
        decoration: InputDecoration(labelText: label, border: const OutlineInputBorder()),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Center(
            child: GestureDetector(
              onTap: _pickIdCard,
              child: CircleAvatar(
                radius: 48,
                backgroundColor: Colors.grey.shade200,
                backgroundImage:
                    _profile.idCardBytes != null ? MemoryImage(_profile.idCardBytes!) : null,
                child: _profile.idCardBytes == null
                    ? const Icon(Icons.add_a_photo_outlined, size: 32)
                    : null,
              ),
            ),
          ),
          Center(
            child: TextButton(
              onPressed: _pickIdCard,
              child: Text(_profile.idCardBytes == null ? 'Upload ID card' : 'Change ID card'),
            ),
          ),
          const SizedBox(height: 12),
          _field(_name, 'Full Name'),
          _field(_year, 'Year (e.g. 2nd Year)'),
          _field(_hostel, 'Hostel Name'),
          _field(_block, 'Block'),
          _field(_room, 'Room Number'),
          _field(_studentPhone, 'Your Phone Number', type: TextInputType.phone),
          _field(_parentPhone, "Parent's Phone Number", type: TextInputType.phone),
          const SizedBox(height: 8),
          FilledButton(
            onPressed: _save,
            child: const Padding(
              padding: EdgeInsets.symmetric(vertical: 12),
              child: Text('Save Profile'),
            ),
          ),
        ],
      ),
    );
  }
}
