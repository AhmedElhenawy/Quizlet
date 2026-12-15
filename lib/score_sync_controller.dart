import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/widgets.dart';

import 'firestore_score_store.dart';
import 'pending_score_store.dart';

class ScoreSyncController extends ChangeNotifier with WidgetsBindingObserver {
  ScoreSyncController() {
    WidgetsBinding.instance.addObserver(this);
  }

  final _queue = PendingScoreStore();
  String? _ownerUid;
  Timer? _retry;
  bool _active = true;
  bool _disposed = false;
  bool _busy = false;
  bool _requested = false;
  bool _failed = false;
  int _pendingCount = 0;
  int _session = 0;
  String? _lastSyncedMatch;

  String? get ownerUid => _ownerUid;
  bool get isSyncing => _busy;
  bool get hasFailed => _failed;
  int get pendingCount => _pendingCount;
  String? get lastSyncedMatch => _lastSyncedMatch;

  void setOwner(String? uid) {
    if (_ownerUid == uid) return;
    _retry?.cancel();
    _ownerUid = uid;
    _session++;
    _lastSyncedMatch = null;
    _pendingCount = 0;
    _failed = false;
    notifyListeners();
    unawaited(sync());
  }

  Future<void> sync() async {
    final uid = _ownerUid;
    if (!_active || _disposed || uid == null) return;
    if (_busy) {
      _requested = true;
      return;
    }

    _retry?.cancel();
    _busy = true;
    _requested = false;
    _failed = false;
    // Signing out and back in can happen while Firestore is still responding.
    final session = _session;
    bool current() => !_disposed && session == _session;
    try {
      final scores = await _queue.load(uid);
      if (!current()) return;
      _pendingCount = scores.length;
      notifyListeners();
      if (scores.isEmpty || !_active) return;

      // Check once per batch so offline retries don't start transactions.
      final db = FirebaseFirestore.instance;
      await db
          .doc('players/$uid')
          .get(const GetOptions(source: Source.server))
          .timeout(const Duration(seconds: 15));
      final cloud = FirestoreScoreStore(db);
      for (final score in scores) {
        if (!current() || !_active) break;
        try {
          await cloud.upload(score).timeout(const Duration(seconds: 15));
          await _queue.remove(score);
          if (!current()) break;
          _pendingCount--;
          if (score.challengeId == null) _lastSyncedMatch = score.matchId;
        } on TimeoutException {
          if (current()) _failed = true;
          break;
        } on FirebaseException catch (error) {
          if (current()) _failed = true;
          if (error.code == 'unavailable' ||
              error.code == 'deadline-exceeded') {
            break;
          }
        } catch (_) {
          if (current()) _failed = true;
        }
      }
    } catch (_) {
      if (current()) _failed = true;
    } finally {
      _busy = false;
      if (!_disposed) {
        notifyListeners();
        if (_requested || !current()) {
          unawaited(sync());
        } else if (_active && _failed) {
          _retry = Timer(const Duration(seconds: 15), sync);
        }
      }
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    _active = state == AppLifecycleState.resumed;
    if (_active) {
      unawaited(sync());
    } else {
      _retry?.cancel();
    }
  }

  @override
  void dispose() {
    _disposed = true;
    _retry?.cancel();
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }
}
