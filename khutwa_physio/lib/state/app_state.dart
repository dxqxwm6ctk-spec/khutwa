import 'dart:async';

import 'package:flutter/material.dart';

import '../data/mock_data.dart';
import '../models/bi.dart';
import '../models/chat_message.dart';
import '../models/notification.dart';
import '../models/visit.dart';

enum SessionType { home, online }

/// Central app state: language, booking-in-progress fields, chat, exercise
/// completion, notification read state, and family selection. Everything is
/// in-memory — there is no backend.
class AppState extends ChangeNotifier {
  Locale _locale = const Locale('en');
  Locale get locale => _locale;
  String get lang => _locale.languageCode;
  bool get isArabic => lang == 'ar';

  void toggleLanguage() {
    _locale = isArabic ? const Locale('en') : const Locale('ar');
    notifyListeners();
  }

  void setLanguage(String code) {
    _locale = Locale(code);
    notifyListeners();
  }

  // ----- selected provider (for physio/booking flow) -----
  int selectedProviderId = 0;
  void selectProvider(int id) {
    selectedProviderId = id;
    notifyListeners();
  }

  // ----- bookmarks -----
  final Set<int> bookmarkedProviderIds = {};
  void toggleBookmark(int id) {
    if (!bookmarkedProviderIds.add(id)) bookmarkedProviderIds.remove(id);
    notifyListeners();
  }

  bool isBookmarked(int id) => bookmarkedProviderIds.contains(id);

  // ----- booking-in-progress -----
  SessionType sessionType = SessionType.home;
  int bookingDayIndex = 0;
  String? bookingSlot;
  String bookingAddressId = 'home';
  String bookingNotes = '';
  String bookingPaymentId = 'cash';
  bool promoApplied = false;

  void resetBookingDraft() {
    sessionType = SessionType.home;
    bookingDayIndex = 0;
    bookingSlot = null;
    bookingAddressId = 'home';
    bookingNotes = '';
    bookingPaymentId = 'cash';
    promoApplied = false;
  }

  void setSessionType(SessionType t) {
    sessionType = t;
    notifyListeners();
  }

  void setBookingDay(int i) {
    bookingDayIndex = i;
    bookingSlot = null;
    notifyListeners();
  }

  void setBookingSlot(String slot) {
    bookingSlot = slot;
    notifyListeners();
  }

  void setBookingAddress(String id) {
    bookingAddressId = id;
    notifyListeners();
  }

  void setBookingNotes(String notes) {
    bookingNotes = notes;
  }

  void setPaymentMethod(String id) {
    bookingPaymentId = id;
    notifyListeners();
  }

  void applyPromo() {
    promoApplied = true;
    notifyListeners();
  }

  int get bookingBasePrice => MockData.providerById(selectedProviderId).price;
  static const transportFee = 3;
  static const promoDiscount = 5;

  int get bookingTotal =>
      bookingBasePrice + transportFee - (promoApplied ? promoDiscount : 0);

  // ----- chat -----
  final List<ChatMessage> chatMessages = List.of(MockData.chatSeed);
  void sendChatMessage(String text) {
    if (text.trim().isEmpty) return;
    chatMessages.add(
      ChatMessage(
        key: 'm${chatMessages.length}',
        fromPatient: true,
        time: const Bi('الآن', 'now'),
        text: Bi(text, text),
      ),
    );
    notifyListeners();
  }

  void receiveAutoReply() {
    chatMessages.add(
      ChatMessage(
        key: 'm${chatMessages.length}',
        fromPatient: false,
        time: const Bi('الآن', 'now'),
        text: MockData.autoReply,
      ),
    );
    notifyListeners();
  }

  // ----- exercise program -----
  final Set<String> exercisesDoneToday = {};
  bool dayLogged = false;

  void toggleExercise(String id) {
    if (!exercisesDoneToday.add(id)) exercisesDoneToday.remove(id);
    notifyListeners();
  }

  void logDay() {
    dayLogged = true;
    notifyListeners();
  }

  // ----- notifications -----
  late List<AppNotification> notifications = List.of(MockData.notifications);

  int get unreadNotificationCount =>
      notifications.where((n) => !n.isRead).length;

  void markAllNotificationsRead() {
    notifications = [
      for (final n in notifications) n.copyWith(isRead: true),
    ];
    notifyListeners();
  }

  void markNotificationRead(String id) {
    notifications = [
      for (final n in notifications)
        if (n.id == id) n.copyWith(isRead: true) else n,
    ];
    notifyListeners();
  }

  // ----- family -----
  String selectedFamilyMemberId = 'self';
  void selectFamilyMember(String id) {
    selectedFamilyMemberId = id;
    notifyListeners();
  }

  // ----- auth (mock) -----
  String phoneDigits = '';
  void setPhoneDigits(String digits) {
    phoneDigits = digits;
    notifyListeners();
  }

  // ===========================================================================
  // Provider (therapist) side state, merged in from khutwa_provider's
  // hand-rolled AppState. Ported as-is (field/method names unchanged) since
  // none of these collide with the patient-side members above — `toast` in
  // particular has no patient-side equivalent, so it is reused directly
  // rather than duplicated.
  // ===========================================================================

  bool avail = true;
  bool autoAccept = false;

  List<int> pendingRequestKeys = [0, 1];

  int visitIdx = 0;
  bool visitStarted = false;

  int secs = 1462;
  Timer? _sessionTimer;
  List<int> doneExerciseIdx = [0, 1, 2];
  int pain = 2;
  String sessionNote = '';

  List<int> planSelected = [0, 1, 2];
  String collectMethod = 'cash';

  int selectedDay = 2;

  String? toast;
  Timer? _toastTimer;

  Visit get currentVisit => MockData.todayVisits[visitIdx];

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
    _sessionTimer?.cancel();
    _sessionTimer = Timer.periodic(const Duration(seconds: 1), (_) {
      secs++;
      notifyListeners();
    });
  }

  void stopSessionTimer() {
    _sessionTimer?.cancel();
    _sessionTimer = null;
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
    _sessionTimer?.cancel();
    _toastTimer?.cancel();
    super.dispose();
  }
}
