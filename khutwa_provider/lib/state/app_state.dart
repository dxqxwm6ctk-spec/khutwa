import 'dart:async';
import 'package:flutter/material.dart';

import '../data/mock_data.dart';
import '../models/visit.dart';

/// Global mutable app state, mirroring the `state` object in the original
/// design script (avail, requests, visitIdx, session timer, pain, notes,
/// wrap-up selections, day, toast).
class AppState extends ChangeNotifier {
  bool arabic = true;

  bool avail = true;
  bool autoAccept = false;

  List<int> pendingRequestKeys = [0, 1];

  int visitIdx = 0;
  bool visitStarted = false;

  int secs = 1462;
  Timer? _timer;
  List<int> doneExerciseIdx = [0, 1, 2];
  int pain = 2;
  String sessionNote = '';

  List<int> planSelected = [0, 1, 2];
  String collectMethod = 'cash';

  int selectedDay = 2;

  String? toast;
  Timer? _toastTimer;

  Visit get currentVisit => MockData.todayVisits[visitIdx];

  void toggleLanguage(bool ar) {
    arabic = ar;
    notifyListeners();
  }

  void toggleAvailability() {
    avail = !avail;
    notifyListeners();
  }

  void toggleAutoAccept() {
    autoAccept = !autoAccept;
    notifyListeners();
  }

  void acceptRequest(int key) {
    pendingRequestKeys = pendingRequestKeys.where((k) => k != key).toList();
    notifyListeners();
  }

  void declineRequest(int key) {
    pendingRequestKeys = pendingRequestKeys.where((k) => k != key).toList();
    notifyListeners();
  }

  void openVisit(int idx) {
    visitIdx = idx;
    notifyListeners();
  }

  void markArrived() {
    visitStarted = true;
    notifyListeners();
  }

  void startSessionTimer() {
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      secs++;
      notifyListeners();
    });
  }

  void stopSessionTimer() {
    _timer?.cancel();
    _timer = null;
  }

  void toggleExerciseDone(int i) {
    if (doneExerciseIdx.contains(i)) {
      doneExerciseIdx = doneExerciseIdx.where((x) => x != i).toList();
    } else {
      doneExerciseIdx = [...doneExerciseIdx, i];
    }
    notifyListeners();
  }

  void setPain(int i) {
    pain = i;
    notifyListeners();
  }

  void setSessionNote(String v) {
    sessionNote = v;
  }

  void togglePlanItem(int i) {
    if (planSelected.contains(i)) {
      planSelected = planSelected.where((x) => x != i).toList();
    } else {
      planSelected = [...planSelected, i];
    }
    notifyListeners();
  }

  void setCollectMethod(String m) {
    collectMethod = m;
    notifyListeners();
  }

  void resetSessionForNextVisit() {
    visitStarted = false;
    secs = 1462;
    doneExerciseIdx = [0, 1, 2];
    pain = 2;
    sessionNote = '';
    planSelected = [0, 1, 2];
    collectMethod = 'cash';
  }

  void setDay(int i) {
    selectedDay = i;
    notifyListeners();
  }

  void showToast(String message) {
    _toastTimer?.cancel();
    toast = message;
    notifyListeners();
    _toastTimer = Timer(const Duration(milliseconds: 2600), () {
      toast = null;
      notifyListeners();
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    _toastTimer?.cancel();
    super.dispose();
  }
}
