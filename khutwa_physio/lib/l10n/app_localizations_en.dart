// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appName => 'Khutwa Physio';

  @override
  String get navHome => 'Home';

  @override
  String get navSearch => 'Search';

  @override
  String get navBookings => 'Bookings';

  @override
  String get navMe => 'Me';

  @override
  String get welcomeTitle => 'Physiotherapy, at your door';

  @override
  String get welcomeSubtitle =>
      'Book licensed physiotherapists for home visits anywhere in Amman.';

  @override
  String get getStarted => 'Get started';

  @override
  String get continueAsGuest => 'Continue as guest';

  @override
  String get phoneEntryTitle => 'Enter your mobile number';

  @override
  String get phoneEntrySubtitle => 'We\'ll send you a verification code';

  @override
  String get sendCode => 'Send code';

  @override
  String get otpTitle => 'Enter verification code';

  @override
  String get otpSubtitle => 'Sent to +962';

  @override
  String get resendCode => 'Resend code';

  @override
  String resendIn(int seconds) {
    return 'Resend in ${seconds}s';
  }

  @override
  String get wrongCode => 'Incorrect code, please try again';

  @override
  String get confirm => 'Confirm';

  @override
  String get searchHint => 'Search by condition or specialty';

  @override
  String get filters => 'Filters';

  @override
  String get specialty => 'Specialty';

  @override
  String get gender => 'Gender';

  @override
  String get sortBy => 'Sort by';

  @override
  String get reset => 'Reset';

  @override
  String get apply => 'Apply';

  @override
  String get all => 'All';

  @override
  String get female => 'Female';

  @override
  String get male => 'Male';

  @override
  String get nearest => 'Nearest';

  @override
  String get topRated => 'Top rated';

  @override
  String get priceLowToHigh => 'Price';

  @override
  String get noResults => 'No therapists match your filters';

  @override
  String get quickSpecialtiesTitle => 'Browse by specialty';

  @override
  String get nearbyTherapists => 'Therapists near you';

  @override
  String get viewOnMap => 'View on map';

  @override
  String yearsExp(int years) {
    return '$years yrs exp';
  }

  @override
  String sessionsDone(int count) {
    return '$count sessions';
  }

  @override
  String kmAway(String km) {
    return '$km km away';
  }

  @override
  String get about => 'About';

  @override
  String get reviews => 'Reviews';

  @override
  String get conditionsTreated => 'Conditions treated';

  @override
  String get bookSession => 'Book session';

  @override
  String get sessionType => 'Session type';

  @override
  String get homeVisit => 'Home visit';

  @override
  String get onlineSession => 'Online session';

  @override
  String get chooseDay => 'Choose a day';

  @override
  String get chooseTime => 'Choose a time';

  @override
  String get deliveryAddress => 'Address';

  @override
  String get addNotes => 'Notes for the therapist (optional)';

  @override
  String get notesHint =>
      'e.g. entrance code, parking notes, condition details';

  @override
  String get sessionFee => 'Session fee';

  @override
  String get transportFee => 'Transport fee';

  @override
  String get discount => 'Promo discount';

  @override
  String get total => 'Total';

  @override
  String get continueLabel => 'Continue';

  @override
  String get orderSummary => 'Order summary';

  @override
  String get paymentMethod => 'Payment method';

  @override
  String get promoCode => 'Promo code';

  @override
  String get applyPromo => 'Apply';

  @override
  String get promoApplied => 'Promo applied';

  @override
  String get policyNote =>
      'By confirming, you agree to Khutwa\'s cancellation policy.';

  @override
  String get confirmAndPay => 'Confirm booking';

  @override
  String get bookingConfirmed => 'Booking confirmed';

  @override
  String get bookingConfirmedSubtitle => 'Your therapist has been notified';

  @override
  String get reference => 'Reference';

  @override
  String get trackSession => 'Track session';

  @override
  String get backToHome => 'Back to home';

  @override
  String arrivesIn(int minutes) {
    return 'Arrives in $minutes min';
  }

  @override
  String get stepConfirmed => 'Booking confirmed';

  @override
  String get stepOnTheWay => 'Therapist on the way';

  @override
  String get stepArrived => 'Session started';

  @override
  String get stepComplete => 'Session complete';

  @override
  String get callTherapist => 'Call';

  @override
  String get chatTherapist => 'Chat';

  @override
  String get cancelBooking => 'Cancel booking';

  @override
  String get typeMessage => 'Type a message';

  @override
  String get upcoming => 'Upcoming';

  @override
  String get past => 'Past';

  @override
  String get track => 'Track';

  @override
  String get reschedule => 'Reschedule';

  @override
  String get chat => 'Chat';

  @override
  String get cancel => 'Cancel';

  @override
  String get rateSession => 'Rate session';

  @override
  String get bookAgain => 'Book again';

  @override
  String get receipt => 'Receipt';

  @override
  String get noBookingsYet => 'No bookings yet';

  @override
  String get myProfile => 'My profile';

  @override
  String get myAddresses => 'Addresses';

  @override
  String get paymentMethods => 'Payment methods';

  @override
  String get documents => 'Documents';

  @override
  String get family => 'Family';

  @override
  String get sessionHistory => 'Session history';

  @override
  String get helpSupport => 'Help & support';

  @override
  String get notifications => 'Notifications';

  @override
  String get language => 'Language';

  @override
  String get logout => 'Log out';

  @override
  String get markAllRead => 'Mark all as read';

  @override
  String get noNotifications => 'No notifications';

  @override
  String get addFamilyMember => 'Add family member';

  @override
  String get bookForThem => 'Book for them';

  @override
  String get activePlan => 'Active plan';

  @override
  String get noActivePlan => 'No active plan';

  @override
  String get exerciseProgram => 'Exercise program';

  @override
  String get sessionsProgress => 'Sessions';

  @override
  String get streakDays => 'Day streak';

  @override
  String get minutes => 'Minutes';

  @override
  String get todaysExercises => 'Today\'s exercises';

  @override
  String get therapistNote => 'Therapist\'s note';

  @override
  String get logDay => 'Log today\'s progress';

  @override
  String get loggedToday => 'Logged for today';

  @override
  String get rateThisSession => 'Rate this session';

  @override
  String get yourRating => 'Your rating';

  @override
  String get addComment => 'Add a comment (optional)';

  @override
  String get submit => 'Submit';

  @override
  String get selectProvider => 'Select a therapist';

  @override
  String get toastReceiptSent => 'Receipt sent to your email';

  @override
  String get toastRescheduleSoon => 'Rescheduling is coming soon';

  @override
  String get toastCancelled => 'Booking cancelled';

  @override
  String get toastLoggedOut => 'Logged out';

  @override
  String get map => 'Map';

  @override
  String get viewProfile => 'View profile';
}
