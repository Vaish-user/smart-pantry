import 'dart:io';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../navigation/main_tab_navigation.dart';
import '../services/session_service.dart';
import 'settings_screen.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  static const Color _primaryGreen = Color(0xFF8FA486);

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  String _name = "User";
  String _email = "";
  String _gender = "";
  String _region = "";
  String _phone = "";
  String _language = "";
  String _favouriteFood = "";
  String _photoUrl = "";

  bool _busy = false;
  bool _loading = true;
  bool _saving = false;
  bool _isEditing = false;
  String? _userId;
  XFile? _pickedImage;

  final _formKey = GlobalKey<FormState>();
  final _nameCtrl = TextEditingController();
  final _genderCtrl = TextEditingController();
  final _regionCtrl = TextEditingController();
  final _phoneCtrl = TextEditingController();
  final _languageCtrl = TextEditingController();
  final _favouriteFoodCtrl = TextEditingController();

  final _picker = ImagePicker();
  final _db = FirebaseFirestore.instance;
  final _storage = FirebaseStorage.instance;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _genderCtrl.dispose();
    _regionCtrl.dispose();
    _phoneCtrl.dispose();
    _languageCtrl.dispose();
    _favouriteFoodCtrl.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    await SessionService.instance.init();
    final userId = FirebaseAuth.instance.currentUser?.uid;
    final fallbackName = await SessionService.instance.displayName;
    final fallbackEmail = await SessionService.instance.email;

    if (!mounted) return;
    if (userId == null || userId.isEmpty) {
      setState(() {
        _name = fallbackName ?? "User";
        _email = fallbackEmail ?? "";
        _loading = false;
      });
      _syncControllers();
      return;
    }

    try {
      final doc = await _db.collection('users').doc(userId).get();
      final data = doc.data() ?? <String, dynamic>{};
      if (!mounted) return;
      setState(() {
        _userId = userId;
        _name = ((data['name'] as String?) ?? "").trim().isNotEmpty
            ? (data['name'] as String).trim()
            : (fallbackName ?? "User");
        _email = ((data['email'] as String?) ?? "").trim().isNotEmpty
            ? (data['email'] as String).trim()
            : (fallbackEmail ?? "");
        _gender = ((data['gender'] as String?) ?? "").trim();
        _region = ((data['region'] as String?) ?? "").trim();
        _phone = ((data['phone'] as String?) ?? "").trim();
        _language = ((data['language'] as String?) ?? "").trim();
        _favouriteFood = ((data['favouriteFood'] as String?) ?? "").trim();
        _photoUrl = ((data['photoUrl'] as String?) ?? "").trim();
        _loading = false;
      });
      _syncControllers();
    } on FirebaseException catch (e) {
      debugPrint('Firestore load profile failed: ${e.code} ${e.message}');
      if (!mounted) return;
      setState(() {
        _userId = userId;
        _name = fallbackName ?? "User";
        _email = fallbackEmail ?? "";
        _loading = false;
      });
      _syncControllers();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Could not load profile (${e.code})')),
      );
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _userId = userId;
        _name = fallbackName ?? "User";
        _email = fallbackEmail ?? "";
        _loading = false;
      });
      _syncControllers();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Could not load profile: $e')),
      );
    }
  }

  void _syncControllers() {
    _nameCtrl.text = _name;
    _genderCtrl.text = _gender;
    _regionCtrl.text = _region;
    _phoneCtrl.text = _phone;
    _languageCtrl.text = _language;
    _favouriteFoodCtrl.text = _favouriteFood;
  }

  Future<void> _pickProfilePhoto() async {
    if (!_isEditing) return;
    try {
      final image = await _picker.pickImage(
        source: ImageSource.gallery,
        imageQuality: 85,
      );
      if (image == null || !mounted) return;
      setState(() => _pickedImage = image);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Could not pick image: $e')),
      );
    }
  }

  Future<String> _uploadProfilePhoto(String userId) async {
    if (_pickedImage == null) return _photoUrl;
    final ref = _storage.ref().child('profile_photos/$userId.jpg');
    await ref.putFile(File(_pickedImage!.path));
    return ref.getDownloadURL();
  }

  Future<void> _saveProfile() async {
    if (_saving) return;

    final user = FirebaseAuth.instance.currentUser;
    if (user == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please sign in again.')),
      );
      return;
    }

    final uid = user.uid;
    if (_userId != uid) {
      // Ensure we always write to the authenticated user's document.
      setState(() => _userId = uid);
      await SessionService.instance.setSession(
        userId: uid,
        email: user.email ?? _email,
      );
    }

    if (!_formKey.currentState!.validate()) return;

    setState(() => _saving = true);
    try {
      final photoUrl = await _uploadProfilePhoto(uid);
      final payload = <String, dynamic>{
        'name': _nameCtrl.text.trim(),
        'email': _email,
        'gender': _genderCtrl.text.trim(),
        'region': _regionCtrl.text.trim(),
        'phone': _phoneCtrl.text.trim(),
        'language': _languageCtrl.text.trim(),
        'favouriteFood': _favouriteFoodCtrl.text.trim(),
        'photoUrl': photoUrl,
      };
      await _db.collection('users').doc(uid).set(
            payload,
            SetOptions(merge: true),
          );
      await SessionService.instance.setDisplayName(
        payload['name'] as String,
      );

      if (!mounted) return;
      setState(() {
        _name = payload['name'] as String;
        _gender = payload['gender'] as String;
        _region = payload['region'] as String;
        _phone = payload['phone'] as String;
        _language = payload['language'] as String;
        _favouriteFood = payload['favouriteFood'] as String;
        _photoUrl = payload['photoUrl'] as String;
        _pickedImage = null;
        _isEditing = false;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Profile updated')),
      );
    } on FirebaseException catch (e) {
      debugPrint('Firestore save profile failed: ${e.code} ${e.message}');
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Could not update profile (${e.code})')),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Could not update profile: $e')),
      );
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Future<void> _logout() async {
    if (_busy) return;

    setState(() => _busy = true);

    try {
      await SessionService.instance.clear();
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  InputDecoration _editDecoration(String title) {
    return InputDecoration(
      labelText: title,
      isDense: true,
      border: const OutlineInputBorder(),
      enabledBorder: const OutlineInputBorder(),
      focusedBorder: const OutlineInputBorder(),
    );
  }

  Widget _info(String title, String value) {
    if (!_isEditing || title == "Email") {
      return Container(
        margin: const EdgeInsets.only(bottom: 16),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: const [
            BoxShadow(
              color: Color(0x08000000),
              blurRadius: 8,
              offset: Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: const TextStyle(
                fontSize: 12,
                color: Color(0xFF6B7268),
                fontWeight: FontWeight.w500,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              value.isEmpty ? "—" : value,
              style: const TextStyle(
                fontSize: 16,
                color: Color(0xFF2C312B),
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      );
    }

    final controller = switch (title) {
      "Name" => _nameCtrl,
      "Gender" => _genderCtrl,
      "Region" => _regionCtrl,
      "Phone" => _phoneCtrl,
      "Language" => _languageCtrl,
      "Favourite Food" => _favouriteFoodCtrl,
      _ => _nameCtrl,
    };

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      child: TextFormField(
        controller: controller,
        decoration: InputDecoration(
          labelText: title,
          labelStyle: const TextStyle(color: Color(0xFF6B7268)),
          filled: true,
          fillColor: Colors.white,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide.none,
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: Color(0xFFDDE6D5)),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: ProfileScreen._primaryGreen),
          ),
          contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        ),
        validator: (v) {
          final text = (v ?? "").trim();
          if (title == "Name" && text.isEmpty) return 'Name is required';
          if (title == "Phone" && text.isEmpty) return 'Phone is required';
          return null;
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    ImageProvider<Object>? photoProvider;
    if (_pickedImage != null) {
      photoProvider = FileImage(File(_pickedImage!.path));
    } else if (_photoUrl.isNotEmpty) {
      photoProvider = NetworkImage(_photoUrl);
    }

    return Scaffold(
      backgroundColor: MainTabNavigation.shellBackground,
      appBar: AppBar(
        title: Text(
          "Hi $_name",
          style: const TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w600,
          ),
        ),
        backgroundColor: ProfileScreen._primaryGreen,
        elevation: 0,
        actions: [
          IconButton(
            icon: Icon(_isEditing ? Icons.close : Icons.edit, size: 22),
            onPressed: _loading || _saving
                ? null
                : () {
                    setState(() {
                      _isEditing = !_isEditing;
                      if (!_isEditing) {
                        _pickedImage = null;
                        _syncControllers();
                      }
                    });
                  },
          ),
          IconButton(
            icon: const Icon(Icons.settings, size: 22),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => SettingsScreen()),
              );
            },
          ),
        ],
      ),
      body: _loading
          ? const Center(
              child: CircularProgressIndicator(
                color: ProfileScreen._primaryGreen,
              ),
            )
          : SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Form(
                key: _formKey,
                child: Column(
                  children: [
                    GestureDetector(
                      onTap: _pickProfilePhoto,
                      child: Container(
                        padding: const EdgeInsets.all(4),
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: ProfileScreen._primaryGreen,
                            width: 3,
                          ),
                        ),
                        child: CircleAvatar(
                          radius: 44,
                          backgroundImage: photoProvider,
                          backgroundColor: const Color(0xFFF8F8F4),
                          child: photoProvider == null
                              ? const Icon(
                                  Icons.person,
                                  size: 40,
                                  color: Color(0xFF6B7268),
                                )
                              : null,
                        ),
                      ),
                    ),
                    const SizedBox(height: 24),
                    _info("Name", _name),
                    _info("Email", _email.isEmpty ? "—" : _email),
                    _info("Gender", _gender),
                    _info("Region", _region),
                    _info("Phone", _phone),
                    _info("Language", _language),
                    _info("Favourite Food", _favouriteFood),
                    const SizedBox(height: 24),
                    if (_isEditing)
                      SizedBox(
                        width: double.infinity,
                        height: 50,
                        child: ElevatedButton(
                          onPressed: _saving ? null : _saveProfile,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: ProfileScreen._primaryGreen,
                            foregroundColor: Colors.white,
                            elevation: 0,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          child: _saving
                              ? const SizedBox(
                                  width: 24,
                                  height: 24,
                                  child: CircularProgressIndicator(
                                    color: Colors.white,
                                    strokeWidth: 2.4,
                                  ),
                                )
                              : const Text(
                                  "Save",
                                  style: TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                        ),
                      ),
                    if (_isEditing) const SizedBox(height: 12),
                    SizedBox(
                      width: double.infinity,
                      height: 50,
                      child: ElevatedButton(
                        onPressed: _busy || _saving ? null : _logout,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFFE57373),
                          foregroundColor: Colors.white,
                          elevation: 0,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        child: _busy
                            ? const SizedBox(
                                width: 24,
                                height: 24,
                                child: CircularProgressIndicator(
                                  color: Colors.white,
                                  strokeWidth: 2.4,
                                ),
                              )
                            : const Text(
                                "Logout",
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
    );
  }
}