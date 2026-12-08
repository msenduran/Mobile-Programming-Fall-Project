import 'dart:async';

import 'package:flutter/foundation.dart';

import '../../../data/repositories/chore/chore_repository.dart';
import '../../../domain/chore_rotation.dart';
import '../../../domain/models/chore.dart';
import '../../../utils/id.dart';

class ChoreViewModel extends ChangeNotifier {
  ChoreViewModel(
    this._repository, {
    required this.houseId,
    required this.memberId,
    DateTime Function()? clock,
  }) : _clock = clock ?? DateTime.now {
    _subscription = _repository
        .watchChores(houseId)
        .listen(
          (chores) {
            _chores = chores;
            isLoading = false;
            hasError = false;
            notifyListeners();
          },
          onError: (Object error) {
            _chores = [];
            isLoading = false;
            hasError = true;
            notifyListeners();
          },
        );
    _timer = Timer.periodic(
      const Duration(minutes: 1),
      (_) => notifyListeners(),
    );
  }

  final ChoreRepository _repository;
  final String houseId;
  final String memberId;
  final DateTime Function() _clock;
  late final StreamSubscription<List<Chore>> _subscription;
  late final Timer _timer;
  List<Chore> _chores = [];
  List<Chore> get chores => List.unmodifiable(_chores);
  bool isLoading = true;
  bool hasError = false;
  bool isBusy = false;
  bool _disposed = false;

  String? onDuty(Chore chore) => choreMemberOnDuty(chore, _clock());
  bool done(Chore chore) => choreDoneThisWeek(chore, _clock());
  bool canMarkDone(Chore chore) => onDuty(chore) == memberId && !done(chore);

  Future<void> _perform(Future<void> Function() operation) async {
    if (isBusy) return;
    isBusy = true;
    notifyListeners();
    try {
      await operation();
    } finally {
      isBusy = false;
      if (!_disposed) notifyListeners();
    }
  }

  Future<void> add(String name, List<String> members) async {
    final trimmed = name.trim();
    if (trimmed.isEmpty ||
        trimmed.length > Chore.maxNameLength ||
        members.isEmpty) {
      return;
    }
    await _perform(
      () => _repository.addChore(
        Chore(
          id: newId(),
          houseId: houseId,
          name: trimmed,
          memberOrder: members.toSet().toList(),
          startDate: choreWeekStart(_clock()),
        ),
      ),
    );
  }

  Future<void> markDone(Chore chore) async {
    if (!canMarkDone(chore)) return;
    await _perform(
      () => _repository.markDone(houseId, chore.id, memberId, _clock()),
    );
  }

  @override
  void dispose() {
    _disposed = true;
    _timer.cancel();
    _subscription.cancel();
    super.dispose();
  }
}
