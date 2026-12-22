import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/member.dart';

class LikelembaViewModel extends ChangeNotifier {
  LikelembaViewModel({SharedPreferences? preferences, this.persist = true}) : _prefs = preferences;
  final bool persist;
  SharedPreferences? _prefs;
  final List<Member> _members = [];
  int _turnIndex = 0;
  bool _loaded = false;
  List<Member> get members => List.unmodifiable(_members);
  int get turnIndex => _turnIndex;
  bool get loaded => _loaded;
  int get poolAmount => _members.fold(0, (sum, m) => sum + m.contribution);
  Member? get nextBeneficiary => _members.isEmpty ? null : _members[_turnIndex % _members.length];
  Future<void> load() async {
    _prefs ??= await SharedPreferences.getInstance();
    final raw = _prefs!.getString('likelemba_members');
    if (raw != null) { final data = jsonDecode(raw) as Map<String, dynamic>; _members..clear()..addAll((data['members'] as List).map((e) => Member.fromJson(Map<String, dynamic>.from(e)))); _turnIndex = data['turnIndex'] as int? ?? 0; }
    _loaded = true; notifyListeners();
  }
  Future<void> _save() async { if (!persist) return; final prefs = _prefs ??= await SharedPreferences.getInstance(); await prefs.setString('likelemba_members', jsonEncode({'members': _members.map((e) => e.toJson()).toList(), 'turnIndex': _turnIndex})); }
  Future<bool> addMember(String name, String phone, int contribution) async {
    if (name.trim().length < 2 || !RegExp(r'^\+?[0-9 ]{8,15}$').hasMatch(phone.trim()) || contribution <= 0) return false;
    if (_members.any((m) => m.phone == phone.trim())) return false;
    _members.add(Member(id: DateTime.now().microsecondsSinceEpoch.toString(), name: name.trim(), phone: phone.trim(), contribution: contribution));
    await _save(); notifyListeners(); return true;
  }
  Future<void> removeMember(String id) async { _members.removeWhere((m) => m.id == id); _turnIndex = _members.isEmpty ? 0 : _turnIndex % _members.length; await _save(); notifyListeners(); }
  Future<void> nextTurn() async { if (_members.isNotEmpty) { _turnIndex = (_turnIndex + 1) % _members.length; await _save(); notifyListeners(); } }
  String? validateName(String? value) => value == null || value.trim().length < 2 ? 'Entrez au moins 2 caractères' : null;
  String? validatePhone(String? value) => value == null || !RegExp(r'^\+?[0-9 ]{8,15}$').hasMatch(value.trim()) ? 'Numéro invalide (8 à 15 chiffres)' : null;
}
