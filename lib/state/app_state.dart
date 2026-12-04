import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqflite/sqflite.dart';

import '../data/app_database.dart';
import '../models/models.dart';
import '../services/security_service.dart';

/// État global : profil, catalogue, et un compteur de révision qui
/// déclenche le rafraîchissement des écrans après chaque modification.
class AppState extends ChangeNotifier {
  AppState(this._db, this.security, this.prefs);

  AppDatabase _db;
  final SecurityService security;
  final SharedPreferences prefs;

  AppDatabase get db => _db;
  Merchant? merchant;
  List<Product> products = [];
  int revision = 0;

  bool get isConfigured => merchant != null && merchant!.businessName.trim().isNotEmpty;

  Future<void> load() async {
    merchant = await _db.getMerchant();
    products = await _db.getProducts();
    notifyListeners();
  }

  void _changed() {
    revision++;
    notifyListeners();
  }

  Future<void> saveMerchant(Merchant m) async {
    await _db.saveMerchant(m);
    merchant = m;
    _changed();
  }

  Future<void> saveProduct(Product p) async {
    await _db.saveProduct(p);
    products = await _db.getProducts();
    _changed();
  }

  Future<void> deleteProduct(int id) async {
    await _db.deleteProduct(id);
    products = await _db.getProducts();
    _changed();
  }

  Future<Receipt> createReceipt(Receipt draft) async {
    final r = await _db.insertReceipt(draft);
    _changed();
    return r;
  }

  Future<void> cancelReceipt(int id, {String? reason}) async {
    await _db.cancelReceipt(id, reason: reason);
    _changed();
  }

  /// Efface les données de l'application : base, catalogue, logo, PDF
  /// générés, code PIN et caches. Action déclenchée uniquement par
  /// « Supprimer mes données », après confirmation.
  Future<void> wipeAll() async {
    await _db.wipeAll();
    await security.removePin();
    await prefs.remove('update_latest');
    await prefs.remove('update_last_check');
    try {
      final docs = await getApplicationDocumentsDirectory();
      final recus = Directory(p.join(docs.path, 'recus'));
      if (recus.existsSync()) recus.deleteSync(recursive: true);
      for (final entity in Directory(docs.path).listSync()) {
        if (entity is File && p.basename(entity.path).startsWith('logo_')) {
          entity.deleteSync();
        }
      }
    } catch (_) {
      // Le nettoyage des fichiers ne doit pas empêcher la remise à zéro.
    }
    merchant = null;
    products = [];
    _changed();
  }

  /// Restaure une sauvegarde (.db) après vérification de sa structure.
  /// L'ancienne base est mise de côté puis remise en place si l'opération
  /// échoue, pour ne jamais laisser l'application sans base utilisable.
  Future<bool> restoreBackup(String sourcePath) async {
    final target = await _db.path;
    if (p.equals(p.absolute(sourcePath), p.absolute(target))) return false;
    final tmp = '$target.restore';
    final previous = '$target.pre-restore';
    var closed = false;

    try {
      final probe = await openReadOnlyDatabase(sourcePath);
      final tables = await probe.rawQuery(
        "SELECT name FROM sqlite_master WHERE type='table' AND name IN ('receipts','merchant','receipt_items','counters')",
      );
      await probe.close();
      if (tables.length < 4) return false;

      await File(sourcePath).copy(tmp);
      await _db.close();
      closed = true;
      if (await File(previous).exists()) await File(previous).delete();
      await File(target).rename(previous);
      try {
        await File(tmp).rename(target);
        _db = await AppDatabase.open(path: target);
      } catch (_) {
        await _restorePrevious(target, previous);
        rethrow;
      }
      await load();
      _changed();
      if (await File(previous).exists()) await File(previous).delete();
      return true;
    } catch (_) {
      if (await File(tmp).exists()) {
        try {
          await File(tmp).delete();
        } catch (_) {}
      }
      if (closed) {
        try {
          if (!await File(target).exists()) await _restorePrevious(target, previous);
          _db = await AppDatabase.open(path: target);
        } catch (_) {
          // L'appelant reçoit false ; les fichiers restent récupérables.
        }
      }
      return false;
    }
  }

  static Future<void> _restorePrevious(String target, String previous) async {
    if (!await File(previous).exists()) return;
    if (await File(target).exists()) await File(target).delete();
    await File(previous).rename(target);
  }
}
