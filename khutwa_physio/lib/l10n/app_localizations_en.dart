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
      'Licensed therapists visit you at home or online, and you pay cash after the session.';

  @override
  String get getStarted => 'Get started';

  @override
  String get continueAsGuest => 'Continue as guest';

  @override
  String get phoneEntryTitle => 'Enter your mobile number';

  @override
  String get phoneEntrySubtitle => 'We\'ll text you a 6-digit code.';

  @override
  String get sendCode => 'Send code';

  @override
  String get otpTitle => 'Enter the code';

  @override
  String get otpSubtitle => 'Sent to';

  @override
  String get resendCode => 'Resend code';

  @override
  String resendIn(String time) {
    return 'Resend in $time';
  }

  @override
  String get wrongCode => 'Wrong code. Check the message and try again.';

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

  @override
  String get roleTitle => 'How will you use Khutwa?';

  @override
  String get roleSubtitle =>
      'Choose what fits you and we\'ll set the app up for you.';

  @override
  String get rolePatient => 'I\'m a patient';

  @override
  String get rolePatientMeta =>
      'Book visits and follow your sessions and home plan.';

  @override
  String get roleProvider => 'I\'m a therapist';

  @override
  String get roleProviderMeta => 'Manage your schedule, visits and earnings.';

  @override
  String get providerBrand => 'Khutwa';

  @override
  String get providerForTherapists => 'FOR THERAPISTS';

  @override
  String get providerGreeting => 'Good morning';

  @override
  String get providerMeName => 'Dr. Lian Al-Haddad';

  @override
  String get providerMeInitials => 'LH';

  @override
  String get providerMeSpec => 'Sports injuries & knee rehab — licensed';

  @override
  String get providerVerified => 'Verified';

  @override
  String get providerAvailOn => 'Accepting requests';

  @override
  String get providerAvailOff => 'Not available today';

  @override
  String get providerAvailOnMeta =>
      'New booking requests reach you as they come in';

  @override
  String get providerAvailOffMeta =>
      'No new requests will reach you until you switch back on';

  @override
  String get providerStatVisits => 'Visits today';

  @override
  String get providerStatHours => 'Hours booked';

  @override
  String get providerStatToday => 'Earned today';

  @override
  String get providerNewRequests => 'New requests';

  @override
  String get providerAccept => 'Accept';

  @override
  String get providerDecline => 'Decline';

  @override
  String get providerTodaySchedule => 'Today\'s schedule';

  @override
  String get providerWeek => 'Week';

  @override
  String get providerGapTitle => 'You have a 3:00–4:00 gap';

  @override
  String get providerGapSub =>
      'Open it for instant booking to pick up one more visit';

  @override
  String get providerOpen => 'Open';

  @override
  String get providerStEnRoute => 'En route';

  @override
  String get providerStNext => 'Next';

  @override
  String get providerStDone => 'Done';

  @override
  String get providerVisitDetails => 'Visit details';

  @override
  String get providerPatientNote => 'Patient note';

  @override
  String get providerAttachments => 'Attachments';

  @override
  String get providerNavigate => 'Navigate';

  @override
  String get providerReschedule => 'Reschedule';

  @override
  String get providerStartSession => 'Start session';

  @override
  String get providerArrived => 'I have arrived';

  @override
  String get providerRowPatient => 'Patient';

  @override
  String get providerRowCondition => 'Condition';

  @override
  String get providerRowSession => 'Session';

  @override
  String get providerRowAddress => 'Address';

  @override
  String get providerRowFee => 'Your fee';

  @override
  String get providerRowPay => 'Payment';

  @override
  String get providerSessionInProgress => 'Session in progress';

  @override
  String get providerElapsed => 'TIME ELAPSED';

  @override
  String get providerProtocol => 'Session protocol';

  @override
  String get providerPainScore => 'Pain score after session';

  @override
  String get providerSessionNotes => 'Session notes';

  @override
  String get providerNotesPh =>
      'e.g. Clear improvement in range of motion, reduce loading next session.';

  @override
  String get providerEndSession => 'End session';

  @override
  String get providerEndHint => 'Ending opens the home plan and fee collection';

  @override
  String get providerWrapTitle => 'Session complete';

  @override
  String get providerWrapSub =>
      'Pick the home plan and confirm how the fee was collected — the patient sees the plan in their app.';

  @override
  String get providerWrapDuration => 'Duration';

  @override
  String get providerWrapExercises => 'Exercises done';

  @override
  String get providerWrapPain => 'Pain after session';

  @override
  String get providerWrapNext => 'Next session';

  @override
  String get providerHomePlan => 'Home plan';

  @override
  String get providerCollect => 'Fee collection';

  @override
  String get providerCollectCash => 'Cash received';

  @override
  String providerCollectCashMeta(int amount) {
    return '$amount JOD collected in person';
  }

  @override
  String get providerCollectApp => 'Charge via app';

  @override
  String get providerCollectAppMeta => 'Charged to the patient\'s card';

  @override
  String get providerSendPlan => 'Send plan & close visit';

  @override
  String get providerSchedule => 'Schedule';

  @override
  String get providerBlockTime => 'Block time';

  @override
  String get providerFree => 'Open slot';

  @override
  String get providerBlocked => 'Blocked';

  @override
  String get providerEarnings => 'Earnings';

  @override
  String get providerThisMonth => 'This month';

  @override
  String get providerGrowth => '+18% vs Aug';

  @override
  String get providerEarnSessions => 'Sessions this month';

  @override
  String get providerEarnAvg => 'Average per session';

  @override
  String get providerPayoutTitle => 'Available to withdraw';

  @override
  String get providerPayoutSub => 'Bank transfer lands within one business day';

  @override
  String get providerWithdraw => 'Withdraw';

  @override
  String get providerRecentPayments => 'Recent payments';

  @override
  String get providerPaidCash => 'Cash';

  @override
  String get providerPaidCard => 'Card';

  @override
  String get providerPending => 'Pending';

  @override
  String get providerSettled => 'Settled';

  @override
  String get providerMyProfile => 'My profile';

  @override
  String get providerStatRating => 'Rating';

  @override
  String get providerStatTotal => 'Home sessions';

  @override
  String get providerStatAccept => 'Accept rate';

  @override
  String get providerLanguage => 'Language';

  @override
  String get providerLanguageMeta => 'عربي / English';

  @override
  String get providerRowAvail => 'Availability hours';

  @override
  String get providerRowAvailM => 'Sat–Thu, 9 AM–9 PM';

  @override
  String get providerRowZone => 'Service area';

  @override
  String get providerRowZoneM => '8 km from Khalda — 6 districts';

  @override
  String get providerRowSpec => 'Specialties';

  @override
  String get providerRowSpecM => '5 approved conditions';

  @override
  String get providerRowLicense => 'Licence & certificates';

  @override
  String get providerRowLicenseM => 'Valid until 2028';

  @override
  String get providerRowBank => 'Bank account';

  @override
  String get providerRowBankM => 'Arab Bank ••7723';

  @override
  String get providerRowHelp => 'Help & support';

  @override
  String get providerRowHelpM => 'Therapist team — 8 AM–10 PM';

  @override
  String get providerAutoAccept => 'Auto-accept requests';

  @override
  String get providerAutoAcceptMeta =>
      'Accepts requests matching your area and specialty';

  @override
  String get providerVersion => 'Khutwa for Therapists — version 1.4.0';

  @override
  String get providerNotifications => 'Notifications';

  @override
  String get providerTabToday => 'Today';

  @override
  String get providerTabSchedule => 'Schedule';

  @override
  String get providerTabEarnings => 'Earnings';

  @override
  String get providerTabMe => 'Profile';

  @override
  String get providerTGap => 'The gap is now open for instant booking';

  @override
  String get providerTCall => 'Calling the patient…';

  @override
  String get providerTNav => 'Opening navigation — 3.2 km, 14 min';

  @override
  String get providerTResched => 'Reschedule request sent to the patient';

  @override
  String get providerTAccept => 'Request accepted and added to your schedule';

  @override
  String get providerTDecline =>
      'Request declined — it will pass to another therapist';

  @override
  String get providerTArrived =>
      'Arrival recorded — the patient has been notified';

  @override
  String get providerTWrap => 'Visit closed — home plan saved for the patient';

  @override
  String get providerTBlock => 'Pick the period you want to block';

  @override
  String get providerTPayout => 'Transferring 185 JOD to Arab Bank ••7723';

  @override
  String get providerTFile => 'Opening attachment';

  @override
  String get providerTRow => 'This setting opens its own screen';

  @override
  String get providerPainNone => 'No pain';

  @override
  String get providerPainMild => 'Mild — normal after strengthening';

  @override
  String get providerPainMod => 'Moderate — reduce loading';

  @override
  String get providerPainHigh => 'Severe — reassess';

  @override
  String providerMoneyJod(int amount) {
    return '$amount JOD';
  }

  @override
  String get providerStLive => 'In progress';

  @override
  String get providerNoVisitsToday => 'No visits scheduled for today';

  @override
  String get providerNoVisitsDay => 'No visits on this day';

  @override
  String get providerNoPayments => 'No payments yet';

  @override
  String get providerNoNotifications => 'No notifications yet';

  @override
  String get providerNoExercises => 'No exercises available';

  @override
  String get providerNoAttachments => 'No attachments';

  @override
  String providerPendingAmount(int amount) {
    return '$amount JOD pending settlement';
  }

  @override
  String providerWeeksAgo(int n) {
    return '${n}w';
  }

  @override
  String get providerThisWeek => 'This wk';

  @override
  String get providerRetry => 'Retry';

  @override
  String get roleLockNote =>
      'This choice is fixed for this account and can\'t be changed later.';

  @override
  String get verifyCode => 'Verify';

  @override
  String get phoneLabel => 'Mobile number';

  @override
  String get phoneHint => 'e.g. 7X XXX XXXX · without the leading zero';

  @override
  String get phoneInvalid =>
      'Enter a 9-digit Jordanian mobile number starting with 7.';

  @override
  String get termsPrefix => 'By continuing you agree to the ';

  @override
  String get termsLink => 'Terms';

  @override
  String get termsAnd => ' and ';

  @override
  String get privacyLink => 'Privacy Policy';

  @override
  String get editPhone => 'Edit';

  @override
  String get upcomingSession => 'Your next session';

  @override
  String get seeAll => 'See all';

  @override
  String get greetingMorning => 'Good morning';

  @override
  String get greetingEvening => 'Good evening';

  @override
  String get guest => 'Guest';

  @override
  String get allSpecialties => 'All';

  @override
  String get noTherapistsYet => 'No therapists yet';

  @override
  String get noTherapistsYetBody =>
      'Top-rated therapists will show here as soon as they are available in your area.';
}
