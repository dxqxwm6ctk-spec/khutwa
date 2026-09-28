// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appName => 'Khutwa';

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
  String get phoneEntrySubtitle =>
      'We\'ll send you a 6-digit code on WhatsApp or by text.';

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
  String get priceLowToHigh => 'Price: low to high';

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
  String get onlineSession => 'Online';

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
      'e.g. knee replacement 6 weeks ago. The lift works sometimes.';

  @override
  String get sessionFee => 'Session fee';

  @override
  String get transportFee => 'Transport';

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
  String get stepOnTheWay => 'On the way';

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
  String get typeMessage => 'Write a message…';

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
  String get myAddresses => 'My addresses';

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
  String therapistNote(String name) {
    return '$name\'s note';
  }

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
  String get roleMismatchPatient =>
      'This account is registered as a therapist — choose \"I\'m a therapist\" to log in.';

  @override
  String get roleMismatchTherapist =>
      'This account is registered as a patient — choose \"I\'m a patient\" to log in.';

  @override
  String get signInTitle => 'Sign in';

  @override
  String get signInSubtitlePatient =>
      'Sign in in one step. We\'ll only ask for your phone number later, before your first booking.';

  @override
  String get signInSubtitleTherapist =>
      'Sign in in one step. We\'ll only ask for your phone number later, before you send your application.';

  @override
  String get continueWithGoogle => 'Continue with Google';

  @override
  String get continueWithApple => 'Continue with Apple';

  @override
  String get appleSignInFailed =>
      'Couldn\'t sign in with Apple. Please try again.';

  @override
  String get continueWithPhone => 'Continue with phone number';

  @override
  String get orDivider => 'or';

  @override
  String get googleSignInFailed =>
      'Couldn\'t sign in with Google. Please try again.';

  @override
  String get verifyPhoneTitle => 'Confirm your phone number';

  @override
  String get verifyPhoneBodyBooking =>
      'One last step before booking: your therapist needs a confirmed number to reach you on the day of the visit.';

  @override
  String get verifyPhoneBodyApply =>
      'One last step before sending: the Khutwa team needs a confirmed number to contact you about your application.';

  @override
  String get phoneTaken =>
      'This number is linked to another Khutwa account. Log out and sign in with your phone number instead.';

  @override
  String get phoneVerifiedToast => 'Phone number confirmed';

  @override
  String get phoneNotAdded => 'No phone number yet';

  @override
  String get addPhone => 'Add number';

  @override
  String get deleteAccount => 'Delete account';

  @override
  String get deleteAccountTitle => 'Delete your account permanently?';

  @override
  String get deleteAccountBody =>
      'Your name, number, email, addresses, family members, chats, notifications and files will be permanently deleted and can\'t be recovered. Past session records are kept anonymized for accounting only.';

  @override
  String get deleteAccountConfirm => 'Delete permanently';

  @override
  String get deleteAccountDone => 'Your account was deleted';

  @override
  String get photoSectionTitle => 'Your profile photo';

  @override
  String get photoStatusNone =>
      'No photo yet — a photo builds patients\' trust';

  @override
  String get photoStatusPending => 'Waiting for the Khutwa team\'s approval';

  @override
  String get photoStatusLive => 'Shown to patients on your profile';

  @override
  String get photoStatusRejected => 'Your last photo wasn\'t approved';

  @override
  String get photoGuidelines =>
      'A professional photo patients will see:\n• Your face clearly visible, facing the camera\n• A plain, light background and good lighting\n• Professional clothing (scrubs or formal wear)\n• No filters, sunglasses or other people';

  @override
  String get photoUpload => 'Add photo';

  @override
  String get photoChange => 'Change photo';

  @override
  String get photoTake => 'Take a photo';

  @override
  String get photoGallery => 'Choose from gallery';

  @override
  String get photoPickFailed => 'Couldn\'t open the photo, please try again';

  @override
  String get photoConfirmTitle => 'Send this photo for review?';

  @override
  String get photoConfirmSend => 'Send for review';

  @override
  String get photoPickAnother => 'Choose another';

  @override
  String get photoSent =>
      'Photo sent — it will show to patients once the Khutwa team approves it';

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

  @override
  String get filterTitle => 'Filter results';

  @override
  String get therapistGender => 'Therapist gender';

  @override
  String get sortNearestFirst => 'Nearest first';

  @override
  String get sortTopRatedFirst => 'Top rated';

  @override
  String get sortCheapestFirst => 'Lowest price';

  @override
  String therapistCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count therapists',
      one: '1 therapist',
      zero: 'No therapists',
    );
    return '$_temp0';
  }

  @override
  String applyWithCount(String results) {
    return 'Apply · $results';
  }

  @override
  String get showMap => 'Show map';

  @override
  String get showList => 'Show list';

  @override
  String get noMatchTitle => 'No therapists match your choices';

  @override
  String get noMatchBody =>
      'Try another word, or remove some filters to see more results.';

  @override
  String get resetFilters => 'Reset filters';

  @override
  String get femaleTherapist => 'Female therapist';

  @override
  String get maleTherapist => 'Male therapist';

  @override
  String get clearSearch => 'Clear search';

  @override
  String get loadErrorTitle => 'Couldn\'t load therapists';

  @override
  String get loadErrorBody => 'Check your connection and try again.';

  @override
  String get mapEmptyTitle => 'No therapists available in this area';

  @override
  String get mapEmptyBody =>
      'We cover most of Amman for now. Try an online session, or move the map to a nearby area.';

  @override
  String get widenSearch => 'Widen search';

  @override
  String get locateMe => 'Locate me';

  @override
  String get licensedVerified =>
      'Licensed by the Ministry of Health · Verified';

  @override
  String ratingsCount(int count) {
    return '$count ratings';
  }

  @override
  String get yearsExperience => 'Years of experience';

  @override
  String get homeSessions => 'Home sessions';

  @override
  String sessionMinutes(int minutes) {
    return 'Session · $minutes min';
  }

  @override
  String get saveTherapist => 'Save therapist';

  @override
  String get profileLoadError => 'Couldn\'t load this profile';

  @override
  String get noReviewsYet => 'No reviews yet';

  @override
  String bookWith(String name) {
    return 'Book with $name';
  }

  @override
  String stepOf(int step, int total) {
    return 'Step $step of $total';
  }

  @override
  String plusTransport(String fee) {
    return '+ transport $fee';
  }

  @override
  String get addressTitle => 'Address';

  @override
  String get addNewAddress => 'Add a new address';

  @override
  String get dayTitle => 'Day';

  @override
  String timeFor(String day) {
    return 'Time · $day';
  }

  @override
  String sessionLength(int minutes) {
    return '$minutes-minute session';
  }

  @override
  String get bookingFor => 'Booking for';

  @override
  String get forMe => 'Me';

  @override
  String get forFamily => 'Family member';

  @override
  String get addMember => 'Add';

  @override
  String get notesForTherapist => 'Notes for the therapist';

  @override
  String get optionalTag => '(optional)';

  @override
  String get slotTaken => 'That time is booked';

  @override
  String get noAddressYet => 'Add an address so the therapist can reach you.';

  @override
  String get onlineSessionCta => 'Online session';

  @override
  String get reviewTitle => 'Review booking';

  @override
  String get rowWhen => 'When';

  @override
  String get rowType => 'Type';

  @override
  String get rowAddress => 'Address';

  @override
  String get rowPatient => 'Patient';

  @override
  String get costTitle => 'Cost';

  @override
  String get lateFeeLine => 'Late-cancellation fee';

  @override
  String get lateFeeCaption => 'From an earlier booking cancelled late.';

  @override
  String get cashTitle => 'Pay cash on arrival';

  @override
  String get cashBody =>
      'Hand the amount to the therapist after the session. No card needed.';

  @override
  String cancelPolicy(String time, int hours, String fee) {
    return 'Free cancellation until $time ($hours hours before). After that a $fee JOD fee applies.';
  }

  @override
  String get totalCash => 'Total · cash';

  @override
  String get confirmBooking => 'Confirm booking';

  @override
  String get requestSentTitle => 'Booking request sent';

  @override
  String get bookingConfirmedTitle => 'Booking confirmed';

  @override
  String requestSentBody(String name) {
    return 'We\'ve let $name know. Confirmation usually arrives within 15 minutes.';
  }

  @override
  String get cash => 'cash';

  @override
  String autoReassignNote(String name) {
    return 'If $name doesn\'t reply in time, we move your request to another suitable therapist and let you know.';
  }

  @override
  String minutesShort(int minutes) {
    return '$minutes min';
  }

  @override
  String rateTitle(String name) {
    return 'How was your session with $name?';
  }

  @override
  String get rate1 => 'Poor';

  @override
  String get rate2 => 'Fair';

  @override
  String get rate3 => 'Good';

  @override
  String get rate4 => 'Very good';

  @override
  String get rate5 => 'Excellent';

  @override
  String get commentLabel => 'Comment';

  @override
  String get rateFirstNameNote =>
      'Your rating shows with your first name only.';

  @override
  String get sendRating => 'Send rating';

  @override
  String get ratingSent => 'Thanks, your rating was sent';

  @override
  String get cancelTitle => 'Cancel this booking?';

  @override
  String get cancelRequestTitle => 'Cancel this request?';

  @override
  String get cancelFreeBody => 'Cancelling now is free; no fee is added.';

  @override
  String cancelLateBody(int hours) {
    return 'The visit is less than $hours hours away, past the free cancellation window.';
  }

  @override
  String cancelFeeWarning(String fee) {
    return 'A $fee JOD fee will be added to your next booking and paid in cash with it.';
  }

  @override
  String get keepBooking => 'Keep the booking';

  @override
  String get cancelWithFee => 'Cancel with the fee';

  @override
  String get cancelRequest => 'Cancel request';

  @override
  String get rescheduleTitle => 'Pick a new time';

  @override
  String currentTime(String when) {
    return 'Current: $when';
  }

  @override
  String rescheduleNote(String name) {
    return 'We will let $name know the new time; they may need to confirm it.';
  }

  @override
  String confirmNewTime(String when) {
    return 'Confirm new time · $when';
  }

  @override
  String get pickNewTime => 'Pick a time';

  @override
  String rescheduledToast(String name) {
    return 'Moved, and $name has been told';
  }

  @override
  String get paidCash => 'Paid in cash';

  @override
  String get paymentTitle => 'Payment';

  @override
  String get appointmentTitle => 'Appointment';

  @override
  String get attachments => 'Attachments';

  @override
  String trackPendingTitle(String name) {
    return 'Waiting for $name to reply';
  }

  @override
  String get trackPendingBody =>
      'Usually within 15 minutes. We\'ll tell you as soon as they accept.';

  @override
  String trackConfirmedTitle(String name) {
    return '$name confirmed your visit';
  }

  @override
  String get trackConfirmedBody => 'We\'ll tell you when they\'re on the way.';

  @override
  String trackArrivedTitle(String name) {
    return '$name has arrived';
  }

  @override
  String get trackArrivedBody => 'The session starts in a few minutes.';

  @override
  String get trackInSessionTitle => 'Session in progress';

  @override
  String get trackCancelledTitle => 'This booking was cancelled';

  @override
  String trackDeclinedTitle(String name) {
    return '$name couldn\'t take this request';
  }

  @override
  String get trackEndedBody => 'You can book another available therapist.';

  @override
  String get stepRequested => 'Request sent';

  @override
  String get stepAwaiting => 'Waiting for the therapist';

  @override
  String get stepAccepted => 'Confirmed';

  @override
  String get stepBooked => 'Booked';

  @override
  String get stepStarted => 'Session started';

  @override
  String get stepCompleted => 'Completed';

  @override
  String stepOnTheWayMeta(String name) {
    return 'We\'ll show $name on the map';
  }

  @override
  String requestExpiresIn(int minutes) {
    return 'The request expires in $minutes min';
  }

  @override
  String get awaitingAcceptance => 'Awaiting acceptance';

  @override
  String get etaLabel => 'Expected arrival';

  @override
  String etaMeta(int minutes, String km) {
    return '$minutes min · $km km';
  }

  @override
  String get afterTitle => 'Session done. Get well soon.';

  @override
  String get rowDuration => 'Duration';

  @override
  String get rowPainAfter => 'Pain after the session';

  @override
  String get rowPaidCash => 'Paid in cash';

  @override
  String painOf10(int score, String band) {
    return '$score of 10 · $band';
  }

  @override
  String get painNone => 'No pain';

  @override
  String get painMild => 'Mild';

  @override
  String get painModerate => 'Moderate';

  @override
  String get painSevere => 'Severe';

  @override
  String get homePlanReady => 'Your home plan is ready';

  @override
  String exercisesDaily(int count) {
    return '$count exercises · daily';
  }

  @override
  String get rated => 'You rated this session';

  @override
  String get tabUpcoming => 'Upcoming';

  @override
  String get tabPast => 'Past';

  @override
  String get noBookingsTitle => 'No bookings yet';

  @override
  String get noBookingsBody =>
      'Find a therapist near you and book your first session.';

  @override
  String get findTherapist => 'Find a therapist';

  @override
  String get noPastTitle => 'No past sessions';

  @override
  String get noPastBody => 'Your sessions show here once they are done.';

  @override
  String get bookingsErrorTitle => 'Couldn\'t load your bookings';

  @override
  String get bookingsErrorBody =>
      'Something went wrong on our side. Your bookings are safe.';

  @override
  String cancelledWithFee(String fee) {
    return 'Cancelled · $fee fee';
  }

  @override
  String get feeAddedNext => 'The fee is added to your next booking';

  @override
  String forPerson(String name) {
    return 'for $name';
  }

  @override
  String get sayHello => 'Say hello';

  @override
  String chatEmptyBody(String name) {
    return 'You and $name can chat for as long as you share a booking. Your message arrives when they are online.';
  }

  @override
  String get onlineNow => 'Online now';

  @override
  String get offline => 'Offline';

  @override
  String get send => 'Send';

  @override
  String get messageSent => 'Sent';

  @override
  String get notSent => 'Not sent';

  @override
  String get messageRead => 'Read';

  @override
  String get attachFile => 'Attach a photo or PDF';

  @override
  String get fileTooBig => 'The file is larger than 5 MB';

  @override
  String get openFileError => 'Couldn\'t open this file';

  @override
  String get retry => 'Retry';

  @override
  String bookingContext(String ref, String when) {
    return 'Booking $ref · $when';
  }

  @override
  String get chatOpenError => 'Couldn\'t open this chat';

  @override
  String get noNotificationsTitle => 'No notifications';

  @override
  String get noNotificationsBody =>
      'We\'ll tell you about your visits and your therapist\'s messages here.';

  @override
  String get yesterday => 'Yesterday';

  @override
  String get today => 'Today';

  @override
  String get notificationsTitle => 'Notifications';

  @override
  String get homePlanTitle => 'Home plan';

  @override
  String fromTherapistSince(String name, String date) {
    return 'From $name · since $date';
  }

  @override
  String get thisWeek => 'This week';

  @override
  String daysOf7(int count) {
    return '$count of 7 days';
  }

  @override
  String logTodayCount(int done, int total) {
    return 'Log today\'s progress · $done of $total';
  }

  @override
  String get loggedTodayTitle => 'Today\'s progress is logged';

  @override
  String loggedTodayBody(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count of 7 days',
      one: '1 of 7 days',
    );
    return '$_temp0 this week. Well done.';
  }

  @override
  String loggedToast(String name) {
    return 'Logged. $name will see your progress.';
  }

  @override
  String get noPlanTitle => 'No plan yet';

  @override
  String get noPlanBody =>
      'Your therapist sends your home exercises after your first session.';

  @override
  String get signInForPlan => 'Sign in to see your plan';

  @override
  String get tickAtLeastOne => 'Tick at least one exercise';

  @override
  String removeMemberTitle(String name) {
    return 'Remove $name?';
  }

  @override
  String get keep => 'Keep';

  @override
  String get remove => 'Remove';

  @override
  String get familyIntro =>
      'Book sessions for your family; you get all the updates.';

  @override
  String get familyUnavailable => 'Family bookings are unavailable';

  @override
  String get familyUnavailableBody =>
      'Khutwa has paused family bookings for now.';

  @override
  String get noFamilyTitle => 'You haven\'t added anyone yet';

  @override
  String get noFamilyBody => 'Add family members to book for them easily.';

  @override
  String yearsOld(int age) {
    return '$age yrs';
  }

  @override
  String get addFamilyTitle => 'Add a family member';

  @override
  String get save => 'Save';

  @override
  String get nameLabel => 'Name';

  @override
  String get relationLabel => 'Relation';

  @override
  String get otherRelation => 'Other';

  @override
  String get relationHint => 'e.g. Grandmother';

  @override
  String get ageLabel => 'Age';

  @override
  String get familyFormError => 'Fill in the name, relation and age.';

  @override
  String get myAccount => 'My account';

  @override
  String get edit => 'Edit';

  @override
  String get addressesRow => 'Addresses';

  @override
  String get homePlanRow => 'Home plan';

  @override
  String exercisesCount(int count) {
    return '$count exercises';
  }

  @override
  String get signInPrompt =>
      'Sign in to book sessions and save your addresses.';

  @override
  String get signIn => 'Sign in';

  @override
  String get addYourName => 'Add your name';

  @override
  String get noAddresses => 'No saved addresses';

  @override
  String get yourName => 'Your name';

  @override
  String get fullName => 'Full name';

  @override
  String get cancelAction => 'Cancel';

  @override
  String greetMorningName(String name) {
    return 'Good morning, $name';
  }

  @override
  String greetEveningName(String name) {
    return 'Good evening, $name';
  }

  @override
  String get acceptingRequests => 'Accepting requests';

  @override
  String get notAccepting => 'Not accepting requests';

  @override
  String get pausedNote =>
      'You won\'t get new requests and won\'t show in search. Your confirmed visits are not affected.';

  @override
  String get figVisits => 'Visits today';

  @override
  String get figHours => 'Hours booked';

  @override
  String get figCollected => 'Collected today';

  @override
  String get newRequests => 'New requests';

  @override
  String get decline => 'Decline';

  @override
  String get accept => 'Accept';

  @override
  String get todaySchedule => 'Today\'s schedule';

  @override
  String get stDone => 'Done';

  @override
  String get stNext => 'Next';

  @override
  String get stOnWay => 'On the way';

  @override
  String get stInSession => 'In session';

  @override
  String get stConfirmed => 'Confirmed';

  @override
  String get stArrived => 'Arrived';

  @override
  String get noVisitsToday => 'No visits today';

  @override
  String get noVisitsPaused =>
      'Turn requests back on to show up for patients near you.';

  @override
  String get noVisitsOn => 'Today\'s confirmed visits will show here.';

  @override
  String get startAccepting => 'Accept requests';

  @override
  String get homeShort => 'Home';

  @override
  String get onlineShort => 'Online';

  @override
  String get requestExpired => 'Expired';

  @override
  String visitAt(String time) {
    return 'Visit $time';
  }

  @override
  String get rowCondition => 'Condition';

  @override
  String get rowNote => 'Note';

  @override
  String get rowFee => 'Your fee';

  @override
  String get rowPayment => 'Payment';

  @override
  String get cashFromPatient => 'Cash from the patient';

  @override
  String feeBreakdown(String session) {
    return '$session session';
  }

  @override
  String feeTransport(String fee) {
    return '$fee transport';
  }

  @override
  String feeLate(String fee) {
    return '$fee earlier fee';
  }

  @override
  String get navigate => 'Directions';

  @override
  String get imOnMyWay => 'I\'m on my way';

  @override
  String get iArrived => 'I\'ve arrived';

  @override
  String get startSession => 'Start session';

  @override
  String get continueSession => 'Continue session';

  @override
  String get sharingNote =>
      'You\'re sharing your location with the patient. Sharing stops when you arrive.';

  @override
  String get onWayToast =>
      'The patient has been told and can follow you until you arrive';

  @override
  String get noAddressNav => 'No address to navigate to';

  @override
  String get visitDone => 'Visit complete';

  @override
  String bookedBy(String name) {
    return 'Booked for $name';
  }

  @override
  String startedPlanned(String time, int minutes) {
    return 'Started $time · planned $minutes min';
  }

  @override
  String get protocolTitle => 'Session protocol';

  @override
  String nOfM(int done, int total) {
    return '$done of $total';
  }

  @override
  String get painAfter => 'Pain after the session';

  @override
  String get painSevereReassess => 'Severe — reassess';

  @override
  String get endSession => 'End session';

  @override
  String get endHint => 'Next: the home plan and collecting the fee';

  @override
  String get closeVisitTitle => 'Close the visit';

  @override
  String get figDuration => 'Duration';

  @override
  String get figExercises => 'Exercises';

  @override
  String figPain(String band) {
    return 'Pain · $band';
  }

  @override
  String get atLeastOneRequired => 'At least one exercise is required';

  @override
  String get searchLibrary => 'Search the exercise library';

  @override
  String get catAll => 'All';

  @override
  String get catKnee => 'Knee';

  @override
  String get catBack => 'Back';

  @override
  String get catShoulder => 'Shoulder';

  @override
  String get catNeck => 'Neck';

  @override
  String get catBalance => 'Balance';

  @override
  String get catGeneral => 'General';

  @override
  String get doseEditorTitle => 'Dose';

  @override
  String get doseSets => 'Sets';

  @override
  String get doseReps => 'Reps';

  @override
  String get doseHold => 'Seconds';

  @override
  String get doseTimesPerDay => 'Times a day';

  @override
  String get doseEdit => 'Edit dose';

  @override
  String get doseSave => 'Save dose';

  @override
  String get feeCollection => 'Collecting the fee';

  @override
  String get totalDue => 'Total due';

  @override
  String receivedCash(String amount) {
    return 'Received in cash — $amount JOD';
  }

  @override
  String commissionNote(String pct, String amount) {
    return 'Khutwa\'s commission ($pct%): $amount JOD is added to what you owe';
  }

  @override
  String get sendAndClose => 'Send the plan and close the visit';

  @override
  String get confirmCashFirst => 'Confirm you received the cash first';

  @override
  String get pickOneExercise => 'Pick at least one home-plan exercise';

  @override
  String minutesAbbr(int minutes) {
    return '$minutes min';
  }

  @override
  String get noExercisesFound => 'No matching exercises';

  @override
  String get scheduleTitle => 'Schedule';

  @override
  String get prevWeek => 'Previous week';

  @override
  String get nextWeek => 'Next week';

  @override
  String get legendVisit => 'Visit';

  @override
  String get legendOnline => 'Online';

  @override
  String get legendBlocked => 'Blocked time';

  @override
  String get blockedShort => 'Blocked';

  @override
  String dayVisits(String day, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count visits',
      one: '1 visit',
      zero: 'no visits',
    );
    return '$day · $_temp0';
  }

  @override
  String get blockTime => 'Block time';

  @override
  String get blockedWholeDay => 'Blocked · whole day';

  @override
  String blockedRange(String from, String to) {
    return 'Blocked · $from – $to';
  }

  @override
  String get noVisitsThisDay => 'No visits this day';

  @override
  String get patientsSeeNothing => 'Patients won\'t see any free times.';

  @override
  String get patientsCanBook => 'Patients can book your free times.';

  @override
  String get wholeDay => 'Whole day';

  @override
  String get fromLabel => 'From';

  @override
  String get toLabel => 'To';

  @override
  String blockRange(String from, String to) {
    return 'Block $from – $to';
  }

  @override
  String get blockDay => 'Block the whole day';

  @override
  String blockConflict(String time) {
    return 'You have a confirmed visit at $time in this time. It won\'t be cancelled; reschedule it with the patient.';
  }

  @override
  String get timeBlocked => 'Time blocked';

  @override
  String get removeBlockTitle => 'Remove this blocked time?';

  @override
  String get endAfterStart => 'The end must be after the start';

  @override
  String get earningsTitle => 'Earnings';

  @override
  String get sessionsLabel => 'Sessions';

  @override
  String get cashCollected => 'Cash collected';

  @override
  String get khutwaCommission => 'Khutwa\'s commission';

  @override
  String get commissionDue => 'Due';

  @override
  String get commissionThisMonth => 'This month';

  @override
  String commissionRate(String pct) {
    return '$pct% of what you collect · paid to Khutwa\'s bank account';
  }

  @override
  String get weeklyNet => 'Weekly';

  @override
  String get recentPayments => 'Recent payments';

  @override
  String commissionShort(String amount) {
    return 'commission $amount';
  }

  @override
  String get statusDue => 'Due';

  @override
  String get statusPaid => 'Paid';

  @override
  String get nothingOwedTitle => 'Nothing owed right now';

  @override
  String get nothingOwedBody => 'All your commission is paid. Thank you.';

  @override
  String get noPaymentsYet => 'No payments yet';

  @override
  String get noPaymentsBody =>
      'Your completed visits and what you collected show here.';

  @override
  String get chooseMonth => 'Choose a month';

  @override
  String monthPayments(String month) {
    return 'Visits in $month';
  }

  @override
  String get noPaymentsInMonth => 'No completed visits this month';

  @override
  String commissionDueOn(String date) {
    return 'Due $date';
  }

  @override
  String commissionOverdue(String amount) {
    return 'Overdue · $amount';
  }

  @override
  String get autoAcceptTitle => 'Accept requests automatically';

  @override
  String get autoAcceptMeta => 'Only requests in your area and specialty';

  @override
  String get rowHours => 'Available hours';

  @override
  String get rowSpecs => 'Specialties';

  @override
  String get rowZone => 'Service area and base';

  @override
  String get rowLicense => 'Licence and certificates';

  @override
  String get licenseVerified => 'Verified';

  @override
  String get licensePending => 'Under review';

  @override
  String get documentsTitle => 'Licence and documents';

  @override
  String get documentsIntro =>
      'Upload clear photos or PDFs. The Khutwa team reviews them before your profile appears to patients.';

  @override
  String get docLicense => 'Practising licence';

  @override
  String get docCertificate => 'Cupping course certificate';

  @override
  String get docId => 'National ID';

  @override
  String get docDegree => 'Degree certificate';

  @override
  String get docClearance => 'Criminal-record clearance';

  @override
  String get docOther => 'Other documents';

  @override
  String get docNotUploaded => 'Not uploaded yet';

  @override
  String get docUpload => 'Upload';

  @override
  String get docAddOther => 'Add a document';

  @override
  String get docUploaded => 'Uploaded';

  @override
  String get docRemoveConfirm => 'Remove this document?';

  @override
  String get delete => 'Delete';

  @override
  String get rowBank => 'Bank account';

  @override
  String get helpRow => 'Help and support';

  @override
  String get helpMeta => 'Khutwa team · 8 am – 10 pm';

  @override
  String get langName => 'English';

  @override
  String get updateBaseTitle => 'Update your base location?';

  @override
  String get updateBaseBody =>
      'We will use your current location to work out distances and which requests reach you. Patients see it rounded to about 1 km.';

  @override
  String get useMyLocation => 'Use my current location';

  @override
  String get baseUpdated => 'Base location updated';

  @override
  String homeSessionsCount(int count) {
    return '$count home sessions';
  }

  @override
  String appVersion(String v) {
    return 'Version $v';
  }

  @override
  String get applyTitle => 'Join Khutwa';

  @override
  String get applyDraftHeading => 'Finish your application';

  @override
  String get applyDraftBody =>
      'Three short steps, then the Khutwa team reviews your application. Patients won\'t see your profile until you\'re approved.';

  @override
  String get applyStepDetails => 'Professional details';

  @override
  String get applyStepDetailsDone => 'Complete';

  @override
  String get applyStepDetailsTodo => 'Specialty, experience, area, licence';

  @override
  String get applyStepDocs => 'Documents';

  @override
  String applyStepDocsTodo(int count) {
    return '$count of 4 uploaded';
  }

  @override
  String get applyStepDocsDone => 'All documents uploaded';

  @override
  String get applyStepSubmit => 'Send for review';

  @override
  String get applyStepSubmitTodo => 'After the first two steps';

  @override
  String get applySubmit => 'Send application for review';

  @override
  String get applyResubmit => 'Send application again';

  @override
  String get applySubmitConfirmTitle => 'Send your application?';

  @override
  String get applySubmitConfirmBody =>
      'You can\'t edit your details while it\'s under review. Make sure they\'re correct and match your documents.';

  @override
  String get applySend => 'Send';

  @override
  String get applySent => 'Your application was sent for review';

  @override
  String get applyReviewHeading => 'Your application is under review';

  @override
  String get applyReviewBody =>
      'The Khutwa team is checking your details and documents, usually within two working days. You\'ll be notified here and on WhatsApp as soon as there\'s a decision.';

  @override
  String applySubmittedOn(String date) {
    return 'Sent $date';
  }

  @override
  String get applyTimelineSent => 'Application received';

  @override
  String get applyTimelineReview => 'Details and documents reviewed';

  @override
  String get applyTimelineCall => 'We may call you for a short interview';

  @override
  String get applyTimelineLive => 'Profile goes live and requests start';

  @override
  String get applyDocsHeading => 'Your application needs changes';

  @override
  String get applyDocsBody =>
      'Read the Khutwa team\'s note, upload what\'s needed, then send your application again.';

  @override
  String get applyReviewerNote => 'Note from the Khutwa team';

  @override
  String get applyRejectedHeading => 'Your application was not approved';

  @override
  String get applyRejectedBody =>
      'Thank you for your interest in joining Khutwa. If you have questions or new information, get in touch.';

  @override
  String get applyContactSupport => 'Contact support';

  @override
  String get applyViewDetails => 'View submitted details';

  @override
  String get applyApproved => 'You\'re approved — welcome to Khutwa';

  @override
  String get applyRefresh => 'Refresh status';

  @override
  String get applyDetailsTitle => 'Professional details';

  @override
  String get applyFullName => 'Full name as on your licence';

  @override
  String get applyFullNameHint => 'e.g. Dr. Layan Haddad';

  @override
  String get applyGender => 'Gender';

  @override
  String get applyMale => 'Male';

  @override
  String get applyFemale => 'Female';

  @override
  String get applyCategory => 'Field';

  @override
  String get applySpecialty => 'Specialty title';

  @override
  String get applySpecialtyHint => 'e.g. Sports injuries and knee rehab';

  @override
  String get applyBio => 'About you';

  @override
  String get applyBioHint =>
      'Your experience, the conditions you treat, and how you work with patients (at least 20 characters)';

  @override
  String get applyExperience => 'Years of experience';

  @override
  String get applyPrice => 'Home session fee (JOD)';

  @override
  String get applyPriceHint => 'Between 5 and 200';

  @override
  String get applyArea => 'Service area';

  @override
  String get applyAreaEmpty =>
      'No service areas are open right now. Contact support.';

  @override
  String get applyLicenseNumber => 'Practising licence number';

  @override
  String get applyLicenseExpiry => 'Licence valid until';

  @override
  String get applyPickDate => 'Pick a date';

  @override
  String get applySave => 'Save details';

  @override
  String get applySaved => 'Details saved';

  @override
  String get applyRequired => 'Required';

  @override
  String get applyNameShort => 'Enter your full name';

  @override
  String get applyBioShort => 'Write at least 20 characters';

  @override
  String get applyPriceRange => 'Enter a fee between 5 and 200';

  @override
  String get applyExperienceRange => 'Enter a number between 0 and 50';

  @override
  String get applyLicenseExpired => 'The licence must be valid';

  @override
  String get applyLocked => 'Details can\'t be edited while under review.';

  @override
  String get supportChatRow => 'Chat with support';

  @override
  String get supportChatTitle => 'Support';

  @override
  String get supportPendingBanner =>
      'Waiting for the support team to accept — you can send up to 3 messages until then.';

  @override
  String get supportClosedBanner =>
      'This conversation was closed by the support team.';

  @override
  String get supportStartNew => 'Start a new conversation';

  @override
  String get supportEmptyTitle => 'Need help?';

  @override
  String get supportEmptyBody =>
      'Start a conversation with our support team and we\'ll get back to you soon.';

  @override
  String get supportLimitReached =>
      'Waiting for support to accept — you can send more after that';

  @override
  String get theme => 'Appearance';

  @override
  String get themeLight => 'Light';

  @override
  String get themeDark => 'Dark';

  @override
  String get themeSystem => 'Auto';
}
