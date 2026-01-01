import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class UserProvider extends ChangeNotifier {
  Map<String, dynamic>? _user;
  String _className = '';
  String _uid = '';

  Map<String, dynamic>? get user => _user;
  String get uid => _uid; // ✅ TAMBAH INI
  String get name => _user?['name'] ?? '';
  String get classId => _user?['class_id'] ?? '';
  String get className => _className;

  /// ========= SET USER =========
  void setUser({
    required String uid,
    required Map<String, dynamic> data,
  }) {
    _uid = uid; // 🔥 SIMPAN UID
    _user = data;
    _loadClassName();
    notifyListeners();
  }

  /// ========= LOAD CLASS =========
  Future<void> _loadClassName() async {
    if (_user == null || _user!['class_id'] == null) return;

    final doc = await FirebaseFirestore.instance
        .collection('classes')
        .doc(_user!['class_id'])
        .get();

    _className = doc.data()?['name'] ?? '';
    notifyListeners();
  }

  void clear() {
    _uid = '';
    _user = null;
    _className = '';
    notifyListeners();
  }
}
