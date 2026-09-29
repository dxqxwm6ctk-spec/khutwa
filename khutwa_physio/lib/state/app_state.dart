import 'dart:async';

import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:latlong2/latlong.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../core/api_client.dart';
import '../core/format.dart';
import '../core/social_auth.dart';
import '../core/location.dart';
import '../core/push.dart';
import '../core/realtime.dart';
import '../data/appointments_repository.dart';
import '../data/auth_repository.dart';
import '../data/chat_repository.dart';
import '../data/earnings_repository.dart';
import '../data/exercises_repository.dart';
import '../data/notifications_repository.dart';
import '../data/patients_repository.dart';
import '../data/documents_repository.dart';
import '../data/push_repository.dart';
import '../data/support_repository.dart';
import '../data/therapists_repository.dart';
import '../models/booking.dart';
import '../models/visit_stage.dart';
import '../models/chat_message.dart';
import '../models/support_thread.dart';
import '../models/therapist_document.dart';
import '../models/address.dart';
import '../models/exercise.dart';
import '../models/family_member.dart';
import '../models/notification.dart';
import '../models/earning_record.dart';
import '../models/provider.dart' as model;
import '../models/visit.dart';
import '../models/visit_request.dart';

enum SessionType { home, online }

enum UserRole { patient, therapist }

/// Central app state: auth/session, language, booking-in-progress fields,
/// chat, exercise completion, notification read state, family selection,
/// and (merged in) the provider/therapist-side today/schedule/session state.
///
/// Backed by the live Khutwa NestJS API via [ApiClient] + the repositories in
/// lib/data/. Mutating actions flip local state optimistically and then
/// reconcile against the server's response, reverting on failure.
class AppState extends ChangeNotifier {
  AppState() {
    _therapists = TherapistsRepository(api);
    _documents = DocumentsRepository(api);
    _appointments = AppointmentsRepository(api);
    _patients = PatientsRepository(api);
    _chat = ChatRepository(api);
    _support = SupportRepository(api);
    _notificationsRepo = NotificationsRepository(api);
    _push = PushRepository(api);
    _earnings = EarningsRepository(api);
    _exercisesRepo = ExercisesRepository(api);
    _auth = AuthRepository(api);
    api.onSessionEnded = _onSessionEnded;
    realtime = RealtimeClient(api)
      ..onChatMessage = _onChatEvent
      ..onChatRead = _onChatRead
      ..onVerificationUpdate = _onVerificationUpdate
      ..onSupportUpdate = () {
        loadSupportThread(quiet: true);
      }
      ..onConnectionChanged = (_) => notifyListeners();
    pushClient = PushClient()
      ..onToken = _onPushToken
      ..onNotificationTapped = _onPushTapped;
  }

  /// Live push (chat for now); connected while signed in.
  late final RealtimeClient realtime;

  /// Firebase Cloud Messaging; initialized once at startup regardless of
  /// login state (see main.dart), registered with the backend once signed
  /// in (see _onPushToken).
  late final PushClient pushClient;

  // ===========================================================================
  // Backend wiring: API client + repositories.
  // ===========================================================================

  final ApiClient api = ApiClient();
  late final TherapistsRepository _therapists;
  late final DocumentsRepository _documents;
  late final AppointmentsRepository _appointments;
  late final PatientsRepository _patients;
  late final ChatRepository _chat;
  late final SupportRepository _support;
  late final NotificationsRepository _notificationsRepo;
  late final PushRepository _push;
  late final EarningsRepository _earnings;
  late final ExercisesRepository _exercisesRepo;
  late final AuthRepository _auth;

  // ----- auth/session -----

  String? userId;
  String? userName;
  String? userPhone;

  /// Placeholder the backend gives new accounts until they set a name.
  bool get hasDefaultName => userName == null || userName == 'Khutwa User';

  Future<bool> updateName(String name) async {
    try {
      final res = await _auth.updateMe(name: name.trim());
      userName = res['name'] as String? ?? userName;
      notifyListeners();
      return true;
    } catch (e) {
      showToast(describeError(e));
      return false;
    }
  }

  /// Where the patient is this session, once they've tapped "locate me".
  LatLng? deviceLocation;

  void setDeviceLocation(LatLng p) {
    deviceLocation = p;
    notifyListeners();
  }

  /// Point distances are measured from: the device when known, otherwise
  /// the default address when it has coordinates.
  LatLng? get origin {
    if (deviceLocation != null) return deviceLocation;
    final a = defaultAddress;
    return a?.lat != null && a?.lng != null ? LatLng(a!.lat!, a.lng!) : null;
  }

  /// Straight-line km from [origin] to [p]; null when either is unknown.
  double? distanceTo(model.Provider p) {
    final o = origin;
    if (o == null || p.lat == null || p.lng == null) return null;
    return const Distance().as(LengthUnit.Meter, o, LatLng(p.lat!, p.lng!)) / 1000;
  }
  UserRole? role;
  bool _bootLoading = true;
  bool get bootLoading => _bootLoading;

  bool get isLoggedIn => api.isLoggedIn && userId != null;
  bool get isPatient => role == UserRole.patient;
  bool get isTherapist => role == UserRole.therapist;

  /// The therapist's application stage (NEW, REVIEW, DOCS_MISSING, APPROVED,
  /// REJECTED). Until it is APPROVED the router keeps them on the
  /// application screens.
  String? therapistStage;
  bool get therapistApproved => therapistStage == 'APPROVED';

  static String? _stageOf(Map<String, dynamic> user) =>
      (user['therapistProfile'] as Map<String, dynamic>?)?['verificationStage'] as String?;

  /// Loads persisted tokens and (if present) the current user, so a session
  /// survives an app restart. Called once at boot from main.dart.
  Future<void> bootstrap() async {
    // Independent of login state: a token can arrive before or after
    // sign-in, and is registered with the backend either way once we know
    // who's signed in (see _onPushToken / _registerPushToken above).
    unawaited(pushClient.init());
    final prefs = await SharedPreferences.getInstance();
    final savedLang = prefs.getString(_langKey);
    if (savedLang == 'ar' || savedLang == 'en') _locale = Locale(savedLang!);
    final savedTheme = prefs.getString(_themeModeKey);
    _themeMode = ThemeMode.values.firstWhere((m) => m.name == savedTheme, orElse: () => ThemeMode.system);
    await api.loadTokens();
    if (api.isLoggedIn) {
      try {
        _applyUser(await _auth.me());
        realtime.connect();
        if (_pendingPushToken != null) _registerPushToken(_pendingPushToken!);
      } catch (_) {
        // Stored token is stale/invalid — drop it and fall back to logged out.
        await api.clearTokens();
        userId = null;
        userName = null;
        role = null;
      }
    }
    _bootLoading = false;
    notifyListeners();
  }

  void _onSessionEnded() {
    realtime.disconnect();
    userId = null;
    userName = null;
    role = null;
    therapistStage = null;
    application = null;
    photoStatus = null;
    notifyListeners();
  }

  /// Step 1 of phone auth: ask the backend to text (or, in dev, echo back) an
  /// OTP code. Returns the dev-mode code when present (no real SMS provider
  /// configured outside production) so the UI can be tested without a phone.
  Future<String?> requestOtp(String phone) async {
    final res = await _auth.requestOtp(phone);
    return res['devCode'] as String?;
  }

  /// Step 2: verify the code and establish a session. [roleHint] is the role
  /// chosen on the role-selection screen — only honored by the backend for a
  /// brand-new phone number; an existing account keeps its stored role.
  Future<void> verifyOtpAndLogin(String phone, String code, {required UserRole roleHint}) async {
    await _startSession(await _auth.verifyOtp(phone, code, role: _roleParam(roleHint)));
  }

  /// Signs in with Google. Returns false when the user dismissed the picker.
  /// A new Google account has no phone yet — see [phoneVerified].
  Future<bool> signInWithGoogle({required UserRole roleHint}) =>
      _socialSignIn(SocialAuth.signInWithGoogle(), roleHint);

  /// Sign in with Apple (iPhone). Returns false when the user cancelled.
  Future<bool> signInWithApple({required UserRole roleHint}) =>
      _socialSignIn(SocialAuth.signInWithApple(), roleHint);

  Future<bool> _socialSignIn(Future<String?> idTokenFuture, UserRole roleHint) async {
    final idToken = await idTokenFuture;
    if (idToken == null) return false;
    await _startSession(await _auth.socialSignIn(idToken, role: _roleParam(roleHint)));
    return true;
  }

  /// Whether the account has a verified phone number, which booking and
  /// submitting a therapist application require.
  bool phoneVerified = false;

  /// Sends an OTP to attach [phone] to the signed-in account. Returns the
  /// dev-mode code when present, like [requestOtp].
  Future<String?> requestPhoneLink(String phone) async {
    final res = await _auth.requestPhoneLink(phone);
    return res['devCode'] as String?;
  }

  Future<void> verifyPhoneLink(String phone, String code) async {
    _applyUser(await _auth.verifyPhoneLink(phone, code));
    notifyListeners();
  }

  /// Permanently deletes the account on the server, then signs out locally.
  /// Returns false (after showing why) when the server refuses, e.g. while
  /// a booking is still active.
  Future<bool> deleteAccount() async {
    try {
      await _auth.deleteAccount();
      await SocialAuth.revokeAppleIfSignedIn();
    } catch (e) {
      showToast(describeError(e));
      return false;
    }
    await logout();
    return true;
  }

  static String _roleParam(UserRole r) => r == UserRole.therapist ? 'THERAPIST' : 'PATIENT';

  void _applyUser(Map<String, dynamic> user) {
    userId = user['id'] as String?;
    userName = user['name'] as String?;
    userPhone = user['phone'] as String?;
    phoneVerified = user['phoneVerifiedAt'] != null;
    role = (user['role'] as String?) == 'THERAPIST' ? UserRole.therapist : UserRole.patient;
    therapistStage = _stageOf(user);
  }

  Future<void> _startSession(Map<String, dynamic> res) async {
    await api.saveTokens(res['accessToken'] as String, res['refreshToken'] as String);
    _applyUser(res['user'] as Map<String, dynamic>);
    realtime.connect();
    if (_pendingPushToken != null) _registerPushToken(_pendingPushToken!);
    notifyListeners();
  }

  Future<void> logout() async {
    realtime.disconnect();
    stopSessionTimer();
    _stopSharing();
    final pushToken = pushClient.token;
    if (pushToken != null) {
      _push.unregisterDevice(pushToken).catchError((_) {});
    }
    await api.clearTokens();
    unawaited(SocialAuth.signOut());
    userId = null;
    userName = null;
    userPhone = null;
    phoneVerified = false;
    role = null;
    therapistStage = null;
    application = null;
    photoStatus = null;
    myDocuments = const [];
    // Local UI/session state below is cleared too, so a fresh login (as
    // either role, possibly a different account) doesn't show stale data.
    _bookmarkedProviderIds.clear();
    addresses = [];
    addressesLoaded = false;
    familyMembers = [];
    selectedFamilyMemberId = 'self';
    trackedAppointmentId = null;
    trackedAppointment = null;
    upcomingBookings = [];
    pastBookings = [];
    chatMessages.clear();
    chatPartner = null;
    chatPartnerOnline = false;
    notifications = [];
    pendingRequestKeys = [];
    pendingRequests = [];
    _todayVisits = [];
    todayLoaded = false;
    weekVisits = {};
    weekBlocks = {};
    myProfile = null;
    myProfileRaw = null;
    suspendedAt = null;
    suspendReason = null;
    myVerified = false;
    myDocuments = const [];
    earningsSummary = null;
    earningsList = const [];
    earningsMonth = DateTime(DateTime.now().year, DateTime.now().month);
    visitIdx = 0;
    _sessionAppointmentId = null;
    resetSessionForNextVisit();
    notifyListeners();
  }

  static const _langKey = 'lang';

  /// Arabic is the primary language; the choice is remembered.
  Locale _locale = const Locale('ar');
  Locale get locale => _locale;
  String get lang => _locale.languageCode;
  bool get isArabic => lang == 'ar';

  void toggleLanguage() => setLanguage(isArabic ? 'en' : 'ar');

  void setLanguage(String code) {
    _locale = Locale(code);
    notifyListeners();
    SharedPreferences.getInstance().then((p) => p.setString(_langKey, code));
  }

  static const _themeModeKey = 'themeMode';

  /// System by default; the choice is remembered.
  ThemeMode _themeMode = ThemeMode.system;
  ThemeMode get themeMode => _themeMode;

  void setThemeMode(ThemeMode mode) {
    _themeMode = mode;
    notifyListeners();
    SharedPreferences.getInstance().then((p) => p.setString(_themeModeKey, mode.name));
    // The alternate app icon (iOS) tracks the *effective* brightness, so a
    // switch away from "system" should take effect on the next resume too.
  }

  // ----- selected provider (for physio/booking flow) -----
  String selectedProviderId = '';
  model.Provider? selectedProviderDetail;
  bool selectedProviderLoading = false;

  void selectProvider(String id) {
    if (id != selectedProviderId) unlicensedDisclaimerAccepted = false;
    selectedProviderId = id;
    notifyListeners();
  }

  /// Loads a single therapist's full profile (with reviews) from the backend
  /// and caches it as [selectedProviderDetail]. Screens that need the
  /// provider referenced by [selectedProviderId] (booking, payment, confirm,
  /// track, chat) call this once and then read the cached value, rather than
  /// each re-fetching independently.
  Future<void> loadSelectedProvider() async {
    if (selectedProviderId.isEmpty) return;
    selectedProviderLoading = true;
    notifyListeners();
    try {
      final (provider, reviews) = await _therapists.detail(selectedProviderId);
      selectedProviderDetail = provider;
      selectedProviderReviews = reviews;
    } catch (_) {
      // Leave any previously-cached value in place; caller can retry.
    } finally {
      selectedProviderLoading = false;
      notifyListeners();
    }
  }

  List<dynamic> selectedProviderReviews = const [];

  // ----- therapist list (home/search) -----
  List<model.Provider> providers = [];
  bool providersLoading = false;

  /// The last load failed; screens show an error block with a retry.
  bool providersError = false;

  Future<void> loadProviders({String? category, String? gender, String? q}) async {
    providersLoading = true;
    providersError = false;
    notifyListeners();
    try {
      providers = await _therapists.list(category: category, gender: gender, q: q);
    } catch (_) {
      // Keep whatever was loaded before; caller can retry.
      providersError = true;
    } finally {
      providersLoading = false;
      notifyListeners();
    }
  }

  /// A specialty picked on the home screen for the search tab to apply.
  String? _searchSpecialty;

  void openSearchFor(String category) {
    _searchSpecialty = category;
    notifyListeners();
  }

  /// Returns the pending specialty once, then clears it.
  String? takeSearchSpecialty() {
    final s = _searchSpecialty;
    _searchSpecialty = null;
    return s;
  }

  // ----- bookmarks -----
  final Set<String> _bookmarkedProviderIds = {};
  Set<String> get bookmarkedProviderIds => _bookmarkedProviderIds;

  Future<void> loadBookmarks() async {
    try {
      final list = await _patients.listBookmarks();
      _bookmarkedProviderIds
        ..clear()
        ..addAll(list.map((p) => p.id));
      notifyListeners();
    } catch (_) {
      // Non-fatal — bookmark state simply stays whatever it was.
    }
  }

  Future<void> toggleBookmark(String id) async {
    final wasBookmarked = _bookmarkedProviderIds.contains(id);
    // Optimistic UI: flip immediately, then reconcile with the server.
    if (wasBookmarked) {
      _bookmarkedProviderIds.remove(id);
    } else {
      _bookmarkedProviderIds.add(id);
    }
    notifyListeners();
    try {
      if (wasBookmarked) {
        await _patients.removeBookmark(id);
      } else {
        await _patients.addBookmark(id);
      }
    } catch (_) {
      // Revert on failure.
      if (wasBookmarked) {
        _bookmarkedProviderIds.add(id);
      } else {
        _bookmarkedProviderIds.remove(id);
      }
      notifyListeners();
    }
  }

  bool isBookmarked(String id) => _bookmarkedProviderIds.contains(id);

  // ----- booking-in-progress -----
  SessionType sessionType = SessionType.home;

  /// Day offset from today (0 = today) of the booking day strip.
  int bookingDayIndex = 0;

  /// Local "HH:mm" start of the chosen slot on [bookingDay].
  String? bookingSlot;
  String bookingAddressId = '';
  String bookingNotes = '';

  /// Cash is the only method that is actually processed today — card, CliQ
  /// and wallet need a payment gateway the backend doesn't have yet.
  String bookingPaymentId = 'cash';

  /// The appointment just created by [confirmBooking] — read by
  /// ConfirmScreen/TrackScreen.
  Map<String, dynamic>? lastCreatedAppointment;
  bool bookingSubmitting = false;
  String? bookingError;

  /// Days ahead patients can book (an admin setting, from GET /config).
  int bookingDays = 7;

  /// Days after a session its commission falls due (an admin setting).
  int commissionDueDays = 14;

  /// The support line on WhatsApp (an admin setting), international digits.
  String supportWhatsapp = '962770600234';

  /// Bookable start times, local wall-clock. Every slot is 90 minutes apart,
  /// which fits a 60-minute home visit plus travel.
  /// Replaced by the server's grid from GET /config (the API computes
  /// "next available" on the same grid).
  static List<String> bookingSlotIds = const ['09:00', '10:30', '12:00', '14:00', '16:00', '17:30', '19:00', '20:30'];

  DateTime get bookingDay {
    final now = DateTime.now();
    return DateTime(now.year, now.month, now.day + bookingDayIndex);
  }

  int get bookingDurationMinutes => sessionType == SessionType.home ? 60 : 30;

  DateTime slotStart(DateTime day, String slot) {
    final parts = slot.split(':');
    return DateTime(day.year, day.month, day.day, int.parse(parts[0]), int.parse(parts[1]));
  }

  /// The selected therapist's booked ranges over the booking window.
  List<(DateTime, DateTime)> selectedProviderBusy = [];
  bool busyLoading = false;

  Future<void> loadSelectedProviderBusy() async {
    if (selectedProviderId.isEmpty) return;
    busyLoading = true;
    notifyListeners();
    try {
      final now = DateTime.now();
      final from = DateTime(now.year, now.month, now.day);
      final to = DateTime(now.year, now.month, now.day + bookingDays);
      selectedProviderBusy = await _therapists.busy(selectedProviderId, from, to);
    } catch (_) {
      // Leave slots open; the server still rejects a clash at booking time.
    } finally {
      busyLoading = false;
      notifyListeners();
    }
  }

  /// Whether [slot] on [day] can be booked: in the future and not
  /// overlapping anything the therapist already has.
  bool isSlotOpen(DateTime day, String slot) {
    final start = slotStart(day, slot);
    if (!start.isAfter(DateTime.now())) return false;
    final end = start.add(Duration(minutes: bookingDurationMinutes));
    for (final (bStart, bEnd) in selectedProviderBusy) {
      if (bStart.isBefore(end) && bEnd.isAfter(start)) return false;
    }
    return true;
  }

  void resetBookingDraft() {
    sessionType = SessionType.home;
    bookingDayIndex = 0;
    bookingSlot = null;
    bookingAddressId = _defaultAddressId();
    bookingNotes = '';
    bookingPaymentId = 'cash';
    lastCreatedAppointment = null;
    bookingError = null;
  }

  void setSessionType(SessionType t) {
    sessionType = t;
    // A longer home visit may no longer fit where a 30-min slot did.
    if (bookingSlot != null && !isSlotOpen(bookingDay, bookingSlot!)) bookingSlot = null;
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

  // ----- public platform config (fees, feature flags set by admins) -----
  int configTransportFee = 3;
  bool allowFamilyBookings = true;
  int lateCancelFee = 5;
  int lateCancelWindowHours = 3;
  bool requireHomePlan = true;

  /// Unpaid late-cancellation fees the patient's next visit will include.
  int outstandingLateFees = 0;

  Future<void> loadOutstandingLateFees() async {
    if (!isLoggedIn || isTherapist) return;
    try {
      final json = await api.get('/appointments/late-fees') as Map<String, dynamic>;
      outstandingLateFees = (json['amount'] as num?)?.toInt() ?? 0;
      notifyListeners();
    } catch (_) {
      // The server adds them to the booking regardless.
    }
  }

  /// The fee cancelling now would cost: only a confirmed visit starting
  /// within the late window is charged; withdrawing a request is free.
  int lateCancelFeeFor(String status, DateTime? scheduledAt) {
    if (status != 'CONFIRMED' || scheduledAt == null) return 0;
    return scheduledAt.difference(DateTime.now()) < Duration(hours: lateCancelWindowHours) ? lateCancelFee : 0;
  }

  Future<void> loadConfig() async {
    try {
      final json = await api.get('/config') as Map<String, dynamic>;
      configTransportFee = (json['transportFee'] as num?)?.toInt() ?? configTransportFee;
      allowFamilyBookings = json['allowFamilyBookings'] as bool? ?? allowFamilyBookings;
      lateCancelFee = (json['lateCancelFee'] as num?)?.toInt() ?? lateCancelFee;
      lateCancelWindowHours = (json['lateCancelWindowHours'] as num?)?.toInt() ?? lateCancelWindowHours;
      requireHomePlan = json['requireHomePlan'] as bool? ?? requireHomePlan;
      bookingDays = ((json['bookingDays'] as num?)?.toInt() ?? bookingDays).clamp(1, 60);
      commissionDueDays = (json['commissionDueDays'] as num?)?.toInt() ?? commissionDueDays;
      final support = json['supportWhatsapp'] as String?;
      if (support != null && support.isNotEmpty) supportWhatsapp = support;
      if (bookingDayIndex >= bookingDays) bookingDayIndex = 0;
      final slots = (json['slotTimes'] as List<dynamic>?)?.cast<String>();
      if (slots != null && slots.isNotEmpty) bookingSlotIds = List.unmodifiable(slots);
      notifyListeners();
    } catch (_) {
      // Keep defaults; the server computes the real fee at booking time.
    }
  }

  int get bookingBasePrice => selectedProviderDetail?.price ?? 0;
  int get bookingTransportFee => sessionType == SessionType.home ? configTransportFee : 0;
  int get bookingTotal => bookingBasePrice + bookingTransportFee + outstandingLateFees;

  /// Total actually charged for [lastCreatedAppointment], as priced by the
  /// server (falls back to the draft's estimate).
  int get lastBookingTotal {
    final a = lastCreatedAppointment;
    if (a == null) return bookingTotal;
    int n(String k) => (a[k] as num?)?.toInt() ?? 0;
    return n('fee') + n('transportFee') + n('carriedLateFees') - n('promoDiscount');
  }

  /// Why the draft can't be submitted yet, or null when it can.
  String? get bookingBlocker {
    if (bookingSlot == null) return isArabic ? 'اختر موعد للمتابعة' : 'Pick a time to continue';
    if (sessionType == SessionType.home && bookingAddressId.isEmpty) {
      return isArabic ? 'أضف عنوان الزيارة للمتابعة' : 'Add a visit address to continue';
    }
    return null;
  }

  String get _backendPaymentMethod => switch (bookingPaymentId) {
        'card' => 'CARD',
        'cliq' => 'CLIQ',
        'wallet' => 'WALLET',
        _ => 'CASH',
      };

  /// The patient ticked "Khutwa isn't responsible for this practitioner"
  /// on the review screen — required to book a practitioner not licensed by
  /// the Ministry of Health (dry cupping). Reset for every new booking.
  bool unlicensedDisclaimerAccepted = false;

  void setUnlicensedDisclaimerAccepted(bool v) {
    unlicensedDisclaimerAccepted = v;
    notifyListeners();
  }

  /// Turns the booking draft into a real `POST /appointments` call.
  Future<bool> confirmBooking() async {
    if (selectedProviderId.isEmpty || bookingBlocker != null) return false;
    bookingSubmitting = true;
    bookingError = null;
    notifyListeners();
    try {
      final forFamily = selectedFamilyMemberId != 'self' && allowFamilyBookings;
      final result = await _appointments.create(
        therapistId: selectedProviderId,
        mode: sessionType == SessionType.home ? 'HOME' : 'ONLINE',
        scheduledAt: slotStart(bookingDay, bookingSlot!),
        durationMinutes: bookingDurationMinutes,
        addressId: sessionType == SessionType.home ? bookingAddressId : null,
        familyMemberId: forFamily ? selectedFamilyMemberId : null,
        conditionAr: bookingNotes.isEmpty ? 'استشارة عامة' : bookingNotes,
        conditionEn: bookingNotes.isEmpty ? 'General consultation' : bookingNotes,
        patientNoteAr: bookingNotes.isEmpty ? null : bookingNotes,
        patientNoteEn: bookingNotes.isEmpty ? null : bookingNotes,
        paymentMethod: _backendPaymentMethod,
        acceptedUnlicensedDisclaimer: unlicensedDisclaimerAccepted ? true : null,
      );
      unlicensedDisclaimerAccepted = false;
      lastCreatedAppointment = result;
      return true;
    } catch (e) {
      bookingError = describeError(e);
      // Most likely someone else just took the slot — refresh availability.
      await loadSelectedProviderBusy();
      if (bookingSlot != null && !isSlotOpen(bookingDay, bookingSlot!)) bookingSlot = null;
      return false;
    } finally {
      bookingSubmitting = false;
      notifyListeners();
    }
  }

  // ----- bookings list (patient "my bookings") -----
  List<Booking> upcomingBookings = [];
  List<Booking> pastBookings = [];
  bool bookingsLoading = false;

  /// The last load failed; the bookings screen shows an error with a retry.
  bool bookingsError = false;

  Future<void> loadBookings() async {
    bookingsLoading = true;
    bookingsError = false;
    notifyListeners();
    try {
      final upcomingJson = await _appointments.mine(past: false);
      final pastJson = await _appointments.mine(past: true);
      upcomingBookings = upcomingJson
          .map((e) => Booking.fromJson(e as Map<String, dynamic>, BookingTab.upcoming))
          .toList();
      pastBookings =
          pastJson.map((e) => Booking.fromJson(e as Map<String, dynamic>, BookingTab.past)).toList();
    } catch (_) {
      // Keep whatever was loaded before.
      bookingsError = true;
    } finally {
      bookingsLoading = false;
      notifyListeners();
    }
  }

  /// Submits a review for a DONE appointment (same text used for both
  /// locales — the booking-flow review sheet is a single free-text field,
  /// not a bilingual pair).
  Future<bool> submitReview(String appointmentId, {required int stars, required String text}) async {
    try {
      await _appointments.review(appointmentId, stars: stars, textAr: text, textEn: text);
      await loadBookings();
      return true;
    } catch (e) {
      showToast(describeError(e));
      return false;
    }
  }

  // ----- tracking a single booking -----
  String? trackedAppointmentId;
  Map<String, dynamic>? trackedAppointment;

  /// Points the track screen at [appointmentId] (and its therapist, for the
  /// header card and chat).
  void openTracking(String appointmentId, String therapistId) {
    if (trackedAppointmentId != appointmentId) trackedAppointment = null;
    trackedAppointmentId = appointmentId;
    if (therapistId.isNotEmpty && therapistId != selectedProviderId) {
      selectedProviderId = therapistId;
      selectedProviderDetail = null;
    }
    notifyListeners();
  }

  Future<void> loadTrackedAppointment() async {
    final id = trackedAppointmentId;
    if (id == null) return;
    try {
      trackedAppointment = await _appointments.one(id);
      notifyListeners();
    } catch (_) {
      // Keep the last known state.
    }
  }

  /// Booked/blocked ranges for any therapist over the next [days] days —
  /// used by the reschedule sheet, which may be for a booking other than
  /// the one in the booking draft.
  Future<List<(DateTime, DateTime)>> therapistBusy(String therapistId, {int? days}) async {
    days ??= bookingDays;
    final now = DateTime.now();
    final from = DateTime(now.year, now.month, now.day);
    return _therapists.busy(therapistId, from, DateTime(from.year, from.month, from.day + days));
  }

  /// Moves a booking (either side may). Reloads whichever lists show it.
  Future<bool> reschedule(String appointmentId, DateTime start) async {
    try {
      final updated = await _appointments.reschedule(appointmentId, start);
      if (trackedAppointmentId == appointmentId) trackedAppointment = updated;
      if (isTherapist) {
        await Future.wait([loadTherapistToday(), loadWeekAgenda()]);
      } else {
        await loadBookings();
      }
      notifyListeners();
      return true;
    } catch (e) {
      showToast(describeError(e));
      return false;
    }
  }

  // ----- booking attachments -----

  /// Attaches a report/photo: the patient's to a booking, or the therapist's
  /// to a visit they accepted. Refreshes the booking or the day so the new
  /// file shows up.
  Future<bool> uploadAttachment(String appointmentId, {required List<int> bytes, required String name, String? title}) async {
    final ext = name.split('.').last.toLowerCase();
    final mime = switch (ext) {
      'pdf' => 'application/pdf',
      'png' => 'image/png',
      'webp' => 'image/webp',
      'heic' => 'image/heic',
      _ => 'image/jpeg',
    };
    try {
      await api.postFile('/appointments/$appointmentId/files',
          bytes: bytes, filename: name, mimeType: mime, fields: {if (title != null && title.isNotEmpty) 'title': title});
      if (trackedAppointmentId == appointmentId) await loadTrackedAppointment();
      if (isTherapist) await loadTherapistToday();
      return true;
    } catch (e) {
      showToast(describeError(e));
      return false;
    }
  }

  Future<void> deleteAttachment(String appointmentId, String fileId) async {
    try {
      await api.delete('/appointments/$appointmentId/files/$fileId');
      if (trackedAppointmentId == appointmentId) await loadTrackedAppointment();
      if (isTherapist) await loadTherapistToday();
    } catch (e) {
      showToast(describeError(e));
    }
  }

  /// A 10-minute link that opens the file without an auth header (image
  /// widgets, the browser, PDF viewers).
  Future<String?> attachmentLink(String appointmentId, String fileId) async {
    try {
      final res = await api.post('/appointments/$appointmentId/files/$fileId/link') as Map<String, dynamic>;
      return '$apiBase${res['url']}';
    } catch (e) {
      showToast(describeError(e));
      return null;
    }
  }

  Future<bool> cancelAppointment(String id) async {
    try {
      final updated = await _appointments.cancel(id);
      if (trackedAppointmentId == id) trackedAppointment = updated;
      await loadBookings();
      return true;
    } catch (e) {
      showToast(describeError(e));
      return false;
    }
  }

  // ----- chat -----
  final List<ChatMessage> chatMessages = [];
  bool chatLoading = false;

  /// Who the open chat is with. Patients chat with the selected therapist;
  /// therapists open a chat from a visit (see [openChat]).
  ChatPartner? chatPartner;
  bool chatPartnerOnline = false;

  void openChat(ChatPartner partner) {
    if (chatPartner?.id != partner.id) chatMessages.clear();
    chatPartner = partner;
    chatPartnerOnline = false;
    notifyListeners();
  }

  /// Leaving the chat screen: new messages from this person now show as a
  /// toast instead of landing silently in a closed thread.
  void closeChat() {
    chatPartner = null;
  }

  /// Loads the thread with [otherUserId] (the therapist when called by a
  /// patient, or the patient when called by a therapist).
  Future<void> loadChatThread(String otherUserId, {bool quiet = false}) async {
    if (userId == null) return;
    if (!quiet) {
      chatLoading = true;
      notifyListeners();
    }
    try {
      final messages = await _chat.getThread(otherUserId, userId!);
      chatMessages
        ..clear()
        ..addAll(messages);
      if (messages.any((m) => !m.fromPatient && m.readAt == null)) _markChatRead(otherUserId);
    } catch (_) {
      // Leave whatever was there; caller can retry.
    } finally {
      chatLoading = false;
      notifyListeners();
    }
  }

  Future<void> loadChatPresence(String otherUserId) async {
    final online = await _chat.presence(otherUserId);
    if (chatPartner?.id == otherUserId && online != chatPartnerOnline) {
      chatPartnerOnline = online;
      notifyListeners();
    }
  }

  /// Returns false (with a toast) when the message couldn't be sent, so the
  /// screen can keep the typed text.
  Future<bool> sendChatMessage(String otherUserId, String text) async {
    if (text.trim().isEmpty || userId == null) return false;
    try {
      final message = await _chat.sendMessage(otherUserId, text, userId!);
      _addChatMessage(message);
      return true;
    } catch (e) {
      showToast(describeError(e));
      return false;
    }
  }

  /// Sends a photo or PDF picked by the user. Returns false (with a toast)
  /// when it couldn't be sent.
  Future<bool> sendChatFile(String otherUserId, {required List<int> bytes, required String name}) async {
    if (userId == null) return false;
    final ext = name.split('.').last.toLowerCase();
    final mime = switch (ext) {
      'pdf' => 'application/pdf',
      'png' => 'image/png',
      'webp' => 'image/webp',
      'heic' => 'image/heic',
      _ => 'image/jpeg',
    };
    try {
      final message = await _chat.sendFile(otherUserId, bytes: bytes, filename: name, mimeType: mime, currentUserId: userId!);
      _addChatMessage(message);
      return true;
    } catch (e) {
      showToast(describeError(e));
      return false;
    }
  }

  /// A full URL that opens a chat attachment for 10 minutes.
  Future<String?> chatAttachmentLink(String attachmentId) async {
    try {
      return '$apiBase${await _chat.attachmentLink(attachmentId)}';
    } catch (e) {
      showToast(describeError(e));
      return null;
    }
  }

  void _markChatRead(String otherUserId) {
    // Best-effort: the sender just won't see "Read" yet.
    _chat.markRead(otherUserId).catchError((_) {});
  }

  /// The other party opened the thread: my messages to them are now read.
  void _onChatRead(Map<String, dynamic> event) {
    final me = userId;
    final partner = chatPartner;
    if (me == null || partner == null || event['readerId'] != partner.id) return;
    final readAt = DateTime.tryParse(event['readAt'] as String? ?? '')?.toLocal() ?? DateTime.now();
    var changed = false;
    for (var i = 0; i < chatMessages.length; i++) {
      final m = chatMessages[i];
      if (m.fromPatient && m.readAt == null) {
        chatMessages[i] = m.copyWith(readAt: readAt);
        changed = true;
      }
    }
    if (changed) notifyListeners();
  }

  void _addChatMessage(ChatMessage message) {
    // The socket echoes our own sends too; keep one copy.
    if (chatMessages.any((m) => m.key == message.key)) return;
    chatMessages.add(message);
    notifyListeners();
  }

  void _onChatEvent(Map<String, dynamic> event) {
    final me = userId;
    if (me == null) return;
    final otherId = event['patientId'] == me ? event['therapistId'] : event['patientId'];
    if (chatPartner != null && otherId == chatPartner!.id) {
      _addChatMessage(ChatMessage.fromJson(event, me));
      chatPartnerOnline = true;
      // The thread is open, so their new message is seen right away.
      if (event['senderId'] != me) _markChatRead(otherId as String);
    } else if (event['senderId'] != me) {
      final sender = (event['sender'] as Map?)?['name'] as String? ?? '';
      final attachment = event['attachment'];
      var text = event['text'] as String? ?? '';
      if (text.isEmpty && attachment is Map) text = '${isArabic ? 'مرفق' : 'Attachment'}: ${attachment['name'] ?? ''}';
      showToast(sender.isEmpty ? text : '$sender: $text');
    }
  }

  // ----- support chat (patient/therapist <-> admin team) -----
  SupportThread? supportThread;
  bool supportLoading = false;

  /// Loads the caller's thread. Null [supportThread] after this means they
  /// have never started one.
  Future<void> loadSupportThread({bool quiet = false}) async {
    if (userId == null) return;
    if (!quiet) {
      supportLoading = true;
      notifyListeners();
    }
    try {
      supportThread = await _support.myThread();
    } catch (_) {
      // Leave whatever was there; caller can retry.
    } finally {
      supportLoading = false;
      notifyListeners();
    }
  }

  /// Starts a fresh conversation. Only meaningful when there is none open
  /// yet (no thread, or the last one was closed).
  Future<bool> startSupportThread() async {
    try {
      supportThread = await _support.startThread();
      notifyListeners();
      return true;
    } catch (e) {
      showToast(describeError(e));
      return false;
    }
  }

  /// Returns false (with a toast) when the message couldn't be sent — e.g.
  /// the 3-message limit while waiting for an admin to accept.
  Future<bool> sendSupportMessage(String text) async {
    final thread = supportThread;
    if (text.trim().isEmpty || thread == null) return false;
    try {
      await _support.sendMessage(thread.id, text);
      await loadSupportThread(quiet: true);
      return true;
    } catch (e) {
      showToast(describeError(e));
      return false;
    }
  }

  // ----- exercise program (patient) -----
  Set<String> exercisesDoneToday = {};

  /// "Logged today" is derived, not stored: the day counts as logged once at
  /// least one exercise is ticked. The backend keeps a per-exercise row per
  /// day (PatientExerciseLog), not a separate day-level flag.
  bool get dayLogged => exercisesDoneToday.isNotEmpty;

  Future<void> toggleExercise(String id) async {
    final wasDone = exercisesDoneToday.contains(id);
    // Optimistic flip, reconciled with the server's authoritative set below.
    if (wasDone) {
      exercisesDoneToday.remove(id);
    } else {
      exercisesDoneToday.add(id);
    }
    notifyListeners();
    try {
      exercisesDoneToday = await _exercisesRepo.toggleLog(id, !wasDone);
    } catch (e) {
      if (wasDone) {
        exercisesDoneToday.add(id);
      } else {
        exercisesDoneToday.remove(id);
      }
      showToast(describeError(e));
    }
    notifyListeners();
  }

  List<Exercise> exercisesCatalog = [];
  bool exercisesLoading = false;

  /// The visit whose home plan is current: the latest completed booking the
  /// therapist attached exercises to. Null when there is no plan yet.
  Booking? get homePlanVisit {
    for (final b in pastBookings) {
      if (b.stage == VisitStage.completed && homePlanIdsOf(b).isNotEmpty) return b;
    }
    return null;
  }

  /// The therapist's dose for each exercise of [b]'s plan (only those set).
  static Map<String, Dose> homePlanDosesOf(Booking b) => {
        for (final i in (b.raw['homePlanItems'] as List<dynamic>? ?? const []).cast<Map<String, dynamic>>())
          if (!Dose.fromJson(i).isEmpty) i['exerciseId'] as String: Dose.fromJson(i),
      };

  static List<String> homePlanIdsOf(Booking b) => [
        for (final i in (b.raw['homePlanItems'] as List<dynamic>? ?? const []).cast<Map<String, dynamic>>())
          if (i['selected'] != false) i['exerciseId'] as String,
      ];

  /// The exercises of the current home plan, in the therapist's order.
  List<Exercise> get homePlanExercisesForPatient {
    final visit = homePlanVisit;
    if (visit == null) return const [];
    final byId = {for (final e in exercisesCatalog) e.id: e};
    final doses = homePlanDosesOf(visit);
    return [
      for (final id in homePlanIdsOf(visit))
        if (byId[id] case final e?) doses[id] == null ? e : e.withDose(doses[id]!),
    ];
  }

  /// Whether anything was ticked on each of the last 7 days, oldest first
  /// (index 6 is today).
  List<bool> weekLog = List.filled(7, false);

  static const _loggedDayKey = 'homePlanLoggedDay';
  String? _loggedDay;

  static String _dayKey(DateTime d) => '${d.year}-${d.month}-${d.day}';

  /// The patient pressed "Log today's progress"; holds until local midnight.
  bool get loggedToday => _loggedDay == _dayKey(DateTime.now());

  Future<void> setLoggedToday(bool logged) async {
    _loggedDay = logged ? _dayKey(DateTime.now()) : null;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    if (logged) {
      await prefs.setString(_loggedDayKey, _loggedDay!);
    } else {
      await prefs.remove(_loggedDayKey);
    }
  }

  /// Loads the exercise catalog, today's ticks, the past week's log and the
  /// visit the plan came from, so the plan screen renders in one pass.
  Future<void> loadExerciseProgram({String kind = 'HOME_PLAN'}) async {
    exercisesLoading = true;
    notifyListeners();
    try {
      final prefs = await SharedPreferences.getInstance();
      _loggedDay = prefs.getString(_loggedDayKey);
      final now = DateTime.now();
      String iso(DateTime d) => '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';
      final days = [for (var i = 6; i >= 0; i--) DateTime(now.year, now.month, now.day - i)];
      final results = await Future.wait([
        _exercisesRepo.list(kind: kind),
        _exercisesRepo.dayLog(),
        for (final d in days.take(6)) _exercisesRepo.dayLog(date: iso(d)),
      ]);
      exercisesCatalog = results[0] as List<Exercise>;
      exercisesDoneToday = results[1] as Set<String>;
      weekLog = [for (var i = 0; i < 6; i++) (results[2 + i] as Set<String>).isNotEmpty, exercisesDoneToday.isNotEmpty];
      if (pastBookings.isEmpty) await loadBookings();
    } catch (_) {
      // Keep whatever was loaded before.
    } finally {
      exercisesLoading = false;
      notifyListeners();
    }
  }

  // ----- notifications -----
  List<AppNotification> notifications = [];
  bool notificationsLoading = false;

  Future<void> loadNotifications() async {
    notificationsLoading = true;
    notifyListeners();
    try {
      notifications = await _notificationsRepo.list();
    } catch (_) {
      // Keep whatever was loaded before.
    } finally {
      notificationsLoading = false;
      notifyListeners();
    }
  }

  int get unreadNotificationCount =>
      notifications.where((n) => !n.isRead).length;

  Future<void> markAllNotificationsRead() async {
    final previous = notifications;
    notifications = [for (final n in notifications) n.copyWith(isRead: true)];
    notifyListeners();
    try {
      await _notificationsRepo.markAllRead();
    } catch (_) {
      notifications = previous;
      notifyListeners();
    }
  }

  Future<void> markNotificationRead(String id) async {
    final previous = notifications;
    notifications = [
      for (final n in notifications)
        if (n.id == id) n.copyWith(isRead: true) else n,
    ];
    notifyListeners();
    try {
      await _notificationsRepo.markRead(id);
    } catch (_) {
      notifications = previous;
      notifyListeners();
    }
  }

  // ----- push notifications (Firebase Cloud Messaging) -----

  /// Set as soon as Firebase hands us a token, even if we're signed out yet
  /// (a cold start races bootstrap() and the first token). Registered with
  /// the backend once we know who's signed in — see _registerPushToken.
  String? _pendingPushToken;

  /// A tap on a push notification received before the router/screens exist
  /// yet (cold start): replayed once the app is ready to navigate.
  Map<String, dynamic>? pendingPushTap;

  void _onPushToken(String token) {
    _pendingPushToken = token;
    if (userId != null) _registerPushToken(token);
  }

  void _registerPushToken(String token) {
    _push.registerDevice(token).catchError((_) {
      // Best-effort — push just won't reach this device until the next
      // token refresh or app start retries.
    });
  }

  void _onPushTapped(Map<String, dynamic> data) {
    if (userId == null) {
      pendingPushTap = data;
    } else {
      _handlePushTap(data);
    }
  }

  /// Every push we send today is a "you have a message" notice (chat or
  /// support) — the notifications screen is the one place that makes sense
  /// of either without the app having to guess which. Kept as a separate
  /// method (rather than inlining) so a future push kind with its own
  /// destination has somewhere to branch.
  void _handlePushTap(Map<String, dynamic> data) {
    openNotificationsOnNextFrame = true;
    notifyListeners();
  }

  /// Consumed by the router/shell once, right after a cold-start tap on a
  /// push notification, to navigate to the notifications screen.
  bool openNotificationsOnNextFrame = false;

  /// Called once the router exists (from main.dart) to replay a tap that
  /// arrived before the app could navigate anywhere.
  void consumePendingPushTap() {
    final data = pendingPushTap;
    pendingPushTap = null;
    if (data != null) _handlePushTap(data);
  }

  // ----- family -----
  String selectedFamilyMemberId = 'self';
  void selectFamilyMember(String id) {
    selectedFamilyMemberId = id;
    notifyListeners();
  }

  List<FamilyMember> familyMembers = [];
  bool familyLoading = false;

  Future<void> loadFamilyMembers() async {
    familyLoading = true;
    notifyListeners();
    try {
      familyMembers = await _patients.listFamilyMembers();
      if (selectedFamilyMemberId != 'self' &&
          !familyMembers.any((f) => f.id == selectedFamilyMemberId)) {
        selectedFamilyMemberId = 'self';
      }
    } catch (_) {
      // Keep whatever was loaded before.
    } finally {
      familyLoading = false;
      notifyListeners();
    }
  }

  /// Saves a family member. [relationEn] defaults to [relation] when the
  /// relation was typed rather than picked.
  Future<bool> addFamilyMember({required String name, required String relation, String? relationEn, required int age}) async {
    try {
      final member = await _patients.createFamilyMember(
        nameAr: name.trim(),
        nameEn: name.trim(),
        relationAr: relation.trim(),
        relationEn: (relationEn ?? relation).trim(),
        age: age,
        initials: initialsOf(name),
      );
      familyMembers = [...familyMembers, member];
      notifyListeners();
      return true;
    } catch (e) {
      showToast(describeError(e));
      return false;
    }
  }

  Future<void> deleteFamilyMember(String id) async {
    try {
      await _patients.deleteFamilyMember(id);
      familyMembers = familyMembers.where((f) => f.id != id).toList();
      if (selectedFamilyMemberId == id) selectedFamilyMemberId = 'self';
      notifyListeners();
    } catch (e) {
      showToast(describeError(e));
    }
  }

  // ----- addresses -----
  List<Address> addresses = [];
  bool addressesLoaded = false;

  String _defaultAddressId() {
    if (addresses.isEmpty) return '';
    return addresses.firstWhere((a) => a.isDefault, orElse: () => addresses.first).id;
  }

  Address? get defaultAddress =>
      addresses.isEmpty ? null : addresses.firstWhere((a) => a.isDefault, orElse: () => addresses.first);

  Future<void> loadAddresses() async {
    try {
      addresses = await _patients.listAddresses();
      addressesLoaded = true;
      if (!addresses.any((a) => a.id == bookingAddressId)) bookingAddressId = _defaultAddressId();
      notifyListeners();
    } catch (_) {
      // Non-fatal.
    }
  }

  Future<void> deleteAddress(String id) async {
    try {
      await _patients.deleteAddress(id);
      addresses = addresses.where((a) => a.id != id).toList();
      if (bookingAddressId == id) bookingAddressId = _defaultAddressId();
      notifyListeners();
    } catch (e) {
      showToast(describeError(e));
    }
  }

  /// Saves a new address (the same text for both locales — the patient
  /// types it once) and selects it for the booking in progress.
  Future<bool> addAddress({required String title, required String detail, double? lat, double? lng}) async {
    try {
      final address = await _patients.createAddress(
        titleAr: title.trim(),
        titleEn: title.trim(),
        detailAr: detail.trim(),
        detailEn: detail.trim(),
        lat: lat,
        lng: lng,
        isDefault: addresses.isEmpty,
      );
      addresses = [...addresses, address];
      bookingAddressId = address.id;
      notifyListeners();
      return true;
    } catch (e) {
      showToast(describeError(e));
      return false;
    }
  }

  // ----- auth (mock phone digits, pre-verification UI state) -----
  String phoneDigits = '';
  void setPhoneDigits(String digits) {
    phoneDigits = digits;
    notifyListeners();
  }

  // ===========================================================================
  // Provider (therapist) side state, merged in from khutwa_provider's
  // hand-rolled AppState, now wired to the live backend.
  // ===========================================================================

  bool avail = true;
  bool autoAccept = false;

  /// Set while an admin has suspended this therapist: hidden from patients
  /// and no new requests, though booked visits and earnings still work.
  DateTime? suspendedAt;
  String? suspendReason;

  /// The signed-in therapist's own public profile (name, specialty, rating,
  /// session count) for the header and "me" tab.
  model.Provider? myProfile;
  bool myVerified = false;

  /// Raw profile JSON, for the "me" tab's hours/area/licence/bank rows.
  Map<String, dynamic>? myProfileRaw;

  List<int> pendingRequestKeys = [];
  List<VisitRequest> pendingRequests = [];

  List<Visit> _todayVisits = [];
  List<Visit> get todayVisits => _todayVisits;
  bool todayLoading = false;
  bool todayLoaded = false;

  /// Everything the therapist "today" tab needs: own profile/toggles, the
  /// day's visits and pending requests, the exercise catalogs used by the
  /// session and wrap-up screens, and notifications for the bell badge.
  Future<void> loadTherapistHome() async {
    await Future.wait([
      loadConfig(),
      loadTherapistToday(),
      loadMyProfile(),
      loadTherapistExercises(),
      loadNotifications(),
    ]);
  }

  Future<void> loadMyProfile() async {
    if (userId == null) return;
    try {
      final json = await _therapists.me();
      myProfile = model.Provider.fromJson(json);
      myProfileRaw = json;
      avail = json['isAvailable'] as bool? ?? avail;
      autoAccept = json['autoAcceptRequests'] as bool? ?? autoAccept;
      suspendedAt = DateTime.tryParse(json['suspendedAt'] as String? ?? '');
      suspendReason = json['suspendReason'] as String?;
      myVerified = json['verificationStage'] == 'APPROVED';
      therapistStage = json['verificationStage'] as String? ?? therapistStage;
      notifyListeners();
    } catch (_) {
      // Non-fatal — header falls back to the account name.
    }
  }

  /// Loads the therapist's "today" schedule: splits the backend's combined
  /// today+pending list into [pendingRequests] (status PENDING) and
  /// [_todayVisits] (everything else scheduled for today, minus declined/
  /// cancelled rows which have nothing left to act on).
  Future<void> loadTherapistToday() async {
    todayLoading = true;
    notifyListeners();
    try {
      final json = await _appointments.therapistToday();
      final pending = <VisitRequest>[];
      final visits = <Visit>[];
      var reqKey = 0;
      var visitKey = 0;
      for (final raw in json) {
        final map = raw as Map<String, dynamic>;
        final status = map['status'];
        if (status == 'PENDING') {
          pending.add(VisitRequest.fromJson(map, key: reqKey++));
        } else if (status != 'DECLINED' && status != 'CANCELLED') {
          visits.add(Visit.fromJson(map, key: visitKey++));
        }
      }
      final openId = currentVisit.appointmentId;
      pendingRequests = pending;
      pendingRequestKeys = [for (var i = 0; i < pending.length; i++) i];
      _todayVisits = visits;
      // Keep the open visit pointing at the same appointment after a reload
      // reorders or shrinks the list.
      if (openId.isNotEmpty) {
        final idx = visits.indexWhere((v) => v.appointmentId == openId);
        if (idx >= 0) visitIdx = idx;
      }
      todayLoaded = true;
    } catch (_) {
      // Keep whatever was loaded before.
    } finally {
      todayLoading = false;
      notifyListeners();
    }
  }

  // ----- exercise catalogs (session protocol + home plan) -----
  List<Exercise> protocolExercises = [];
  List<Exercise> homePlanExercises = [];

  Future<void> loadTherapistExercises() async {
    if (protocolExercises.isNotEmpty && homePlanExercises.isNotEmpty) return;
    try {
      final results = await Future.wait([
        _exercisesRepo.list(kind: 'PROTOCOL'),
        _exercisesRepo.list(kind: 'HOME_PLAN'),
      ]);
      protocolExercises = results[0];
      homePlanExercises = results[1];
      notifyListeners();
    } catch (_) {
      // Session/wrap-up screens show an empty checklist.
    }
  }

  // ----- week agenda (schedule tab) -----
  /// Weeks from the current one shown in the schedule (0 = this week).
  int weekOffset = 0;

  /// Local midnight of the Saturday that starts the shown week (weeks run
  /// Saturday to Friday in Jordan).
  DateTime get weekStart {
    final now = DateTime.now();
    final back = (now.weekday - DateTime.saturday) % 7;
    return DateTime(now.year, now.month, now.day - back + 7 * weekOffset);
  }

  /// Moves the schedule a week back or forward; the current week selects
  /// today, others their first day.
  Future<void> shiftWeek(int delta) async {
    weekOffset += delta;
    selectedDay = weekOffset == 0 ? DateTime.now().difference(weekStart).inDays : 0;
    weekVisits = {};
    weekBlocks = {};
    notifyListeners();
    await loadWeekAgenda();
  }

  static const weekLength = 7;

  /// Visits per day offset from [weekStart] (0 = today).
  Map<int, List<Visit>> weekVisits = {};

  /// The therapist's blocked periods per day offset (id, start, end).
  Map<int, List<(String, DateTime, DateTime)>> weekBlocks = {};
  bool weekLoading = false;

  Future<bool> addBlock(DateTime start, DateTime end) async {
    try {
      await _therapists.addBlock(start, end);
      await loadWeekAgenda();
      return true;
    } catch (e) {
      showToast(describeError(e));
      return false;
    }
  }

  Future<void> removeBlock(String id) async {
    try {
      await _therapists.removeBlock(id);
      await loadWeekAgenda();
    } catch (e) {
      showToast(describeError(e));
    }
  }

  Future<void> loadWeekAgenda() async {
    weekLoading = true;
    notifyListeners();
    try {
      final start = weekStart;
      final end = DateTime(start.year, start.month, start.day + weekLength);
      final json = await _appointments.therapistAgenda(start, end);
      final byDay = <int, List<Visit>>{};
      var key = 0;
      for (final raw in json) {
        final v = Visit.fromJson(raw as Map<String, dynamic>, key: key++);
        final at = v.scheduledAt;
        if (at == null) continue;
        final offset = DateTime(at.year, at.month, at.day).difference(start).inDays;
        if (offset < 0 || offset >= weekLength) continue;
        byDay.putIfAbsent(offset, () => []).add(v);
      }
      weekVisits = byDay;
      final blocksByDay = <int, List<(String, DateTime, DateTime)>>{};
      for (final b in await _therapists.blocks(start, end)) {
        // A block spanning days shows on each day it touches.
        for (var d = 0; d < weekLength; d++) {
          final dayStart = DateTime(start.year, start.month, start.day + d);
          final dayEnd = DateTime(start.year, start.month, start.day + d + 1);
          if (b.$2.isBefore(dayEnd) && b.$3.isAfter(dayStart)) blocksByDay.putIfAbsent(d, () => []).add(b);
        }
      }
      weekBlocks = blocksByDay;
    } catch (_) {
      // Keep whatever was loaded before.
    } finally {
      weekLoading = false;
      notifyListeners();
    }
  }

  int visitIdx = 0;

  /// Mirrors the backend status: true once arrival has been recorded, so a
  /// reopened visit resumes at "start session" instead of re-sending
  /// "arrived" (which the server would reject).
  bool visitStarted = false;

  Visit get currentVisit =>
      visitIdx < _todayVisits.length ? _todayVisits[visitIdx] : _fallbackVisit;

  static const _fallbackVisit = Visit(
    key: -1,
    initialsAr: '',
    initialsEn: '',
    nameAr: '',
    nameEn: '',
    conditionAr: '',
    conditionEn: '',
    areaAr: '',
    areaEn: '',
    addressAr: '',
    addressEn: '',
    noteAr: '',
    noteEn: '',
    timeAr: '',
    timeEn: '',
    durAr: '',
    durEn: '',
    status: VisitStatus.next,
    fee: 0,
    paidCash: true,
    durationMinutes: 60,
  );

  int secs = 0;
  Timer? _sessionTimer;
  List<int> doneExerciseIdx = [];
  int pain = 0;
  String sessionNote = '';

  List<int> planSelected = [];

  /// The day selected in the schedule, as an offset from [weekStart].
  int selectedDay = (DateTime.now().weekday - DateTime.saturday) % 7;

  String? toast;
  Timer? _toastTimer;

  Future<void> toggleAvailability() async {
    final previous = avail;
    avail = !avail;
    notifyListeners();
    try {
      await _therapists.updateSelf(isAvailable: avail);
    } catch (e) {
      avail = previous;
      notifyListeners();
      showToast(describeError(e));
    }
  }

  Future<void> toggleAutoAccept() async {
    final previous = autoAccept;
    autoAccept = !autoAccept;
    notifyListeners();
    try {
      await _therapists.updateSelf(autoAcceptRequests: autoAccept);
    } catch (e) {
      autoAccept = previous;
      notifyListeners();
      showToast(describeError(e));
    }
  }

  VisitRequest? _requestByKey(int key) {
    for (final r in pendingRequests) {
      if (r.key == key) return r;
    }
    return null;
  }

  /// Accepts or declines a pending request. Returns whether the server
  /// accepted the change; the list is reloaded either way so a request that
  /// expired or was taken meanwhile disappears.
  Future<bool> acceptRequest(int key) => _respondToRequest(key, accept: true);

  Future<bool> declineRequest(int key) => _respondToRequest(key, accept: false);

  Future<bool> _respondToRequest(int key, {required bool accept}) async {
    final request = _requestByKey(key);
    if (request == null || request.appointmentId.isEmpty) return false;
    pendingRequestKeys = pendingRequestKeys.where((k) => k != key).toList();
    notifyListeners();
    var ok = false;
    try {
      if (accept) {
        await _appointments.accept(request.appointmentId);
      } else {
        await _appointments.decline(request.appointmentId);
      }
      ok = true;
    } catch (e) {
      showToast(describeError(e));
    }
    await loadTherapistToday();
    return ok;
  }

  /// Appointment the local session state (timer, checks, pain, note)
  /// belongs to — switching to another visit resets and reseeds it.
  String? _sessionAppointmentId;

  void openVisit(int idx) {
    visitIdx = idx;
    if (_sessionAppointmentId != currentVisit.appointmentId) {
      stopSessionTimer();
      resetSessionForNextVisit();
      _sessionAppointmentId = currentVisit.appointmentId;
      _restoreSessionProgress();
    }
    visitStarted = currentVisit.hasArrived;
    notifyListeners();
    _resumeSharingIfEnRoute();
  }

  /// Seeds the local session state from what the server already has, so an
  /// in-progress session survives leaving the screen or restarting the app.
  void _restoreSessionProgress() {
    final v = currentVisit;
    if (!v.inSession) return;
    secs = v.elapsedSeconds;
    doneExerciseIdx = [
      for (var i = 0; i < protocolExercises.length; i++)
        if (v.doneExerciseIds.contains(protocolExercises[i].id)) i,
    ];
    pain = (v.painScore ?? 0).clamp(0, 10);
    sessionNote = v.sessionNote;
  }

  // ----- live location while on the way to a visit -----
  StreamSubscription<Position>? _locationSub;
  String? _sharingFor;
  DateTime _lastLocationSent = DateTime.fromMillisecondsSinceEpoch(0);

  /// Minimum gap between location posts — the patient's track screen
  /// polls on a similar cadence, so faster posts would be wasted.
  static const _locationInterval = Duration(seconds: 10);

  bool get sharingLocation => _locationSub != null;

  /// Marks the current visit EN_ROUTE and starts sharing the device's
  /// position with the patient until arrival. Returns false (with a toast)
  /// if the server refused; location permission problems don't block
  /// setting out, the patient just won't see a moving pin.
  Future<bool> setOut() async {
    final id = currentVisit.appointmentId;
    if (id.isEmpty) return false;
    try {
      await _appointments.markEnRoute(id);
    } catch (e) {
      showToast(describeError(e));
      return false;
    }
    await loadTherapistToday();
    final loc = await currentLocation();
    if (loc.point == null) {
      showToast(describeLocationProblem(loc.problem!, isArabic));
      return true;
    }
    _startSharing(id, loc.point!);
    return true;
  }

  void _startSharing(String appointmentId, LatLng first) {
    _stopSharing();
    _sharingFor = appointmentId;
    _sendLocation(appointmentId, first.latitude, first.longitude, force: true);
    _locationSub = Geolocator.getPositionStream(
      locationSettings: const LocationSettings(accuracy: LocationAccuracy.high, distanceFilter: 25),
    ).listen(
      (p) => _sendLocation(appointmentId, p.latitude, p.longitude),
      onError: (_) => _stopSharing(),
    );
    notifyListeners();
  }

  Future<void> _sendLocation(String appointmentId, double lat, double lng, {bool force = false}) async {
    final now = DateTime.now();
    if (!force && now.difference(_lastLocationSent) < _locationInterval) return;
    _lastLocationSent = now;
    try {
      await _appointments.reportLocation(appointmentId, lat, lng);
    } catch (_) {
      // The server refuses once the visit is no longer EN_ROUTE (arrived,
      // cancelled) — there's nothing left to share.
      _stopSharing();
    }
  }

  void _stopSharing() {
    _locationSub?.cancel();
    _locationSub = null;
    _sharingFor = null;
    notifyListeners();
  }

  /// Resumes sharing if the app restarted while a visit was EN_ROUTE.
  Future<void> _resumeSharingIfEnRoute() async {
    final v = currentVisit;
    if (!v.isEnRoute || _sharingFor == v.appointmentId) return;
    final loc = await currentLocation();
    if (loc.point != null) _startSharing(v.appointmentId, loc.point!);
  }

  /// Sets the therapist's session fee (JOD) for bookings made from now on.
  Future<bool> setMyPrice(int price) async {
    try {
      await _therapists.updateSelf(price: price);
      await loadMyProfile();
      return true;
    } catch (e) {
      showToast(describeError(e));
      return false;
    }
  }

  /// Saves the therapist's current position as their service base.
  Future<bool> setServiceLocationHere() async {
    final loc = await currentLocation();
    if (loc.point == null) {
      showToast(describeLocationProblem(loc.problem!, isArabic));
      return false;
    }
    try {
      await _therapists.updateSelf(lat: loc.point!.latitude, lng: loc.point!.longitude);
      await loadMyProfile();
      return true;
    } catch (e) {
      showToast(describeError(e));
      return false;
    }
  }

  Future<bool> markArrived() async {
    final id = currentVisit.appointmentId;
    if (id.isEmpty) return false;
    try {
      await _appointments.markArrived(id);
      _stopSharing();
      visitStarted = true;
      notifyListeners();
      await loadTherapistToday();
      return true;
    } catch (e) {
      showToast(describeError(e));
      return false;
    }
  }

  /// Tells the backend the session has begun (unless it already has — a
  /// reopened in-progress visit), then starts the local second counter.
  /// Timer ticks stay purely local (a PATCH per second would be wasteful) —
  /// elapsed seconds are pushed on each meaningful checkpoint instead:
  /// exercise toggle, pain score change, note edit (debounced), and wrap-up.
  Future<bool> startSessionTimer() async {
    final id = currentVisit.appointmentId;
    if (id.isEmpty) return false;
    if (!currentVisit.inSession) {
      try {
        await _appointments.startSession(id);
        await loadTherapistToday();
      } catch (e) {
        showToast(describeError(e));
        return false;
      }
    }
    _sessionTimer?.cancel();
    _sessionTimer = Timer.periodic(const Duration(seconds: 1), (_) {
      secs++;
      notifyListeners();
    });
    return true;
  }

  void stopSessionTimer() {
    _sessionTimer?.cancel();
    _sessionTimer = null;
  }

  Future<void> _pushSessionUpdate({
    List<Map<String, dynamic>>? exerciseChecks,
    int? painScore,
    String? sessionNoteAr,
    String? sessionNoteEn,
  }) async {
    final id = currentVisit.appointmentId;
    if (id.isEmpty) return;
    try {
      await _appointments.updateSession(
        id,
        exerciseChecks: exerciseChecks,
        painScore: painScore,
        sessionNoteAr: sessionNoteAr,
        sessionNoteEn: sessionNoteEn,
        elapsedSeconds: secs,
      );
    } catch (_) {
      // Best-effort — local UI state is already updated by the caller.
    }
  }

  Future<void> toggleExerciseDone(int i) async {
    if (i >= protocolExercises.length) return;
    if (doneExerciseIdx.contains(i)) {
      doneExerciseIdx = doneExerciseIdx.where((x) => x != i).toList();
    } else {
      doneExerciseIdx = [...doneExerciseIdx, i];
    }
    notifyListeners();
    await _pushSessionUpdate(
      exerciseChecks: [
        {'exerciseId': protocolExercises[i].id, 'done': doneExerciseIdx.contains(i)},
      ],
    );
  }

  /// The pain score after the session, 0–10.
  Future<void> setPain(int score) async {
    pain = score;
    notifyListeners();
    await _pushSessionUpdate(painScore: score);
  }

  Timer? _noteDebounce;
  void setSessionNote(String v) {
    sessionNote = v;
    _noteDebounce?.cancel();
    _noteDebounce = Timer(const Duration(milliseconds: 800), () {
      _pushSessionUpdate(sessionNoteAr: v, sessionNoteEn: v);
    });
  }

  /// Doses the therapist changed in the plan picker, by exercise id.
  Map<String, Dose> planDoses = {};

  /// Sets the dose for plan exercise [i] and selects it.
  void setPlanDose(int i, Dose dose) {
    if (i >= homePlanExercises.length) return;
    planDoses = {...planDoses, homePlanExercises[i].id: dose};
    if (!planSelected.contains(i)) planSelected = [...planSelected, i];
    notifyListeners();
  }

  /// The dose plan exercise [i] will be sent with: the edited one, or the library default.
  Exercise planExercise(int i) {
    final e = homePlanExercises[i];
    final d = planDoses[e.id];
    return d == null ? e : e.withDose(d);
  }

  void togglePlanItem(int i) {
    if (planSelected.contains(i)) {
      planSelected = planSelected.where((x) => x != i).toList();
    } else {
      planSelected = [...planSelected, i];
    }
    notifyListeners();
  }

  bool wrapUpSubmitting = false;

  /// Flushes the final elapsed time, submits the wrap-up (selected home-plan
  /// exercises + collection method) and marks the appointment DONE, which
  /// also records the commission the therapist owes Khutwa.
  Future<bool> submitWrapUp() async {
    final id = currentVisit.appointmentId;
    if (id.isEmpty) return false;
    wrapUpSubmitting = true;
    notifyListeners();
    try {
      _noteDebounce?.cancel();
      await _pushSessionUpdate(sessionNoteAr: sessionNote, sessionNoteEn: sessionNote);
      await _appointments.wrapUp(
        id,
        homePlanSelected: [
          for (final i in planSelected)
            if (i < homePlanExercises.length) homePlanExercises[i].id,
        ],
        homePlanDoses: [
          for (final i in planSelected)
            if (i < homePlanExercises.length && planDoses[homePlanExercises[i].id] != null)
              {'exerciseId': homePlanExercises[i].id, ...planDoses[homePlanExercises[i].id]!.toJson()},
        ],
        // Cash only for now: the therapist collects the fee in person.
        paymentCollection: 'CASH',
      );
      stopSessionTimer();
      resetSessionForNextVisit();
      _sessionAppointmentId = null;
      await loadTherapistToday();
      return true;
    } catch (e) {
      showToast(describeError(e));
      return false;
    } finally {
      wrapUpSubmitting = false;
      notifyListeners();
    }
  }

  void resetSessionForNextVisit() {
    visitStarted = false;
    secs = 0;
    doneExerciseIdx = [];
    pain = 0;
    sessionNote = '';
    planSelected = [];
    planDoses = {};
  }

  void setDay(int i) {
    selectedDay = i;
    notifyListeners();
  }

  // ----- therapist application to join -----

  /// See [TherapistsRepository.application]; null until first loaded.
  Map<String, dynamic>? application;
  bool applicationLoading = false;

  void _applyApplication(Map<String, dynamic> json) {
    application = json;
    therapistStage = json['stage'] as String? ?? therapistStage;
    myVerified = therapistApproved;
  }

  Future<void> loadApplication() async {
    applicationLoading = true;
    notifyListeners();
    try {
      _applyApplication(await _therapists.application());
    } catch (e) {
      showToast(describeError(e));
    } finally {
      applicationLoading = false;
      notifyListeners();
    }
  }

  /// Saves the professional details; returns false (with a toast) on failure.
  Future<bool> saveApplication(Map<String, dynamic> details) async {
    try {
      _applyApplication(await _therapists.saveApplication(details));
      userName = details['name'] as String? ?? userName;
      notifyListeners();
      return true;
    } catch (e) {
      showToast(describeError(e));
      return false;
    }
  }

  Future<bool> submitApplication() async {
    try {
      _applyApplication(await _therapists.submitApplication());
      notifyListeners();
      return true;
    } catch (e) {
      showToast(describeError(e));
      return false;
    }
  }

  // ----- the therapist's profile photo -----

  /// `{ photoUpdatedAt, pendingAt, rejectNote, rejectedAt }`; null until loaded.
  Map<String, dynamic>? photoStatus;

  /// The published photo; null when there is none yet.
  String? get myPhotoUrl => therapistPhotoUrl(userId, photoStatus?['photoUpdatedAt']);
  bool get photoPending => photoStatus?['pendingAt'] != null;
  String? get photoRejectNote => photoStatus?['rejectNote'] as String?;

  /// The waiting upload, which only its owner may fetch — pair with
  /// [authHeaders]. The pending time in the URL refreshes it after a re-upload.
  String get pendingPhotoUrl => '$apiBase/api/therapists/me/photo/pending?t=${photoStatus?['pendingAt']}';
  Map<String, String> get authHeaders => {if (api.accessToken != null) 'Authorization': 'Bearer ${api.accessToken}'};

  Future<void> loadPhotoStatus() async {
    try {
      photoStatus = await _therapists.photoStatus();
      notifyListeners();
    } catch (_) {}
  }

  /// Sends a photo for admin approval. The published photo (if any) stays
  /// up until the new one is approved.
  Future<bool> uploadPhoto(List<int> bytes, String filename) async {
    try {
      photoStatus = await _therapists.uploadPhoto(bytes, filename);
      notifyListeners();
      return true;
    } catch (e) {
      showToast(describeError(e));
      return false;
    }
  }

  /// An admin decided: reload, and on approval the router moves the
  /// therapist into the app.
  void _onVerificationUpdate(Map<String, dynamic> event) {
    if (!isTherapist) return;
    final approved = event['stage'] == 'APPROVED';
    loadApplication();
    loadNotifications();
    if (approved) showToast(_locale.languageCode == 'ar' ? 'تم قبولك في خِطوة — أهلاً بك' : "You're approved — welcome to Khutwa");
  }

  // ----- therapist verification documents -----
  List<TherapistDocument> myDocuments = const [];
  bool myDocumentsLoading = false;

  Future<void> loadMyDocuments() async {
    myDocumentsLoading = true;
    notifyListeners();
    try {
      myDocuments = await _documents.list();
    } catch (e) {
      showToast(describeError(e));
    } finally {
      myDocumentsLoading = false;
      notifyListeners();
    }
  }

  /// Uploads a document of [kind]; returns false (with a toast) on failure.
  Future<bool> uploadMyDocument(String kind, {required List<int> bytes, required String name}) async {
    final ext = name.split('.').last.toLowerCase();
    final mime = switch (ext) {
      'pdf' => 'application/pdf',
      'png' => 'image/png',
      'webp' => 'image/webp',
      'heic' => 'image/heic',
      _ => 'image/jpeg',
    };
    try {
      final doc = await _documents.upload(kind: kind, bytes: bytes, filename: name, mimeType: mime);
      myDocuments = [...myDocuments, doc];
      notifyListeners();
      if (!therapistApproved) loadApplication();
      return true;
    } catch (e) {
      showToast(describeError(e));
      return false;
    }
  }

  Future<void> deleteMyDocument(String id) async {
    try {
      await _documents.delete(id);
      myDocuments = myDocuments.where((d) => d.id != id).toList();
      notifyListeners();
      if (!therapistApproved) loadApplication();
    } catch (e) {
      showToast(describeError(e));
    }
  }

  Future<String?> myDocumentLink(String id) async {
    try {
      return '$apiBase${await _documents.link(id)}';
    } catch (e) {
      showToast(describeError(e));
      return null;
    }
  }

  // ----- therapist earnings (cash collected, commission owed) -----
  Map<String, dynamic>? earningsSummary;
  List<EarningRecord> earningsList = const [];
  bool earningsLoading = false;

  /// The month the earnings screen reports on (first day); this month by default.
  DateTime earningsMonth = DateTime(DateTime.now().year, DateTime.now().month);

  bool get earningsIsCurrentMonth {
    final now = DateTime.now();
    return earningsMonth.year == now.year && earningsMonth.month == now.month;
  }

  void setEarningsMonth(DateTime month) {
    earningsMonth = DateTime(month.year, month.month);
    earningsSummary = null;
    earningsList = const [];
    loadEarnings();
  }

  Future<void> loadEarnings() async {
    earningsLoading = true;
    notifyListeners();
    final month = '${earningsMonth.year}-${earningsMonth.month.toString().padLeft(2, '0')}';
    try {
      final results = await Future.wait([_earnings.summary(month: month), _earnings.list(month: month)]);
      earningsSummary = results[0] as Map<String, dynamic>;
      earningsList = results[1] as List<EarningRecord>;
    } catch (_) {
      // Keep whatever was loaded before.
    } finally {
      earningsLoading = false;
      notifyListeners();
    }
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
    _noteDebounce?.cancel();
    _locationSub?.cancel();
    super.dispose();
  }
}
