import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_ar.dart';
import 'app_localizations_en.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('ar'),
    Locale('en'),
  ];

  /// No description provided for @appName.
  ///
  /// In en, this message translates to:
  /// **'Khutwa'**
  String get appName;

  /// No description provided for @navHome.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get navHome;

  /// No description provided for @navSearch.
  ///
  /// In en, this message translates to:
  /// **'Search'**
  String get navSearch;

  /// No description provided for @navBookings.
  ///
  /// In en, this message translates to:
  /// **'Bookings'**
  String get navBookings;

  /// No description provided for @navMe.
  ///
  /// In en, this message translates to:
  /// **'Me'**
  String get navMe;

  /// No description provided for @welcomeTitle.
  ///
  /// In en, this message translates to:
  /// **'Physiotherapy, at your door'**
  String get welcomeTitle;

  /// No description provided for @welcomeSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Licensed therapists visit you at home or online, and you pay cash after the session.'**
  String get welcomeSubtitle;

  /// No description provided for @getStarted.
  ///
  /// In en, this message translates to:
  /// **'Get started'**
  String get getStarted;

  /// No description provided for @continueAsGuest.
  ///
  /// In en, this message translates to:
  /// **'Continue as guest'**
  String get continueAsGuest;

  /// No description provided for @phoneEntryTitle.
  ///
  /// In en, this message translates to:
  /// **'Enter your mobile number'**
  String get phoneEntryTitle;

  /// No description provided for @phoneEntrySubtitle.
  ///
  /// In en, this message translates to:
  /// **'We\'ll send you a 6-digit code on WhatsApp or by text.'**
  String get phoneEntrySubtitle;

  /// No description provided for @sendCode.
  ///
  /// In en, this message translates to:
  /// **'Send code'**
  String get sendCode;

  /// No description provided for @otpTitle.
  ///
  /// In en, this message translates to:
  /// **'Enter the code'**
  String get otpTitle;

  /// No description provided for @otpSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Sent to'**
  String get otpSubtitle;

  /// No description provided for @resendCode.
  ///
  /// In en, this message translates to:
  /// **'Resend code'**
  String get resendCode;

  /// No description provided for @resendIn.
  ///
  /// In en, this message translates to:
  /// **'Resend in {time}'**
  String resendIn(String time);

  /// No description provided for @wrongCode.
  ///
  /// In en, this message translates to:
  /// **'Wrong code. Check the message and try again.'**
  String get wrongCode;

  /// No description provided for @confirm.
  ///
  /// In en, this message translates to:
  /// **'Confirm'**
  String get confirm;

  /// No description provided for @searchHint.
  ///
  /// In en, this message translates to:
  /// **'Search by condition or specialty'**
  String get searchHint;

  /// No description provided for @filters.
  ///
  /// In en, this message translates to:
  /// **'Filters'**
  String get filters;

  /// No description provided for @specialty.
  ///
  /// In en, this message translates to:
  /// **'Specialty'**
  String get specialty;

  /// No description provided for @gender.
  ///
  /// In en, this message translates to:
  /// **'Gender'**
  String get gender;

  /// No description provided for @sortBy.
  ///
  /// In en, this message translates to:
  /// **'Sort by'**
  String get sortBy;

  /// No description provided for @reset.
  ///
  /// In en, this message translates to:
  /// **'Reset'**
  String get reset;

  /// No description provided for @apply.
  ///
  /// In en, this message translates to:
  /// **'Apply'**
  String get apply;

  /// No description provided for @all.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get all;

  /// No description provided for @female.
  ///
  /// In en, this message translates to:
  /// **'Female'**
  String get female;

  /// No description provided for @male.
  ///
  /// In en, this message translates to:
  /// **'Male'**
  String get male;

  /// No description provided for @nearest.
  ///
  /// In en, this message translates to:
  /// **'Nearest'**
  String get nearest;

  /// No description provided for @topRated.
  ///
  /// In en, this message translates to:
  /// **'Top rated'**
  String get topRated;

  /// No description provided for @priceLowToHigh.
  ///
  /// In en, this message translates to:
  /// **'Price: low to high'**
  String get priceLowToHigh;

  /// No description provided for @noResults.
  ///
  /// In en, this message translates to:
  /// **'No therapists match your filters'**
  String get noResults;

  /// No description provided for @quickSpecialtiesTitle.
  ///
  /// In en, this message translates to:
  /// **'Browse by specialty'**
  String get quickSpecialtiesTitle;

  /// No description provided for @nearbyTherapists.
  ///
  /// In en, this message translates to:
  /// **'Therapists near you'**
  String get nearbyTherapists;

  /// No description provided for @viewOnMap.
  ///
  /// In en, this message translates to:
  /// **'View on map'**
  String get viewOnMap;

  /// No description provided for @yearsExp.
  ///
  /// In en, this message translates to:
  /// **'{years} yrs exp'**
  String yearsExp(int years);

  /// No description provided for @sessionsDone.
  ///
  /// In en, this message translates to:
  /// **'{count} sessions'**
  String sessionsDone(int count);

  /// No description provided for @kmAway.
  ///
  /// In en, this message translates to:
  /// **'{km} km away'**
  String kmAway(String km);

  /// No description provided for @about.
  ///
  /// In en, this message translates to:
  /// **'About'**
  String get about;

  /// No description provided for @reviews.
  ///
  /// In en, this message translates to:
  /// **'Reviews'**
  String get reviews;

  /// No description provided for @conditionsTreated.
  ///
  /// In en, this message translates to:
  /// **'Conditions treated'**
  String get conditionsTreated;

  /// No description provided for @bookSession.
  ///
  /// In en, this message translates to:
  /// **'Book session'**
  String get bookSession;

  /// No description provided for @sessionType.
  ///
  /// In en, this message translates to:
  /// **'Session type'**
  String get sessionType;

  /// No description provided for @homeVisit.
  ///
  /// In en, this message translates to:
  /// **'Home visit'**
  String get homeVisit;

  /// No description provided for @onlineSession.
  ///
  /// In en, this message translates to:
  /// **'Online'**
  String get onlineSession;

  /// No description provided for @chooseDay.
  ///
  /// In en, this message translates to:
  /// **'Choose a day'**
  String get chooseDay;

  /// No description provided for @chooseTime.
  ///
  /// In en, this message translates to:
  /// **'Choose a time'**
  String get chooseTime;

  /// No description provided for @deliveryAddress.
  ///
  /// In en, this message translates to:
  /// **'Address'**
  String get deliveryAddress;

  /// No description provided for @addNotes.
  ///
  /// In en, this message translates to:
  /// **'Notes for the therapist (optional)'**
  String get addNotes;

  /// No description provided for @notesHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. knee replacement 6 weeks ago. The lift works sometimes.'**
  String get notesHint;

  /// No description provided for @sessionFee.
  ///
  /// In en, this message translates to:
  /// **'Session fee'**
  String get sessionFee;

  /// No description provided for @transportFee.
  ///
  /// In en, this message translates to:
  /// **'Transport'**
  String get transportFee;

  /// No description provided for @discount.
  ///
  /// In en, this message translates to:
  /// **'Promo discount'**
  String get discount;

  /// No description provided for @total.
  ///
  /// In en, this message translates to:
  /// **'Total'**
  String get total;

  /// No description provided for @continueLabel.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get continueLabel;

  /// No description provided for @orderSummary.
  ///
  /// In en, this message translates to:
  /// **'Order summary'**
  String get orderSummary;

  /// No description provided for @paymentMethod.
  ///
  /// In en, this message translates to:
  /// **'Payment method'**
  String get paymentMethod;

  /// No description provided for @promoCode.
  ///
  /// In en, this message translates to:
  /// **'Promo code'**
  String get promoCode;

  /// No description provided for @applyPromo.
  ///
  /// In en, this message translates to:
  /// **'Apply'**
  String get applyPromo;

  /// No description provided for @promoApplied.
  ///
  /// In en, this message translates to:
  /// **'Promo applied'**
  String get promoApplied;

  /// No description provided for @policyNote.
  ///
  /// In en, this message translates to:
  /// **'By confirming, you agree to Khutwa\'s cancellation policy.'**
  String get policyNote;

  /// No description provided for @confirmAndPay.
  ///
  /// In en, this message translates to:
  /// **'Confirm booking'**
  String get confirmAndPay;

  /// No description provided for @bookingConfirmed.
  ///
  /// In en, this message translates to:
  /// **'Booking confirmed'**
  String get bookingConfirmed;

  /// No description provided for @bookingConfirmedSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Your therapist has been notified'**
  String get bookingConfirmedSubtitle;

  /// No description provided for @reference.
  ///
  /// In en, this message translates to:
  /// **'Reference'**
  String get reference;

  /// No description provided for @trackSession.
  ///
  /// In en, this message translates to:
  /// **'Track session'**
  String get trackSession;

  /// No description provided for @backToHome.
  ///
  /// In en, this message translates to:
  /// **'Back to home'**
  String get backToHome;

  /// No description provided for @arrivesIn.
  ///
  /// In en, this message translates to:
  /// **'Arrives in {minutes} min'**
  String arrivesIn(int minutes);

  /// No description provided for @stepConfirmed.
  ///
  /// In en, this message translates to:
  /// **'Booking confirmed'**
  String get stepConfirmed;

  /// No description provided for @stepOnTheWay.
  ///
  /// In en, this message translates to:
  /// **'On the way'**
  String get stepOnTheWay;

  /// No description provided for @stepArrived.
  ///
  /// In en, this message translates to:
  /// **'Session started'**
  String get stepArrived;

  /// No description provided for @stepComplete.
  ///
  /// In en, this message translates to:
  /// **'Session complete'**
  String get stepComplete;

  /// No description provided for @callTherapist.
  ///
  /// In en, this message translates to:
  /// **'Call'**
  String get callTherapist;

  /// No description provided for @chatTherapist.
  ///
  /// In en, this message translates to:
  /// **'Chat'**
  String get chatTherapist;

  /// No description provided for @cancelBooking.
  ///
  /// In en, this message translates to:
  /// **'Cancel booking'**
  String get cancelBooking;

  /// No description provided for @typeMessage.
  ///
  /// In en, this message translates to:
  /// **'Write a message…'**
  String get typeMessage;

  /// No description provided for @upcoming.
  ///
  /// In en, this message translates to:
  /// **'Upcoming'**
  String get upcoming;

  /// No description provided for @past.
  ///
  /// In en, this message translates to:
  /// **'Past'**
  String get past;

  /// No description provided for @track.
  ///
  /// In en, this message translates to:
  /// **'Track'**
  String get track;

  /// No description provided for @reschedule.
  ///
  /// In en, this message translates to:
  /// **'Reschedule'**
  String get reschedule;

  /// No description provided for @chat.
  ///
  /// In en, this message translates to:
  /// **'Chat'**
  String get chat;

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @rateSession.
  ///
  /// In en, this message translates to:
  /// **'Rate session'**
  String get rateSession;

  /// No description provided for @bookAgain.
  ///
  /// In en, this message translates to:
  /// **'Book again'**
  String get bookAgain;

  /// No description provided for @receipt.
  ///
  /// In en, this message translates to:
  /// **'Receipt'**
  String get receipt;

  /// No description provided for @noBookingsYet.
  ///
  /// In en, this message translates to:
  /// **'No bookings yet'**
  String get noBookingsYet;

  /// No description provided for @myProfile.
  ///
  /// In en, this message translates to:
  /// **'My profile'**
  String get myProfile;

  /// No description provided for @myAddresses.
  ///
  /// In en, this message translates to:
  /// **'My addresses'**
  String get myAddresses;

  /// No description provided for @paymentMethods.
  ///
  /// In en, this message translates to:
  /// **'Payment methods'**
  String get paymentMethods;

  /// No description provided for @documents.
  ///
  /// In en, this message translates to:
  /// **'Documents'**
  String get documents;

  /// No description provided for @family.
  ///
  /// In en, this message translates to:
  /// **'Family'**
  String get family;

  /// No description provided for @sessionHistory.
  ///
  /// In en, this message translates to:
  /// **'Session history'**
  String get sessionHistory;

  /// No description provided for @helpSupport.
  ///
  /// In en, this message translates to:
  /// **'Help & support'**
  String get helpSupport;

  /// No description provided for @notifications.
  ///
  /// In en, this message translates to:
  /// **'Notifications'**
  String get notifications;

  /// No description provided for @language.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get language;

  /// No description provided for @logout.
  ///
  /// In en, this message translates to:
  /// **'Log out'**
  String get logout;

  /// No description provided for @markAllRead.
  ///
  /// In en, this message translates to:
  /// **'Mark all as read'**
  String get markAllRead;

  /// No description provided for @noNotifications.
  ///
  /// In en, this message translates to:
  /// **'No notifications'**
  String get noNotifications;

  /// No description provided for @addFamilyMember.
  ///
  /// In en, this message translates to:
  /// **'Add family member'**
  String get addFamilyMember;

  /// No description provided for @bookForThem.
  ///
  /// In en, this message translates to:
  /// **'Book for them'**
  String get bookForThem;

  /// No description provided for @activePlan.
  ///
  /// In en, this message translates to:
  /// **'Active plan'**
  String get activePlan;

  /// No description provided for @noActivePlan.
  ///
  /// In en, this message translates to:
  /// **'No active plan'**
  String get noActivePlan;

  /// No description provided for @exerciseProgram.
  ///
  /// In en, this message translates to:
  /// **'Exercise program'**
  String get exerciseProgram;

  /// No description provided for @sessionsProgress.
  ///
  /// In en, this message translates to:
  /// **'Sessions'**
  String get sessionsProgress;

  /// No description provided for @streakDays.
  ///
  /// In en, this message translates to:
  /// **'Day streak'**
  String get streakDays;

  /// No description provided for @minutes.
  ///
  /// In en, this message translates to:
  /// **'Minutes'**
  String get minutes;

  /// No description provided for @todaysExercises.
  ///
  /// In en, this message translates to:
  /// **'Today\'s exercises'**
  String get todaysExercises;

  /// No description provided for @therapistNote.
  ///
  /// In en, this message translates to:
  /// **'{name}\'s note'**
  String therapistNote(String name);

  /// No description provided for @logDay.
  ///
  /// In en, this message translates to:
  /// **'Log today\'s progress'**
  String get logDay;

  /// No description provided for @loggedToday.
  ///
  /// In en, this message translates to:
  /// **'Logged for today'**
  String get loggedToday;

  /// No description provided for @rateThisSession.
  ///
  /// In en, this message translates to:
  /// **'Rate this session'**
  String get rateThisSession;

  /// No description provided for @yourRating.
  ///
  /// In en, this message translates to:
  /// **'Your rating'**
  String get yourRating;

  /// No description provided for @addComment.
  ///
  /// In en, this message translates to:
  /// **'Add a comment (optional)'**
  String get addComment;

  /// No description provided for @submit.
  ///
  /// In en, this message translates to:
  /// **'Submit'**
  String get submit;

  /// No description provided for @selectProvider.
  ///
  /// In en, this message translates to:
  /// **'Select a therapist'**
  String get selectProvider;

  /// No description provided for @toastReceiptSent.
  ///
  /// In en, this message translates to:
  /// **'Receipt sent to your email'**
  String get toastReceiptSent;

  /// No description provided for @toastRescheduleSoon.
  ///
  /// In en, this message translates to:
  /// **'Rescheduling is coming soon'**
  String get toastRescheduleSoon;

  /// No description provided for @toastCancelled.
  ///
  /// In en, this message translates to:
  /// **'Booking cancelled'**
  String get toastCancelled;

  /// No description provided for @toastLoggedOut.
  ///
  /// In en, this message translates to:
  /// **'Logged out'**
  String get toastLoggedOut;

  /// No description provided for @map.
  ///
  /// In en, this message translates to:
  /// **'Map'**
  String get map;

  /// No description provided for @viewProfile.
  ///
  /// In en, this message translates to:
  /// **'View profile'**
  String get viewProfile;

  /// No description provided for @roleTitle.
  ///
  /// In en, this message translates to:
  /// **'How will you use Khutwa?'**
  String get roleTitle;

  /// No description provided for @roleSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Choose what fits you and we\'ll set the app up for you.'**
  String get roleSubtitle;

  /// No description provided for @rolePatient.
  ///
  /// In en, this message translates to:
  /// **'I\'m a patient'**
  String get rolePatient;

  /// No description provided for @rolePatientMeta.
  ///
  /// In en, this message translates to:
  /// **'Book visits and follow your sessions and home plan.'**
  String get rolePatientMeta;

  /// No description provided for @roleProvider.
  ///
  /// In en, this message translates to:
  /// **'I\'m a therapist'**
  String get roleProvider;

  /// No description provided for @roleProviderMeta.
  ///
  /// In en, this message translates to:
  /// **'Manage your schedule, visits and earnings.'**
  String get roleProviderMeta;

  /// No description provided for @roleMismatchPatient.
  ///
  /// In en, this message translates to:
  /// **'This account is registered as a therapist — choose \"I\'m a therapist\" to log in.'**
  String get roleMismatchPatient;

  /// No description provided for @roleMismatchTherapist.
  ///
  /// In en, this message translates to:
  /// **'This account is registered as a patient — choose \"I\'m a patient\" to log in.'**
  String get roleMismatchTherapist;

  /// No description provided for @signInTitle.
  ///
  /// In en, this message translates to:
  /// **'Sign in'**
  String get signInTitle;

  /// No description provided for @signInSubtitlePatient.
  ///
  /// In en, this message translates to:
  /// **'Sign in in one step. We\'ll only ask for your phone number later, before your first booking.'**
  String get signInSubtitlePatient;

  /// No description provided for @signInSubtitleTherapist.
  ///
  /// In en, this message translates to:
  /// **'Sign in in one step. We\'ll only ask for your phone number later, before you send your application.'**
  String get signInSubtitleTherapist;

  /// No description provided for @continueWithGoogle.
  ///
  /// In en, this message translates to:
  /// **'Continue with Google'**
  String get continueWithGoogle;

  /// No description provided for @continueWithApple.
  ///
  /// In en, this message translates to:
  /// **'Continue with Apple'**
  String get continueWithApple;

  /// No description provided for @appleSignInFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t sign in with Apple. Please try again.'**
  String get appleSignInFailed;

  /// No description provided for @continueWithPhone.
  ///
  /// In en, this message translates to:
  /// **'Continue with phone number'**
  String get continueWithPhone;

  /// No description provided for @orDivider.
  ///
  /// In en, this message translates to:
  /// **'or'**
  String get orDivider;

  /// No description provided for @googleSignInFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t sign in with Google. Please try again.'**
  String get googleSignInFailed;

  /// No description provided for @verifyPhoneTitle.
  ///
  /// In en, this message translates to:
  /// **'Confirm your phone number'**
  String get verifyPhoneTitle;

  /// No description provided for @verifyPhoneBodyBooking.
  ///
  /// In en, this message translates to:
  /// **'One last step before booking: your therapist needs a confirmed number to reach you on the day of the visit.'**
  String get verifyPhoneBodyBooking;

  /// No description provided for @verifyPhoneBodyApply.
  ///
  /// In en, this message translates to:
  /// **'One last step before sending: the Khutwa team needs a confirmed number to contact you about your application.'**
  String get verifyPhoneBodyApply;

  /// No description provided for @phoneTaken.
  ///
  /// In en, this message translates to:
  /// **'This number is linked to another Khutwa account. Log out and sign in with your phone number instead.'**
  String get phoneTaken;

  /// No description provided for @phoneVerifiedToast.
  ///
  /// In en, this message translates to:
  /// **'Phone number confirmed'**
  String get phoneVerifiedToast;

  /// No description provided for @phoneNotAdded.
  ///
  /// In en, this message translates to:
  /// **'No phone number yet'**
  String get phoneNotAdded;

  /// No description provided for @addPhone.
  ///
  /// In en, this message translates to:
  /// **'Add number'**
  String get addPhone;

  /// No description provided for @deleteAccount.
  ///
  /// In en, this message translates to:
  /// **'Delete account'**
  String get deleteAccount;

  /// No description provided for @deleteAccountTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete your account permanently?'**
  String get deleteAccountTitle;

  /// No description provided for @deleteAccountBody.
  ///
  /// In en, this message translates to:
  /// **'Your name, number, email, addresses, family members, chats, notifications and files will be permanently deleted and can\'t be recovered. Past session records are kept anonymized for accounting only.'**
  String get deleteAccountBody;

  /// No description provided for @deleteAccountConfirm.
  ///
  /// In en, this message translates to:
  /// **'Delete permanently'**
  String get deleteAccountConfirm;

  /// No description provided for @deleteAccountDone.
  ///
  /// In en, this message translates to:
  /// **'Your account was deleted'**
  String get deleteAccountDone;

  /// No description provided for @photoSectionTitle.
  ///
  /// In en, this message translates to:
  /// **'Your profile photo'**
  String get photoSectionTitle;

  /// No description provided for @photoStatusNone.
  ///
  /// In en, this message translates to:
  /// **'No photo yet — a photo builds patients\' trust'**
  String get photoStatusNone;

  /// No description provided for @photoStatusPending.
  ///
  /// In en, this message translates to:
  /// **'Waiting for the Khutwa team\'s approval'**
  String get photoStatusPending;

  /// No description provided for @photoStatusLive.
  ///
  /// In en, this message translates to:
  /// **'Shown to patients on your profile'**
  String get photoStatusLive;

  /// No description provided for @photoStatusRejected.
  ///
  /// In en, this message translates to:
  /// **'Your last photo wasn\'t approved'**
  String get photoStatusRejected;

  /// No description provided for @photoGuidelines.
  ///
  /// In en, this message translates to:
  /// **'A professional photo patients will see:\n• Your face clearly visible, facing the camera\n• A plain, light background and good lighting\n• Professional clothing (scrubs or formal wear)\n• No filters, sunglasses or other people'**
  String get photoGuidelines;

  /// No description provided for @photoUpload.
  ///
  /// In en, this message translates to:
  /// **'Add photo'**
  String get photoUpload;

  /// No description provided for @photoChange.
  ///
  /// In en, this message translates to:
  /// **'Change photo'**
  String get photoChange;

  /// No description provided for @photoTake.
  ///
  /// In en, this message translates to:
  /// **'Take a photo'**
  String get photoTake;

  /// No description provided for @photoGallery.
  ///
  /// In en, this message translates to:
  /// **'Choose from gallery'**
  String get photoGallery;

  /// No description provided for @photoPickFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t open the photo, please try again'**
  String get photoPickFailed;

  /// No description provided for @photoConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Send this photo for review?'**
  String get photoConfirmTitle;

  /// No description provided for @photoConfirmSend.
  ///
  /// In en, this message translates to:
  /// **'Send for review'**
  String get photoConfirmSend;

  /// No description provided for @photoPickAnother.
  ///
  /// In en, this message translates to:
  /// **'Choose another'**
  String get photoPickAnother;

  /// No description provided for @photoSent.
  ///
  /// In en, this message translates to:
  /// **'Photo sent — it will show to patients once the Khutwa team approves it'**
  String get photoSent;

  /// No description provided for @providerBrand.
  ///
  /// In en, this message translates to:
  /// **'Khutwa'**
  String get providerBrand;

  /// No description provided for @providerForTherapists.
  ///
  /// In en, this message translates to:
  /// **'FOR THERAPISTS'**
  String get providerForTherapists;

  /// No description provided for @providerGreeting.
  ///
  /// In en, this message translates to:
  /// **'Good morning'**
  String get providerGreeting;

  /// No description provided for @providerMeName.
  ///
  /// In en, this message translates to:
  /// **'Dr. Lian Al-Haddad'**
  String get providerMeName;

  /// No description provided for @providerMeInitials.
  ///
  /// In en, this message translates to:
  /// **'LH'**
  String get providerMeInitials;

  /// No description provided for @providerMeSpec.
  ///
  /// In en, this message translates to:
  /// **'Sports injuries & knee rehab — licensed'**
  String get providerMeSpec;

  /// No description provided for @providerVerified.
  ///
  /// In en, this message translates to:
  /// **'Verified'**
  String get providerVerified;

  /// No description provided for @providerAvailOn.
  ///
  /// In en, this message translates to:
  /// **'Accepting requests'**
  String get providerAvailOn;

  /// No description provided for @providerAvailOff.
  ///
  /// In en, this message translates to:
  /// **'Not available today'**
  String get providerAvailOff;

  /// No description provided for @providerAvailOnMeta.
  ///
  /// In en, this message translates to:
  /// **'New booking requests reach you as they come in'**
  String get providerAvailOnMeta;

  /// No description provided for @providerAvailOffMeta.
  ///
  /// In en, this message translates to:
  /// **'No new requests will reach you until you switch back on'**
  String get providerAvailOffMeta;

  /// No description provided for @providerStatVisits.
  ///
  /// In en, this message translates to:
  /// **'Visits today'**
  String get providerStatVisits;

  /// No description provided for @providerStatHours.
  ///
  /// In en, this message translates to:
  /// **'Hours booked'**
  String get providerStatHours;

  /// No description provided for @providerStatToday.
  ///
  /// In en, this message translates to:
  /// **'Earned today'**
  String get providerStatToday;

  /// No description provided for @providerNewRequests.
  ///
  /// In en, this message translates to:
  /// **'New requests'**
  String get providerNewRequests;

  /// No description provided for @providerAccept.
  ///
  /// In en, this message translates to:
  /// **'Accept'**
  String get providerAccept;

  /// No description provided for @providerDecline.
  ///
  /// In en, this message translates to:
  /// **'Decline'**
  String get providerDecline;

  /// No description provided for @providerTodaySchedule.
  ///
  /// In en, this message translates to:
  /// **'Today\'s schedule'**
  String get providerTodaySchedule;

  /// No description provided for @providerWeek.
  ///
  /// In en, this message translates to:
  /// **'Week'**
  String get providerWeek;

  /// No description provided for @providerGapTitle.
  ///
  /// In en, this message translates to:
  /// **'You have a 3:00–4:00 gap'**
  String get providerGapTitle;

  /// No description provided for @providerGapSub.
  ///
  /// In en, this message translates to:
  /// **'Open it for instant booking to pick up one more visit'**
  String get providerGapSub;

  /// No description provided for @providerOpen.
  ///
  /// In en, this message translates to:
  /// **'Open'**
  String get providerOpen;

  /// No description provided for @providerStEnRoute.
  ///
  /// In en, this message translates to:
  /// **'En route'**
  String get providerStEnRoute;

  /// No description provided for @providerStNext.
  ///
  /// In en, this message translates to:
  /// **'Next'**
  String get providerStNext;

  /// No description provided for @providerStDone.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get providerStDone;

  /// No description provided for @providerVisitDetails.
  ///
  /// In en, this message translates to:
  /// **'Visit details'**
  String get providerVisitDetails;

  /// No description provided for @providerPatientNote.
  ///
  /// In en, this message translates to:
  /// **'Patient note'**
  String get providerPatientNote;

  /// No description provided for @providerAttachments.
  ///
  /// In en, this message translates to:
  /// **'Attachments'**
  String get providerAttachments;

  /// No description provided for @providerNavigate.
  ///
  /// In en, this message translates to:
  /// **'Navigate'**
  String get providerNavigate;

  /// No description provided for @providerReschedule.
  ///
  /// In en, this message translates to:
  /// **'Reschedule'**
  String get providerReschedule;

  /// No description provided for @providerStartSession.
  ///
  /// In en, this message translates to:
  /// **'Start session'**
  String get providerStartSession;

  /// No description provided for @providerArrived.
  ///
  /// In en, this message translates to:
  /// **'I have arrived'**
  String get providerArrived;

  /// No description provided for @providerRowPatient.
  ///
  /// In en, this message translates to:
  /// **'Patient'**
  String get providerRowPatient;

  /// No description provided for @providerRowCondition.
  ///
  /// In en, this message translates to:
  /// **'Condition'**
  String get providerRowCondition;

  /// No description provided for @providerRowSession.
  ///
  /// In en, this message translates to:
  /// **'Session'**
  String get providerRowSession;

  /// No description provided for @providerRowAddress.
  ///
  /// In en, this message translates to:
  /// **'Address'**
  String get providerRowAddress;

  /// No description provided for @providerRowFee.
  ///
  /// In en, this message translates to:
  /// **'Your fee'**
  String get providerRowFee;

  /// No description provided for @providerRowPay.
  ///
  /// In en, this message translates to:
  /// **'Payment'**
  String get providerRowPay;

  /// No description provided for @providerSessionInProgress.
  ///
  /// In en, this message translates to:
  /// **'Session in progress'**
  String get providerSessionInProgress;

  /// No description provided for @providerElapsed.
  ///
  /// In en, this message translates to:
  /// **'TIME ELAPSED'**
  String get providerElapsed;

  /// No description provided for @providerProtocol.
  ///
  /// In en, this message translates to:
  /// **'Session protocol'**
  String get providerProtocol;

  /// No description provided for @providerPainScore.
  ///
  /// In en, this message translates to:
  /// **'Pain score after session'**
  String get providerPainScore;

  /// No description provided for @providerSessionNotes.
  ///
  /// In en, this message translates to:
  /// **'Session notes'**
  String get providerSessionNotes;

  /// No description provided for @providerNotesPh.
  ///
  /// In en, this message translates to:
  /// **'e.g. Clear improvement in range of motion, reduce loading next session.'**
  String get providerNotesPh;

  /// No description provided for @providerEndSession.
  ///
  /// In en, this message translates to:
  /// **'End session'**
  String get providerEndSession;

  /// No description provided for @providerEndHint.
  ///
  /// In en, this message translates to:
  /// **'Ending opens the home plan and fee collection'**
  String get providerEndHint;

  /// No description provided for @providerWrapTitle.
  ///
  /// In en, this message translates to:
  /// **'Session complete'**
  String get providerWrapTitle;

  /// No description provided for @providerWrapSub.
  ///
  /// In en, this message translates to:
  /// **'Pick the home plan and confirm how the fee was collected — the patient sees the plan in their app.'**
  String get providerWrapSub;

  /// No description provided for @providerWrapDuration.
  ///
  /// In en, this message translates to:
  /// **'Duration'**
  String get providerWrapDuration;

  /// No description provided for @providerWrapExercises.
  ///
  /// In en, this message translates to:
  /// **'Exercises done'**
  String get providerWrapExercises;

  /// No description provided for @providerWrapPain.
  ///
  /// In en, this message translates to:
  /// **'Pain after session'**
  String get providerWrapPain;

  /// No description provided for @providerWrapNext.
  ///
  /// In en, this message translates to:
  /// **'Next session'**
  String get providerWrapNext;

  /// No description provided for @providerHomePlan.
  ///
  /// In en, this message translates to:
  /// **'Home plan'**
  String get providerHomePlan;

  /// No description provided for @providerCollect.
  ///
  /// In en, this message translates to:
  /// **'Fee collection'**
  String get providerCollect;

  /// No description provided for @providerCollectCash.
  ///
  /// In en, this message translates to:
  /// **'Cash received'**
  String get providerCollectCash;

  /// No description provided for @providerCollectCashMeta.
  ///
  /// In en, this message translates to:
  /// **'{amount} JOD collected in person'**
  String providerCollectCashMeta(int amount);

  /// No description provided for @providerCollectApp.
  ///
  /// In en, this message translates to:
  /// **'Charge via app'**
  String get providerCollectApp;

  /// No description provided for @providerCollectAppMeta.
  ///
  /// In en, this message translates to:
  /// **'Charged to the patient\'s card'**
  String get providerCollectAppMeta;

  /// No description provided for @providerSendPlan.
  ///
  /// In en, this message translates to:
  /// **'Send plan & close visit'**
  String get providerSendPlan;

  /// No description provided for @providerSchedule.
  ///
  /// In en, this message translates to:
  /// **'Schedule'**
  String get providerSchedule;

  /// No description provided for @providerBlockTime.
  ///
  /// In en, this message translates to:
  /// **'Block time'**
  String get providerBlockTime;

  /// No description provided for @providerFree.
  ///
  /// In en, this message translates to:
  /// **'Open slot'**
  String get providerFree;

  /// No description provided for @providerBlocked.
  ///
  /// In en, this message translates to:
  /// **'Blocked'**
  String get providerBlocked;

  /// No description provided for @providerEarnings.
  ///
  /// In en, this message translates to:
  /// **'Earnings'**
  String get providerEarnings;

  /// No description provided for @providerThisMonth.
  ///
  /// In en, this message translates to:
  /// **'This month'**
  String get providerThisMonth;

  /// No description provided for @providerGrowth.
  ///
  /// In en, this message translates to:
  /// **'+18% vs Aug'**
  String get providerGrowth;

  /// No description provided for @providerEarnSessions.
  ///
  /// In en, this message translates to:
  /// **'Sessions this month'**
  String get providerEarnSessions;

  /// No description provided for @providerEarnAvg.
  ///
  /// In en, this message translates to:
  /// **'Average per session'**
  String get providerEarnAvg;

  /// No description provided for @providerPayoutTitle.
  ///
  /// In en, this message translates to:
  /// **'Available to withdraw'**
  String get providerPayoutTitle;

  /// No description provided for @providerPayoutSub.
  ///
  /// In en, this message translates to:
  /// **'Bank transfer lands within one business day'**
  String get providerPayoutSub;

  /// No description provided for @providerWithdraw.
  ///
  /// In en, this message translates to:
  /// **'Withdraw'**
  String get providerWithdraw;

  /// No description provided for @providerRecentPayments.
  ///
  /// In en, this message translates to:
  /// **'Recent payments'**
  String get providerRecentPayments;

  /// No description provided for @providerPaidCash.
  ///
  /// In en, this message translates to:
  /// **'Cash'**
  String get providerPaidCash;

  /// No description provided for @providerPaidCard.
  ///
  /// In en, this message translates to:
  /// **'Card'**
  String get providerPaidCard;

  /// No description provided for @providerPending.
  ///
  /// In en, this message translates to:
  /// **'Pending'**
  String get providerPending;

  /// No description provided for @providerSettled.
  ///
  /// In en, this message translates to:
  /// **'Settled'**
  String get providerSettled;

  /// No description provided for @providerMyProfile.
  ///
  /// In en, this message translates to:
  /// **'My profile'**
  String get providerMyProfile;

  /// No description provided for @providerStatRating.
  ///
  /// In en, this message translates to:
  /// **'Rating'**
  String get providerStatRating;

  /// No description provided for @providerStatTotal.
  ///
  /// In en, this message translates to:
  /// **'Home sessions'**
  String get providerStatTotal;

  /// No description provided for @providerStatAccept.
  ///
  /// In en, this message translates to:
  /// **'Accept rate'**
  String get providerStatAccept;

  /// No description provided for @providerLanguage.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get providerLanguage;

  /// No description provided for @providerLanguageMeta.
  ///
  /// In en, this message translates to:
  /// **'عربي / English'**
  String get providerLanguageMeta;

  /// No description provided for @providerRowAvail.
  ///
  /// In en, this message translates to:
  /// **'Availability hours'**
  String get providerRowAvail;

  /// No description provided for @providerRowAvailM.
  ///
  /// In en, this message translates to:
  /// **'Sat–Thu, 9 AM–9 PM'**
  String get providerRowAvailM;

  /// No description provided for @providerRowZone.
  ///
  /// In en, this message translates to:
  /// **'Service area'**
  String get providerRowZone;

  /// No description provided for @providerRowZoneM.
  ///
  /// In en, this message translates to:
  /// **'8 km from Khalda — 6 districts'**
  String get providerRowZoneM;

  /// No description provided for @providerRowSpec.
  ///
  /// In en, this message translates to:
  /// **'Specialties'**
  String get providerRowSpec;

  /// No description provided for @providerRowSpecM.
  ///
  /// In en, this message translates to:
  /// **'5 approved conditions'**
  String get providerRowSpecM;

  /// No description provided for @providerRowLicense.
  ///
  /// In en, this message translates to:
  /// **'Licence & certificates'**
  String get providerRowLicense;

  /// No description provided for @providerRowLicenseM.
  ///
  /// In en, this message translates to:
  /// **'Valid until 2028'**
  String get providerRowLicenseM;

  /// No description provided for @providerRowBank.
  ///
  /// In en, this message translates to:
  /// **'Bank account'**
  String get providerRowBank;

  /// No description provided for @providerRowBankM.
  ///
  /// In en, this message translates to:
  /// **'Arab Bank ••7723'**
  String get providerRowBankM;

  /// No description provided for @providerRowHelp.
  ///
  /// In en, this message translates to:
  /// **'Help & support'**
  String get providerRowHelp;

  /// No description provided for @providerRowHelpM.
  ///
  /// In en, this message translates to:
  /// **'Therapist team — 8 AM–10 PM'**
  String get providerRowHelpM;

  /// No description provided for @providerAutoAccept.
  ///
  /// In en, this message translates to:
  /// **'Auto-accept requests'**
  String get providerAutoAccept;

  /// No description provided for @providerAutoAcceptMeta.
  ///
  /// In en, this message translates to:
  /// **'Accepts requests matching your area and specialty'**
  String get providerAutoAcceptMeta;

  /// No description provided for @providerVersion.
  ///
  /// In en, this message translates to:
  /// **'Khutwa for Therapists — version 1.4.0'**
  String get providerVersion;

  /// No description provided for @providerNotifications.
  ///
  /// In en, this message translates to:
  /// **'Notifications'**
  String get providerNotifications;

  /// No description provided for @providerTabToday.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get providerTabToday;

  /// No description provided for @providerTabSchedule.
  ///
  /// In en, this message translates to:
  /// **'Schedule'**
  String get providerTabSchedule;

  /// No description provided for @providerTabEarnings.
  ///
  /// In en, this message translates to:
  /// **'Earnings'**
  String get providerTabEarnings;

  /// No description provided for @providerTabMe.
  ///
  /// In en, this message translates to:
  /// **'Profile'**
  String get providerTabMe;

  /// No description provided for @providerTGap.
  ///
  /// In en, this message translates to:
  /// **'The gap is now open for instant booking'**
  String get providerTGap;

  /// No description provided for @providerTCall.
  ///
  /// In en, this message translates to:
  /// **'Calling the patient…'**
  String get providerTCall;

  /// No description provided for @providerTNav.
  ///
  /// In en, this message translates to:
  /// **'Opening navigation — 3.2 km, 14 min'**
  String get providerTNav;

  /// No description provided for @providerTResched.
  ///
  /// In en, this message translates to:
  /// **'Reschedule request sent to the patient'**
  String get providerTResched;

  /// No description provided for @providerTAccept.
  ///
  /// In en, this message translates to:
  /// **'Request accepted and added to your schedule'**
  String get providerTAccept;

  /// No description provided for @providerTDecline.
  ///
  /// In en, this message translates to:
  /// **'Request declined — it will pass to another therapist'**
  String get providerTDecline;

  /// No description provided for @providerTArrived.
  ///
  /// In en, this message translates to:
  /// **'Arrival recorded — the patient has been notified'**
  String get providerTArrived;

  /// No description provided for @providerTWrap.
  ///
  /// In en, this message translates to:
  /// **'Visit closed — home plan saved for the patient'**
  String get providerTWrap;

  /// No description provided for @providerTBlock.
  ///
  /// In en, this message translates to:
  /// **'Pick the period you want to block'**
  String get providerTBlock;

  /// No description provided for @providerTPayout.
  ///
  /// In en, this message translates to:
  /// **'Transferring 185 JOD to Arab Bank ••7723'**
  String get providerTPayout;

  /// No description provided for @providerTFile.
  ///
  /// In en, this message translates to:
  /// **'Opening attachment'**
  String get providerTFile;

  /// No description provided for @providerTRow.
  ///
  /// In en, this message translates to:
  /// **'This setting opens its own screen'**
  String get providerTRow;

  /// No description provided for @providerPainNone.
  ///
  /// In en, this message translates to:
  /// **'No pain'**
  String get providerPainNone;

  /// No description provided for @providerPainMild.
  ///
  /// In en, this message translates to:
  /// **'Mild — normal after strengthening'**
  String get providerPainMild;

  /// No description provided for @providerPainMod.
  ///
  /// In en, this message translates to:
  /// **'Moderate — reduce loading'**
  String get providerPainMod;

  /// No description provided for @providerPainHigh.
  ///
  /// In en, this message translates to:
  /// **'Severe — reassess'**
  String get providerPainHigh;

  /// No description provided for @providerMoneyJod.
  ///
  /// In en, this message translates to:
  /// **'{amount} JOD'**
  String providerMoneyJod(int amount);

  /// No description provided for @providerStLive.
  ///
  /// In en, this message translates to:
  /// **'In progress'**
  String get providerStLive;

  /// No description provided for @providerNoVisitsToday.
  ///
  /// In en, this message translates to:
  /// **'No visits scheduled for today'**
  String get providerNoVisitsToday;

  /// No description provided for @providerNoVisitsDay.
  ///
  /// In en, this message translates to:
  /// **'No visits on this day'**
  String get providerNoVisitsDay;

  /// No description provided for @providerNoPayments.
  ///
  /// In en, this message translates to:
  /// **'No payments yet'**
  String get providerNoPayments;

  /// No description provided for @providerNoNotifications.
  ///
  /// In en, this message translates to:
  /// **'No notifications yet'**
  String get providerNoNotifications;

  /// No description provided for @providerNoExercises.
  ///
  /// In en, this message translates to:
  /// **'No exercises available'**
  String get providerNoExercises;

  /// No description provided for @providerNoAttachments.
  ///
  /// In en, this message translates to:
  /// **'No attachments'**
  String get providerNoAttachments;

  /// No description provided for @providerPendingAmount.
  ///
  /// In en, this message translates to:
  /// **'{amount} JOD pending settlement'**
  String providerPendingAmount(int amount);

  /// No description provided for @providerWeeksAgo.
  ///
  /// In en, this message translates to:
  /// **'{n}w'**
  String providerWeeksAgo(int n);

  /// No description provided for @providerThisWeek.
  ///
  /// In en, this message translates to:
  /// **'This wk'**
  String get providerThisWeek;

  /// No description provided for @providerRetry.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get providerRetry;

  /// No description provided for @roleLockNote.
  ///
  /// In en, this message translates to:
  /// **'This choice is fixed for this account and can\'t be changed later.'**
  String get roleLockNote;

  /// No description provided for @verifyCode.
  ///
  /// In en, this message translates to:
  /// **'Verify'**
  String get verifyCode;

  /// No description provided for @phoneLabel.
  ///
  /// In en, this message translates to:
  /// **'Mobile number'**
  String get phoneLabel;

  /// No description provided for @phoneHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. 7X XXX XXXX · without the leading zero'**
  String get phoneHint;

  /// No description provided for @phoneInvalid.
  ///
  /// In en, this message translates to:
  /// **'Enter a 9-digit Jordanian mobile number starting with 7.'**
  String get phoneInvalid;

  /// No description provided for @termsPrefix.
  ///
  /// In en, this message translates to:
  /// **'By continuing you agree to the '**
  String get termsPrefix;

  /// No description provided for @termsLink.
  ///
  /// In en, this message translates to:
  /// **'Terms'**
  String get termsLink;

  /// No description provided for @termsAnd.
  ///
  /// In en, this message translates to:
  /// **' and '**
  String get termsAnd;

  /// No description provided for @privacyLink.
  ///
  /// In en, this message translates to:
  /// **'Privacy Policy'**
  String get privacyLink;

  /// No description provided for @editPhone.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get editPhone;

  /// No description provided for @upcomingSession.
  ///
  /// In en, this message translates to:
  /// **'Your next session'**
  String get upcomingSession;

  /// No description provided for @seeAll.
  ///
  /// In en, this message translates to:
  /// **'See all'**
  String get seeAll;

  /// No description provided for @greetingMorning.
  ///
  /// In en, this message translates to:
  /// **'Good morning'**
  String get greetingMorning;

  /// No description provided for @greetingEvening.
  ///
  /// In en, this message translates to:
  /// **'Good evening'**
  String get greetingEvening;

  /// No description provided for @guest.
  ///
  /// In en, this message translates to:
  /// **'Guest'**
  String get guest;

  /// No description provided for @allSpecialties.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get allSpecialties;

  /// No description provided for @noTherapistsYet.
  ///
  /// In en, this message translates to:
  /// **'No therapists yet'**
  String get noTherapistsYet;

  /// No description provided for @noTherapistsYetBody.
  ///
  /// In en, this message translates to:
  /// **'Top-rated therapists will show here as soon as they are available in your area.'**
  String get noTherapistsYetBody;

  /// No description provided for @filterTitle.
  ///
  /// In en, this message translates to:
  /// **'Filter results'**
  String get filterTitle;

  /// No description provided for @therapistGender.
  ///
  /// In en, this message translates to:
  /// **'Therapist gender'**
  String get therapistGender;

  /// No description provided for @sortNearestFirst.
  ///
  /// In en, this message translates to:
  /// **'Nearest first'**
  String get sortNearestFirst;

  /// No description provided for @sortTopRatedFirst.
  ///
  /// In en, this message translates to:
  /// **'Top rated'**
  String get sortTopRatedFirst;

  /// No description provided for @sortCheapestFirst.
  ///
  /// In en, this message translates to:
  /// **'Lowest price'**
  String get sortCheapestFirst;

  /// No description provided for @therapistCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{No therapists} =1{1 therapist} other{{count} therapists}}'**
  String therapistCount(int count);

  /// No description provided for @applyWithCount.
  ///
  /// In en, this message translates to:
  /// **'Apply · {results}'**
  String applyWithCount(String results);

  /// No description provided for @showMap.
  ///
  /// In en, this message translates to:
  /// **'Show map'**
  String get showMap;

  /// No description provided for @showList.
  ///
  /// In en, this message translates to:
  /// **'Show list'**
  String get showList;

  /// No description provided for @noMatchTitle.
  ///
  /// In en, this message translates to:
  /// **'No therapists match your choices'**
  String get noMatchTitle;

  /// No description provided for @noMatchBody.
  ///
  /// In en, this message translates to:
  /// **'Try another word, or remove some filters to see more results.'**
  String get noMatchBody;

  /// No description provided for @resetFilters.
  ///
  /// In en, this message translates to:
  /// **'Reset filters'**
  String get resetFilters;

  /// No description provided for @femaleTherapist.
  ///
  /// In en, this message translates to:
  /// **'Female therapist'**
  String get femaleTherapist;

  /// No description provided for @maleTherapist.
  ///
  /// In en, this message translates to:
  /// **'Male therapist'**
  String get maleTherapist;

  /// No description provided for @clearSearch.
  ///
  /// In en, this message translates to:
  /// **'Clear search'**
  String get clearSearch;

  /// No description provided for @loadErrorTitle.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load therapists'**
  String get loadErrorTitle;

  /// No description provided for @loadErrorBody.
  ///
  /// In en, this message translates to:
  /// **'Check your connection and try again.'**
  String get loadErrorBody;

  /// No description provided for @mapEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No therapists available in this area'**
  String get mapEmptyTitle;

  /// No description provided for @mapEmptyBody.
  ///
  /// In en, this message translates to:
  /// **'We cover most of Amman for now. Try an online session, or move the map to a nearby area.'**
  String get mapEmptyBody;

  /// No description provided for @widenSearch.
  ///
  /// In en, this message translates to:
  /// **'Widen search'**
  String get widenSearch;

  /// No description provided for @locateMe.
  ///
  /// In en, this message translates to:
  /// **'Locate me'**
  String get locateMe;

  /// No description provided for @licensedVerified.
  ///
  /// In en, this message translates to:
  /// **'Licensed by the Ministry of Health · Verified'**
  String get licensedVerified;

  /// No description provided for @ratingsCount.
  ///
  /// In en, this message translates to:
  /// **'{count} ratings'**
  String ratingsCount(int count);

  /// No description provided for @yearsExperience.
  ///
  /// In en, this message translates to:
  /// **'Years of experience'**
  String get yearsExperience;

  /// No description provided for @homeSessions.
  ///
  /// In en, this message translates to:
  /// **'Home sessions'**
  String get homeSessions;

  /// No description provided for @sessionMinutes.
  ///
  /// In en, this message translates to:
  /// **'Session · {minutes} min'**
  String sessionMinutes(int minutes);

  /// No description provided for @saveTherapist.
  ///
  /// In en, this message translates to:
  /// **'Save therapist'**
  String get saveTherapist;

  /// No description provided for @profileLoadError.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load this profile'**
  String get profileLoadError;

  /// No description provided for @noReviewsYet.
  ///
  /// In en, this message translates to:
  /// **'No reviews yet'**
  String get noReviewsYet;

  /// No description provided for @bookWith.
  ///
  /// In en, this message translates to:
  /// **'Book with {name}'**
  String bookWith(String name);

  /// No description provided for @stepOf.
  ///
  /// In en, this message translates to:
  /// **'Step {step} of {total}'**
  String stepOf(int step, int total);

  /// No description provided for @plusTransport.
  ///
  /// In en, this message translates to:
  /// **'+ transport {fee}'**
  String plusTransport(String fee);

  /// No description provided for @addressTitle.
  ///
  /// In en, this message translates to:
  /// **'Address'**
  String get addressTitle;

  /// No description provided for @addNewAddress.
  ///
  /// In en, this message translates to:
  /// **'Add a new address'**
  String get addNewAddress;

  /// No description provided for @dayTitle.
  ///
  /// In en, this message translates to:
  /// **'Day'**
  String get dayTitle;

  /// No description provided for @timeFor.
  ///
  /// In en, this message translates to:
  /// **'Time · {day}'**
  String timeFor(String day);

  /// No description provided for @sessionLength.
  ///
  /// In en, this message translates to:
  /// **'{minutes}-minute session'**
  String sessionLength(int minutes);

  /// No description provided for @bookingFor.
  ///
  /// In en, this message translates to:
  /// **'Booking for'**
  String get bookingFor;

  /// No description provided for @forMe.
  ///
  /// In en, this message translates to:
  /// **'Me'**
  String get forMe;

  /// No description provided for @forFamily.
  ///
  /// In en, this message translates to:
  /// **'Family member'**
  String get forFamily;

  /// No description provided for @addMember.
  ///
  /// In en, this message translates to:
  /// **'Add'**
  String get addMember;

  /// No description provided for @notesForTherapist.
  ///
  /// In en, this message translates to:
  /// **'Notes for the therapist'**
  String get notesForTherapist;

  /// No description provided for @optionalTag.
  ///
  /// In en, this message translates to:
  /// **'(optional)'**
  String get optionalTag;

  /// No description provided for @slotTaken.
  ///
  /// In en, this message translates to:
  /// **'That time is booked'**
  String get slotTaken;

  /// No description provided for @noAddressYet.
  ///
  /// In en, this message translates to:
  /// **'Add an address so the therapist can reach you.'**
  String get noAddressYet;

  /// No description provided for @onlineSessionCta.
  ///
  /// In en, this message translates to:
  /// **'Online session'**
  String get onlineSessionCta;

  /// No description provided for @reviewTitle.
  ///
  /// In en, this message translates to:
  /// **'Review booking'**
  String get reviewTitle;

  /// No description provided for @rowWhen.
  ///
  /// In en, this message translates to:
  /// **'When'**
  String get rowWhen;

  /// No description provided for @rowType.
  ///
  /// In en, this message translates to:
  /// **'Type'**
  String get rowType;

  /// No description provided for @rowAddress.
  ///
  /// In en, this message translates to:
  /// **'Address'**
  String get rowAddress;

  /// No description provided for @rowPatient.
  ///
  /// In en, this message translates to:
  /// **'Patient'**
  String get rowPatient;

  /// No description provided for @costTitle.
  ///
  /// In en, this message translates to:
  /// **'Cost'**
  String get costTitle;

  /// No description provided for @lateFeeLine.
  ///
  /// In en, this message translates to:
  /// **'Late-cancellation fee'**
  String get lateFeeLine;

  /// No description provided for @lateFeeCaption.
  ///
  /// In en, this message translates to:
  /// **'From an earlier booking cancelled late.'**
  String get lateFeeCaption;

  /// No description provided for @cashTitle.
  ///
  /// In en, this message translates to:
  /// **'Pay cash on arrival'**
  String get cashTitle;

  /// No description provided for @cashBody.
  ///
  /// In en, this message translates to:
  /// **'Hand the amount to the therapist after the session. No card needed.'**
  String get cashBody;

  /// No description provided for @cancelPolicy.
  ///
  /// In en, this message translates to:
  /// **'Free cancellation until {time} ({hours} hours before). After that a {fee} JOD fee applies.'**
  String cancelPolicy(String time, int hours, String fee);

  /// No description provided for @totalCash.
  ///
  /// In en, this message translates to:
  /// **'Total · cash'**
  String get totalCash;

  /// No description provided for @confirmBooking.
  ///
  /// In en, this message translates to:
  /// **'Confirm booking'**
  String get confirmBooking;

  /// No description provided for @requestSentTitle.
  ///
  /// In en, this message translates to:
  /// **'Booking request sent'**
  String get requestSentTitle;

  /// No description provided for @bookingConfirmedTitle.
  ///
  /// In en, this message translates to:
  /// **'Booking confirmed'**
  String get bookingConfirmedTitle;

  /// No description provided for @requestSentBody.
  ///
  /// In en, this message translates to:
  /// **'We\'ve let {name} know. Confirmation usually arrives within 15 minutes.'**
  String requestSentBody(String name);

  /// No description provided for @cash.
  ///
  /// In en, this message translates to:
  /// **'cash'**
  String get cash;

  /// No description provided for @autoReassignNote.
  ///
  /// In en, this message translates to:
  /// **'If {name} doesn\'t reply in time, we move your request to another suitable therapist and let you know.'**
  String autoReassignNote(String name);

  /// No description provided for @minutesShort.
  ///
  /// In en, this message translates to:
  /// **'{minutes} min'**
  String minutesShort(int minutes);

  /// No description provided for @rateTitle.
  ///
  /// In en, this message translates to:
  /// **'How was your session with {name}?'**
  String rateTitle(String name);

  /// No description provided for @rate1.
  ///
  /// In en, this message translates to:
  /// **'Poor'**
  String get rate1;

  /// No description provided for @rate2.
  ///
  /// In en, this message translates to:
  /// **'Fair'**
  String get rate2;

  /// No description provided for @rate3.
  ///
  /// In en, this message translates to:
  /// **'Good'**
  String get rate3;

  /// No description provided for @rate4.
  ///
  /// In en, this message translates to:
  /// **'Very good'**
  String get rate4;

  /// No description provided for @rate5.
  ///
  /// In en, this message translates to:
  /// **'Excellent'**
  String get rate5;

  /// No description provided for @commentLabel.
  ///
  /// In en, this message translates to:
  /// **'Comment'**
  String get commentLabel;

  /// No description provided for @rateFirstNameNote.
  ///
  /// In en, this message translates to:
  /// **'Your rating shows with your first name only.'**
  String get rateFirstNameNote;

  /// No description provided for @sendRating.
  ///
  /// In en, this message translates to:
  /// **'Send rating'**
  String get sendRating;

  /// No description provided for @ratingSent.
  ///
  /// In en, this message translates to:
  /// **'Thanks, your rating was sent'**
  String get ratingSent;

  /// No description provided for @cancelTitle.
  ///
  /// In en, this message translates to:
  /// **'Cancel this booking?'**
  String get cancelTitle;

  /// No description provided for @cancelRequestTitle.
  ///
  /// In en, this message translates to:
  /// **'Cancel this request?'**
  String get cancelRequestTitle;

  /// No description provided for @cancelFreeBody.
  ///
  /// In en, this message translates to:
  /// **'Cancelling now is free; no fee is added.'**
  String get cancelFreeBody;

  /// No description provided for @cancelLateBody.
  ///
  /// In en, this message translates to:
  /// **'The visit is less than {hours} hours away, past the free cancellation window.'**
  String cancelLateBody(int hours);

  /// No description provided for @cancelFeeWarning.
  ///
  /// In en, this message translates to:
  /// **'A {fee} JOD fee will be added to your next booking and paid in cash with it.'**
  String cancelFeeWarning(String fee);

  /// No description provided for @keepBooking.
  ///
  /// In en, this message translates to:
  /// **'Keep the booking'**
  String get keepBooking;

  /// No description provided for @cancelWithFee.
  ///
  /// In en, this message translates to:
  /// **'Cancel with the fee'**
  String get cancelWithFee;

  /// No description provided for @cancelRequest.
  ///
  /// In en, this message translates to:
  /// **'Cancel request'**
  String get cancelRequest;

  /// No description provided for @rescheduleTitle.
  ///
  /// In en, this message translates to:
  /// **'Pick a new time'**
  String get rescheduleTitle;

  /// No description provided for @currentTime.
  ///
  /// In en, this message translates to:
  /// **'Current: {when}'**
  String currentTime(String when);

  /// No description provided for @rescheduleNote.
  ///
  /// In en, this message translates to:
  /// **'We will let {name} know the new time; they may need to confirm it.'**
  String rescheduleNote(String name);

  /// No description provided for @confirmNewTime.
  ///
  /// In en, this message translates to:
  /// **'Confirm new time · {when}'**
  String confirmNewTime(String when);

  /// No description provided for @pickNewTime.
  ///
  /// In en, this message translates to:
  /// **'Pick a time'**
  String get pickNewTime;

  /// No description provided for @rescheduledToast.
  ///
  /// In en, this message translates to:
  /// **'Moved, and {name} has been told'**
  String rescheduledToast(String name);

  /// No description provided for @paidCash.
  ///
  /// In en, this message translates to:
  /// **'Paid in cash'**
  String get paidCash;

  /// No description provided for @paymentTitle.
  ///
  /// In en, this message translates to:
  /// **'Payment'**
  String get paymentTitle;

  /// No description provided for @appointmentTitle.
  ///
  /// In en, this message translates to:
  /// **'Appointment'**
  String get appointmentTitle;

  /// No description provided for @attachments.
  ///
  /// In en, this message translates to:
  /// **'Attachments'**
  String get attachments;

  /// No description provided for @trackPendingTitle.
  ///
  /// In en, this message translates to:
  /// **'Waiting for {name} to reply'**
  String trackPendingTitle(String name);

  /// No description provided for @trackPendingBody.
  ///
  /// In en, this message translates to:
  /// **'Usually within 15 minutes. We\'ll tell you as soon as they accept.'**
  String get trackPendingBody;

  /// No description provided for @trackConfirmedTitle.
  ///
  /// In en, this message translates to:
  /// **'{name} confirmed your visit'**
  String trackConfirmedTitle(String name);

  /// No description provided for @trackConfirmedBody.
  ///
  /// In en, this message translates to:
  /// **'We\'ll tell you when they\'re on the way.'**
  String get trackConfirmedBody;

  /// No description provided for @trackArrivedTitle.
  ///
  /// In en, this message translates to:
  /// **'{name} has arrived'**
  String trackArrivedTitle(String name);

  /// No description provided for @trackArrivedBody.
  ///
  /// In en, this message translates to:
  /// **'The session starts in a few minutes.'**
  String get trackArrivedBody;

  /// No description provided for @trackInSessionTitle.
  ///
  /// In en, this message translates to:
  /// **'Session in progress'**
  String get trackInSessionTitle;

  /// No description provided for @trackCancelledTitle.
  ///
  /// In en, this message translates to:
  /// **'This booking was cancelled'**
  String get trackCancelledTitle;

  /// No description provided for @trackDeclinedTitle.
  ///
  /// In en, this message translates to:
  /// **'{name} couldn\'t take this request'**
  String trackDeclinedTitle(String name);

  /// No description provided for @trackEndedBody.
  ///
  /// In en, this message translates to:
  /// **'You can book another available therapist.'**
  String get trackEndedBody;

  /// No description provided for @stepRequested.
  ///
  /// In en, this message translates to:
  /// **'Request sent'**
  String get stepRequested;

  /// No description provided for @stepAwaiting.
  ///
  /// In en, this message translates to:
  /// **'Waiting for the therapist'**
  String get stepAwaiting;

  /// No description provided for @stepAccepted.
  ///
  /// In en, this message translates to:
  /// **'Confirmed'**
  String get stepAccepted;

  /// No description provided for @stepBooked.
  ///
  /// In en, this message translates to:
  /// **'Booked'**
  String get stepBooked;

  /// No description provided for @stepStarted.
  ///
  /// In en, this message translates to:
  /// **'Session started'**
  String get stepStarted;

  /// No description provided for @stepCompleted.
  ///
  /// In en, this message translates to:
  /// **'Completed'**
  String get stepCompleted;

  /// No description provided for @stepOnTheWayMeta.
  ///
  /// In en, this message translates to:
  /// **'We\'ll show {name} on the map'**
  String stepOnTheWayMeta(String name);

  /// No description provided for @requestExpiresIn.
  ///
  /// In en, this message translates to:
  /// **'The request expires in {minutes} min'**
  String requestExpiresIn(int minutes);

  /// No description provided for @awaitingAcceptance.
  ///
  /// In en, this message translates to:
  /// **'Awaiting acceptance'**
  String get awaitingAcceptance;

  /// No description provided for @etaLabel.
  ///
  /// In en, this message translates to:
  /// **'Expected arrival'**
  String get etaLabel;

  /// No description provided for @etaMeta.
  ///
  /// In en, this message translates to:
  /// **'{minutes} min · {km} km'**
  String etaMeta(int minutes, String km);

  /// No description provided for @afterTitle.
  ///
  /// In en, this message translates to:
  /// **'Session done. Get well soon.'**
  String get afterTitle;

  /// No description provided for @rowDuration.
  ///
  /// In en, this message translates to:
  /// **'Duration'**
  String get rowDuration;

  /// No description provided for @rowPainAfter.
  ///
  /// In en, this message translates to:
  /// **'Pain after the session'**
  String get rowPainAfter;

  /// No description provided for @rowPaidCash.
  ///
  /// In en, this message translates to:
  /// **'Paid in cash'**
  String get rowPaidCash;

  /// No description provided for @painOf10.
  ///
  /// In en, this message translates to:
  /// **'{score} of 10 · {band}'**
  String painOf10(int score, String band);

  /// No description provided for @painNone.
  ///
  /// In en, this message translates to:
  /// **'No pain'**
  String get painNone;

  /// No description provided for @painMild.
  ///
  /// In en, this message translates to:
  /// **'Mild'**
  String get painMild;

  /// No description provided for @painModerate.
  ///
  /// In en, this message translates to:
  /// **'Moderate'**
  String get painModerate;

  /// No description provided for @painSevere.
  ///
  /// In en, this message translates to:
  /// **'Severe'**
  String get painSevere;

  /// No description provided for @homePlanReady.
  ///
  /// In en, this message translates to:
  /// **'Your home plan is ready'**
  String get homePlanReady;

  /// No description provided for @exercisesDaily.
  ///
  /// In en, this message translates to:
  /// **'{count} exercises · daily'**
  String exercisesDaily(int count);

  /// No description provided for @rated.
  ///
  /// In en, this message translates to:
  /// **'You rated this session'**
  String get rated;

  /// No description provided for @tabUpcoming.
  ///
  /// In en, this message translates to:
  /// **'Upcoming'**
  String get tabUpcoming;

  /// No description provided for @tabPast.
  ///
  /// In en, this message translates to:
  /// **'Past'**
  String get tabPast;

  /// No description provided for @noBookingsTitle.
  ///
  /// In en, this message translates to:
  /// **'No bookings yet'**
  String get noBookingsTitle;

  /// No description provided for @noBookingsBody.
  ///
  /// In en, this message translates to:
  /// **'Find a therapist near you and book your first session.'**
  String get noBookingsBody;

  /// No description provided for @findTherapist.
  ///
  /// In en, this message translates to:
  /// **'Find a therapist'**
  String get findTherapist;

  /// No description provided for @noPastTitle.
  ///
  /// In en, this message translates to:
  /// **'No past sessions'**
  String get noPastTitle;

  /// No description provided for @noPastBody.
  ///
  /// In en, this message translates to:
  /// **'Your sessions show here once they are done.'**
  String get noPastBody;

  /// No description provided for @bookingsErrorTitle.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load your bookings'**
  String get bookingsErrorTitle;

  /// No description provided for @bookingsErrorBody.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong on our side. Your bookings are safe.'**
  String get bookingsErrorBody;

  /// No description provided for @cancelledWithFee.
  ///
  /// In en, this message translates to:
  /// **'Cancelled · {fee} fee'**
  String cancelledWithFee(String fee);

  /// No description provided for @feeAddedNext.
  ///
  /// In en, this message translates to:
  /// **'The fee is added to your next booking'**
  String get feeAddedNext;

  /// No description provided for @forPerson.
  ///
  /// In en, this message translates to:
  /// **'for {name}'**
  String forPerson(String name);

  /// No description provided for @sayHello.
  ///
  /// In en, this message translates to:
  /// **'Say hello'**
  String get sayHello;

  /// No description provided for @chatEmptyBody.
  ///
  /// In en, this message translates to:
  /// **'You and {name} can chat for as long as you share a booking. Your message arrives when they are online.'**
  String chatEmptyBody(String name);

  /// No description provided for @onlineNow.
  ///
  /// In en, this message translates to:
  /// **'Online now'**
  String get onlineNow;

  /// No description provided for @offline.
  ///
  /// In en, this message translates to:
  /// **'Offline'**
  String get offline;

  /// No description provided for @send.
  ///
  /// In en, this message translates to:
  /// **'Send'**
  String get send;

  /// No description provided for @messageSent.
  ///
  /// In en, this message translates to:
  /// **'Sent'**
  String get messageSent;

  /// No description provided for @notSent.
  ///
  /// In en, this message translates to:
  /// **'Not sent'**
  String get notSent;

  /// No description provided for @messageRead.
  ///
  /// In en, this message translates to:
  /// **'Read'**
  String get messageRead;

  /// No description provided for @attachFile.
  ///
  /// In en, this message translates to:
  /// **'Attach a photo or PDF'**
  String get attachFile;

  /// No description provided for @fileTooBig.
  ///
  /// In en, this message translates to:
  /// **'The file is larger than 5 MB'**
  String get fileTooBig;

  /// No description provided for @openFileError.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t open this file'**
  String get openFileError;

  /// No description provided for @retry.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get retry;

  /// No description provided for @bookingContext.
  ///
  /// In en, this message translates to:
  /// **'Booking {ref} · {when}'**
  String bookingContext(String ref, String when);

  /// No description provided for @chatOpenError.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t open this chat'**
  String get chatOpenError;

  /// No description provided for @noNotificationsTitle.
  ///
  /// In en, this message translates to:
  /// **'No notifications'**
  String get noNotificationsTitle;

  /// No description provided for @noNotificationsBody.
  ///
  /// In en, this message translates to:
  /// **'We\'ll tell you about your visits and your therapist\'s messages here.'**
  String get noNotificationsBody;

  /// No description provided for @yesterday.
  ///
  /// In en, this message translates to:
  /// **'Yesterday'**
  String get yesterday;

  /// No description provided for @today.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get today;

  /// No description provided for @notificationsTitle.
  ///
  /// In en, this message translates to:
  /// **'Notifications'**
  String get notificationsTitle;

  /// No description provided for @homePlanTitle.
  ///
  /// In en, this message translates to:
  /// **'Home plan'**
  String get homePlanTitle;

  /// No description provided for @fromTherapistSince.
  ///
  /// In en, this message translates to:
  /// **'From {name} · since {date}'**
  String fromTherapistSince(String name, String date);

  /// No description provided for @thisWeek.
  ///
  /// In en, this message translates to:
  /// **'This week'**
  String get thisWeek;

  /// No description provided for @daysOf7.
  ///
  /// In en, this message translates to:
  /// **'{count} of 7 days'**
  String daysOf7(int count);

  /// No description provided for @logTodayCount.
  ///
  /// In en, this message translates to:
  /// **'Log today\'s progress · {done} of {total}'**
  String logTodayCount(int done, int total);

  /// No description provided for @loggedTodayTitle.
  ///
  /// In en, this message translates to:
  /// **'Today\'s progress is logged'**
  String get loggedTodayTitle;

  /// No description provided for @loggedTodayBody.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 of 7 days} other{{count} of 7 days}} this week. Well done.'**
  String loggedTodayBody(int count);

  /// No description provided for @loggedToast.
  ///
  /// In en, this message translates to:
  /// **'Logged. {name} will see your progress.'**
  String loggedToast(String name);

  /// No description provided for @noPlanTitle.
  ///
  /// In en, this message translates to:
  /// **'No plan yet'**
  String get noPlanTitle;

  /// No description provided for @noPlanBody.
  ///
  /// In en, this message translates to:
  /// **'Your therapist sends your home exercises after your first session.'**
  String get noPlanBody;

  /// No description provided for @signInForPlan.
  ///
  /// In en, this message translates to:
  /// **'Sign in to see your plan'**
  String get signInForPlan;

  /// No description provided for @tickAtLeastOne.
  ///
  /// In en, this message translates to:
  /// **'Tick at least one exercise'**
  String get tickAtLeastOne;

  /// No description provided for @removeMemberTitle.
  ///
  /// In en, this message translates to:
  /// **'Remove {name}?'**
  String removeMemberTitle(String name);

  /// No description provided for @keep.
  ///
  /// In en, this message translates to:
  /// **'Keep'**
  String get keep;

  /// No description provided for @remove.
  ///
  /// In en, this message translates to:
  /// **'Remove'**
  String get remove;

  /// No description provided for @familyIntro.
  ///
  /// In en, this message translates to:
  /// **'Book sessions for your family; you get all the updates.'**
  String get familyIntro;

  /// No description provided for @familyUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Family bookings are unavailable'**
  String get familyUnavailable;

  /// No description provided for @familyUnavailableBody.
  ///
  /// In en, this message translates to:
  /// **'Khutwa has paused family bookings for now.'**
  String get familyUnavailableBody;

  /// No description provided for @noFamilyTitle.
  ///
  /// In en, this message translates to:
  /// **'You haven\'t added anyone yet'**
  String get noFamilyTitle;

  /// No description provided for @noFamilyBody.
  ///
  /// In en, this message translates to:
  /// **'Add family members to book for them easily.'**
  String get noFamilyBody;

  /// No description provided for @yearsOld.
  ///
  /// In en, this message translates to:
  /// **'{age} yrs'**
  String yearsOld(int age);

  /// No description provided for @addFamilyTitle.
  ///
  /// In en, this message translates to:
  /// **'Add a family member'**
  String get addFamilyTitle;

  /// No description provided for @save.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get save;

  /// No description provided for @nameLabel.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get nameLabel;

  /// No description provided for @relationLabel.
  ///
  /// In en, this message translates to:
  /// **'Relation'**
  String get relationLabel;

  /// No description provided for @otherRelation.
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get otherRelation;

  /// No description provided for @relationHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. Grandmother'**
  String get relationHint;

  /// No description provided for @ageLabel.
  ///
  /// In en, this message translates to:
  /// **'Age'**
  String get ageLabel;

  /// No description provided for @familyFormError.
  ///
  /// In en, this message translates to:
  /// **'Fill in the name, relation and age.'**
  String get familyFormError;

  /// No description provided for @myAccount.
  ///
  /// In en, this message translates to:
  /// **'My account'**
  String get myAccount;

  /// No description provided for @edit.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get edit;

  /// No description provided for @addressesRow.
  ///
  /// In en, this message translates to:
  /// **'Addresses'**
  String get addressesRow;

  /// No description provided for @homePlanRow.
  ///
  /// In en, this message translates to:
  /// **'Home plan'**
  String get homePlanRow;

  /// No description provided for @exercisesCount.
  ///
  /// In en, this message translates to:
  /// **'{count} exercises'**
  String exercisesCount(int count);

  /// No description provided for @signInPrompt.
  ///
  /// In en, this message translates to:
  /// **'Sign in to book sessions and save your addresses.'**
  String get signInPrompt;

  /// No description provided for @signIn.
  ///
  /// In en, this message translates to:
  /// **'Sign in'**
  String get signIn;

  /// No description provided for @addYourName.
  ///
  /// In en, this message translates to:
  /// **'Add your name'**
  String get addYourName;

  /// No description provided for @noAddresses.
  ///
  /// In en, this message translates to:
  /// **'No saved addresses'**
  String get noAddresses;

  /// No description provided for @yourName.
  ///
  /// In en, this message translates to:
  /// **'Your name'**
  String get yourName;

  /// No description provided for @fullName.
  ///
  /// In en, this message translates to:
  /// **'Full name'**
  String get fullName;

  /// No description provided for @cancelAction.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancelAction;

  /// No description provided for @greetMorningName.
  ///
  /// In en, this message translates to:
  /// **'Good morning, {name}'**
  String greetMorningName(String name);

  /// No description provided for @greetEveningName.
  ///
  /// In en, this message translates to:
  /// **'Good evening, {name}'**
  String greetEveningName(String name);

  /// No description provided for @acceptingRequests.
  ///
  /// In en, this message translates to:
  /// **'Accepting requests'**
  String get acceptingRequests;

  /// No description provided for @notAccepting.
  ///
  /// In en, this message translates to:
  /// **'Not accepting requests'**
  String get notAccepting;

  /// No description provided for @pausedNote.
  ///
  /// In en, this message translates to:
  /// **'You won\'t get new requests and won\'t show in search. Your confirmed visits are not affected.'**
  String get pausedNote;

  /// No description provided for @figVisits.
  ///
  /// In en, this message translates to:
  /// **'Visits today'**
  String get figVisits;

  /// No description provided for @figHours.
  ///
  /// In en, this message translates to:
  /// **'Hours booked'**
  String get figHours;

  /// No description provided for @figCollected.
  ///
  /// In en, this message translates to:
  /// **'Collected today'**
  String get figCollected;

  /// No description provided for @newRequests.
  ///
  /// In en, this message translates to:
  /// **'New requests'**
  String get newRequests;

  /// No description provided for @decline.
  ///
  /// In en, this message translates to:
  /// **'Decline'**
  String get decline;

  /// No description provided for @accept.
  ///
  /// In en, this message translates to:
  /// **'Accept'**
  String get accept;

  /// No description provided for @todaySchedule.
  ///
  /// In en, this message translates to:
  /// **'Today\'s schedule'**
  String get todaySchedule;

  /// No description provided for @stDone.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get stDone;

  /// No description provided for @stNext.
  ///
  /// In en, this message translates to:
  /// **'Next'**
  String get stNext;

  /// No description provided for @stOnWay.
  ///
  /// In en, this message translates to:
  /// **'On the way'**
  String get stOnWay;

  /// No description provided for @stInSession.
  ///
  /// In en, this message translates to:
  /// **'In session'**
  String get stInSession;

  /// No description provided for @stConfirmed.
  ///
  /// In en, this message translates to:
  /// **'Confirmed'**
  String get stConfirmed;

  /// No description provided for @stArrived.
  ///
  /// In en, this message translates to:
  /// **'Arrived'**
  String get stArrived;

  /// No description provided for @noVisitsToday.
  ///
  /// In en, this message translates to:
  /// **'No visits today'**
  String get noVisitsToday;

  /// No description provided for @noVisitsPaused.
  ///
  /// In en, this message translates to:
  /// **'Turn requests back on to show up for patients near you.'**
  String get noVisitsPaused;

  /// No description provided for @noVisitsOn.
  ///
  /// In en, this message translates to:
  /// **'Today\'s confirmed visits will show here.'**
  String get noVisitsOn;

  /// No description provided for @startAccepting.
  ///
  /// In en, this message translates to:
  /// **'Accept requests'**
  String get startAccepting;

  /// No description provided for @homeShort.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get homeShort;

  /// No description provided for @onlineShort.
  ///
  /// In en, this message translates to:
  /// **'Online'**
  String get onlineShort;

  /// No description provided for @requestExpired.
  ///
  /// In en, this message translates to:
  /// **'Expired'**
  String get requestExpired;

  /// No description provided for @visitAt.
  ///
  /// In en, this message translates to:
  /// **'Visit {time}'**
  String visitAt(String time);

  /// No description provided for @rowCondition.
  ///
  /// In en, this message translates to:
  /// **'Condition'**
  String get rowCondition;

  /// No description provided for @rowNote.
  ///
  /// In en, this message translates to:
  /// **'Note'**
  String get rowNote;

  /// No description provided for @rowFee.
  ///
  /// In en, this message translates to:
  /// **'Your fee'**
  String get rowFee;

  /// No description provided for @rowPayment.
  ///
  /// In en, this message translates to:
  /// **'Payment'**
  String get rowPayment;

  /// No description provided for @cashFromPatient.
  ///
  /// In en, this message translates to:
  /// **'Cash from the patient'**
  String get cashFromPatient;

  /// No description provided for @feeBreakdown.
  ///
  /// In en, this message translates to:
  /// **'{session} session'**
  String feeBreakdown(String session);

  /// No description provided for @feeTransport.
  ///
  /// In en, this message translates to:
  /// **'{fee} transport'**
  String feeTransport(String fee);

  /// No description provided for @feeLate.
  ///
  /// In en, this message translates to:
  /// **'{fee} earlier fee'**
  String feeLate(String fee);

  /// No description provided for @navigate.
  ///
  /// In en, this message translates to:
  /// **'Directions'**
  String get navigate;

  /// No description provided for @imOnMyWay.
  ///
  /// In en, this message translates to:
  /// **'I\'m on my way'**
  String get imOnMyWay;

  /// No description provided for @iArrived.
  ///
  /// In en, this message translates to:
  /// **'I\'ve arrived'**
  String get iArrived;

  /// No description provided for @startSession.
  ///
  /// In en, this message translates to:
  /// **'Start session'**
  String get startSession;

  /// No description provided for @continueSession.
  ///
  /// In en, this message translates to:
  /// **'Continue session'**
  String get continueSession;

  /// No description provided for @sharingNote.
  ///
  /// In en, this message translates to:
  /// **'You\'re sharing your location with the patient. Sharing stops when you arrive.'**
  String get sharingNote;

  /// No description provided for @onWayToast.
  ///
  /// In en, this message translates to:
  /// **'The patient has been told and can follow you until you arrive'**
  String get onWayToast;

  /// No description provided for @noAddressNav.
  ///
  /// In en, this message translates to:
  /// **'No address to navigate to'**
  String get noAddressNav;

  /// No description provided for @visitDone.
  ///
  /// In en, this message translates to:
  /// **'Visit complete'**
  String get visitDone;

  /// No description provided for @bookedBy.
  ///
  /// In en, this message translates to:
  /// **'Booked for {name}'**
  String bookedBy(String name);

  /// No description provided for @startedPlanned.
  ///
  /// In en, this message translates to:
  /// **'Started {time} · planned {minutes} min'**
  String startedPlanned(String time, int minutes);

  /// No description provided for @protocolTitle.
  ///
  /// In en, this message translates to:
  /// **'Session protocol'**
  String get protocolTitle;

  /// No description provided for @nOfM.
  ///
  /// In en, this message translates to:
  /// **'{done} of {total}'**
  String nOfM(int done, int total);

  /// No description provided for @painAfter.
  ///
  /// In en, this message translates to:
  /// **'Pain after the session'**
  String get painAfter;

  /// No description provided for @painSevereReassess.
  ///
  /// In en, this message translates to:
  /// **'Severe — reassess'**
  String get painSevereReassess;

  /// No description provided for @endSession.
  ///
  /// In en, this message translates to:
  /// **'End session'**
  String get endSession;

  /// No description provided for @endHint.
  ///
  /// In en, this message translates to:
  /// **'Next: the home plan and collecting the fee'**
  String get endHint;

  /// No description provided for @closeVisitTitle.
  ///
  /// In en, this message translates to:
  /// **'Close the visit'**
  String get closeVisitTitle;

  /// No description provided for @figDuration.
  ///
  /// In en, this message translates to:
  /// **'Duration'**
  String get figDuration;

  /// No description provided for @figExercises.
  ///
  /// In en, this message translates to:
  /// **'Exercises'**
  String get figExercises;

  /// No description provided for @figPain.
  ///
  /// In en, this message translates to:
  /// **'Pain · {band}'**
  String figPain(String band);

  /// No description provided for @atLeastOneRequired.
  ///
  /// In en, this message translates to:
  /// **'At least one exercise is required'**
  String get atLeastOneRequired;

  /// No description provided for @searchLibrary.
  ///
  /// In en, this message translates to:
  /// **'Search the exercise library'**
  String get searchLibrary;

  /// No description provided for @catAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get catAll;

  /// No description provided for @catKnee.
  ///
  /// In en, this message translates to:
  /// **'Knee'**
  String get catKnee;

  /// No description provided for @catBack.
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get catBack;

  /// No description provided for @catShoulder.
  ///
  /// In en, this message translates to:
  /// **'Shoulder'**
  String get catShoulder;

  /// No description provided for @catNeck.
  ///
  /// In en, this message translates to:
  /// **'Neck'**
  String get catNeck;

  /// No description provided for @catBalance.
  ///
  /// In en, this message translates to:
  /// **'Balance'**
  String get catBalance;

  /// No description provided for @catGeneral.
  ///
  /// In en, this message translates to:
  /// **'General'**
  String get catGeneral;

  /// No description provided for @doseEditorTitle.
  ///
  /// In en, this message translates to:
  /// **'Dose'**
  String get doseEditorTitle;

  /// No description provided for @doseSets.
  ///
  /// In en, this message translates to:
  /// **'Sets'**
  String get doseSets;

  /// No description provided for @doseReps.
  ///
  /// In en, this message translates to:
  /// **'Reps'**
  String get doseReps;

  /// No description provided for @doseHold.
  ///
  /// In en, this message translates to:
  /// **'Seconds'**
  String get doseHold;

  /// No description provided for @doseTimesPerDay.
  ///
  /// In en, this message translates to:
  /// **'Times a day'**
  String get doseTimesPerDay;

  /// No description provided for @doseEdit.
  ///
  /// In en, this message translates to:
  /// **'Edit dose'**
  String get doseEdit;

  /// No description provided for @doseSave.
  ///
  /// In en, this message translates to:
  /// **'Save dose'**
  String get doseSave;

  /// No description provided for @feeCollection.
  ///
  /// In en, this message translates to:
  /// **'Collecting the fee'**
  String get feeCollection;

  /// No description provided for @totalDue.
  ///
  /// In en, this message translates to:
  /// **'Total due'**
  String get totalDue;

  /// No description provided for @receivedCash.
  ///
  /// In en, this message translates to:
  /// **'Received in cash — {amount} JOD'**
  String receivedCash(String amount);

  /// No description provided for @commissionNote.
  ///
  /// In en, this message translates to:
  /// **'Khutwa\'s commission ({pct}%): {amount} JOD is added to what you owe'**
  String commissionNote(String pct, String amount);

  /// No description provided for @sendAndClose.
  ///
  /// In en, this message translates to:
  /// **'Send the plan and close the visit'**
  String get sendAndClose;

  /// No description provided for @confirmCashFirst.
  ///
  /// In en, this message translates to:
  /// **'Confirm you received the cash first'**
  String get confirmCashFirst;

  /// No description provided for @pickOneExercise.
  ///
  /// In en, this message translates to:
  /// **'Pick at least one home-plan exercise'**
  String get pickOneExercise;

  /// No description provided for @minutesAbbr.
  ///
  /// In en, this message translates to:
  /// **'{minutes} min'**
  String minutesAbbr(int minutes);

  /// No description provided for @noExercisesFound.
  ///
  /// In en, this message translates to:
  /// **'No matching exercises'**
  String get noExercisesFound;

  /// No description provided for @scheduleTitle.
  ///
  /// In en, this message translates to:
  /// **'Schedule'**
  String get scheduleTitle;

  /// No description provided for @prevWeek.
  ///
  /// In en, this message translates to:
  /// **'Previous week'**
  String get prevWeek;

  /// No description provided for @nextWeek.
  ///
  /// In en, this message translates to:
  /// **'Next week'**
  String get nextWeek;

  /// No description provided for @legendVisit.
  ///
  /// In en, this message translates to:
  /// **'Visit'**
  String get legendVisit;

  /// No description provided for @legendOnline.
  ///
  /// In en, this message translates to:
  /// **'Online'**
  String get legendOnline;

  /// No description provided for @legendBlocked.
  ///
  /// In en, this message translates to:
  /// **'Blocked time'**
  String get legendBlocked;

  /// No description provided for @blockedShort.
  ///
  /// In en, this message translates to:
  /// **'Blocked'**
  String get blockedShort;

  /// No description provided for @dayVisits.
  ///
  /// In en, this message translates to:
  /// **'{day} · {count, plural, =0{no visits} =1{1 visit} other{{count} visits}}'**
  String dayVisits(String day, int count);

  /// No description provided for @blockTime.
  ///
  /// In en, this message translates to:
  /// **'Block time'**
  String get blockTime;

  /// No description provided for @blockedWholeDay.
  ///
  /// In en, this message translates to:
  /// **'Blocked · whole day'**
  String get blockedWholeDay;

  /// No description provided for @blockedRange.
  ///
  /// In en, this message translates to:
  /// **'Blocked · {from} – {to}'**
  String blockedRange(String from, String to);

  /// No description provided for @noVisitsThisDay.
  ///
  /// In en, this message translates to:
  /// **'No visits this day'**
  String get noVisitsThisDay;

  /// No description provided for @patientsSeeNothing.
  ///
  /// In en, this message translates to:
  /// **'Patients won\'t see any free times.'**
  String get patientsSeeNothing;

  /// No description provided for @patientsCanBook.
  ///
  /// In en, this message translates to:
  /// **'Patients can book your free times.'**
  String get patientsCanBook;

  /// No description provided for @wholeDay.
  ///
  /// In en, this message translates to:
  /// **'Whole day'**
  String get wholeDay;

  /// No description provided for @fromLabel.
  ///
  /// In en, this message translates to:
  /// **'From'**
  String get fromLabel;

  /// No description provided for @toLabel.
  ///
  /// In en, this message translates to:
  /// **'To'**
  String get toLabel;

  /// No description provided for @blockRange.
  ///
  /// In en, this message translates to:
  /// **'Block {from} – {to}'**
  String blockRange(String from, String to);

  /// No description provided for @blockDay.
  ///
  /// In en, this message translates to:
  /// **'Block the whole day'**
  String get blockDay;

  /// No description provided for @blockConflict.
  ///
  /// In en, this message translates to:
  /// **'You have a confirmed visit at {time} in this time. It won\'t be cancelled; reschedule it with the patient.'**
  String blockConflict(String time);

  /// No description provided for @timeBlocked.
  ///
  /// In en, this message translates to:
  /// **'Time blocked'**
  String get timeBlocked;

  /// No description provided for @removeBlockTitle.
  ///
  /// In en, this message translates to:
  /// **'Remove this blocked time?'**
  String get removeBlockTitle;

  /// No description provided for @endAfterStart.
  ///
  /// In en, this message translates to:
  /// **'The end must be after the start'**
  String get endAfterStart;

  /// No description provided for @earningsTitle.
  ///
  /// In en, this message translates to:
  /// **'Earnings'**
  String get earningsTitle;

  /// No description provided for @sessionsLabel.
  ///
  /// In en, this message translates to:
  /// **'Sessions'**
  String get sessionsLabel;

  /// No description provided for @cashCollected.
  ///
  /// In en, this message translates to:
  /// **'Cash collected'**
  String get cashCollected;

  /// No description provided for @khutwaCommission.
  ///
  /// In en, this message translates to:
  /// **'Khutwa\'s commission'**
  String get khutwaCommission;

  /// No description provided for @commissionDue.
  ///
  /// In en, this message translates to:
  /// **'Due'**
  String get commissionDue;

  /// No description provided for @commissionThisMonth.
  ///
  /// In en, this message translates to:
  /// **'This month'**
  String get commissionThisMonth;

  /// No description provided for @commissionRate.
  ///
  /// In en, this message translates to:
  /// **'{pct}% of what you collect · paid to Khutwa\'s bank account'**
  String commissionRate(String pct);

  /// No description provided for @weeklyNet.
  ///
  /// In en, this message translates to:
  /// **'Weekly'**
  String get weeklyNet;

  /// No description provided for @recentPayments.
  ///
  /// In en, this message translates to:
  /// **'Recent payments'**
  String get recentPayments;

  /// No description provided for @commissionShort.
  ///
  /// In en, this message translates to:
  /// **'commission {amount}'**
  String commissionShort(String amount);

  /// No description provided for @statusDue.
  ///
  /// In en, this message translates to:
  /// **'Due'**
  String get statusDue;

  /// No description provided for @statusPaid.
  ///
  /// In en, this message translates to:
  /// **'Paid'**
  String get statusPaid;

  /// No description provided for @nothingOwedTitle.
  ///
  /// In en, this message translates to:
  /// **'Nothing owed right now'**
  String get nothingOwedTitle;

  /// No description provided for @nothingOwedBody.
  ///
  /// In en, this message translates to:
  /// **'All your commission is paid. Thank you.'**
  String get nothingOwedBody;

  /// No description provided for @noPaymentsYet.
  ///
  /// In en, this message translates to:
  /// **'No payments yet'**
  String get noPaymentsYet;

  /// No description provided for @noPaymentsBody.
  ///
  /// In en, this message translates to:
  /// **'Your completed visits and what you collected show here.'**
  String get noPaymentsBody;

  /// No description provided for @chooseMonth.
  ///
  /// In en, this message translates to:
  /// **'Choose a month'**
  String get chooseMonth;

  /// No description provided for @monthPayments.
  ///
  /// In en, this message translates to:
  /// **'Visits in {month}'**
  String monthPayments(String month);

  /// No description provided for @noPaymentsInMonth.
  ///
  /// In en, this message translates to:
  /// **'No completed visits this month'**
  String get noPaymentsInMonth;

  /// No description provided for @commissionDueOn.
  ///
  /// In en, this message translates to:
  /// **'Due {date}'**
  String commissionDueOn(String date);

  /// No description provided for @commissionOverdue.
  ///
  /// In en, this message translates to:
  /// **'Overdue · {amount}'**
  String commissionOverdue(String amount);

  /// No description provided for @autoAcceptTitle.
  ///
  /// In en, this message translates to:
  /// **'Accept requests automatically'**
  String get autoAcceptTitle;

  /// No description provided for @autoAcceptMeta.
  ///
  /// In en, this message translates to:
  /// **'Only requests in your area and specialty'**
  String get autoAcceptMeta;

  /// No description provided for @rowHours.
  ///
  /// In en, this message translates to:
  /// **'Available hours'**
  String get rowHours;

  /// No description provided for @rowSpecs.
  ///
  /// In en, this message translates to:
  /// **'Specialties'**
  String get rowSpecs;

  /// No description provided for @rowZone.
  ///
  /// In en, this message translates to:
  /// **'Service area and base'**
  String get rowZone;

  /// No description provided for @rowLicense.
  ///
  /// In en, this message translates to:
  /// **'Licence and certificates'**
  String get rowLicense;

  /// No description provided for @licenseVerified.
  ///
  /// In en, this message translates to:
  /// **'Verified'**
  String get licenseVerified;

  /// No description provided for @licensePending.
  ///
  /// In en, this message translates to:
  /// **'Under review'**
  String get licensePending;

  /// No description provided for @documentsTitle.
  ///
  /// In en, this message translates to:
  /// **'Licence and documents'**
  String get documentsTitle;

  /// No description provided for @documentsIntro.
  ///
  /// In en, this message translates to:
  /// **'Upload clear photos or PDFs. The Khutwa team reviews them before your profile appears to patients.'**
  String get documentsIntro;

  /// No description provided for @docLicense.
  ///
  /// In en, this message translates to:
  /// **'Practising licence'**
  String get docLicense;

  /// No description provided for @docCertificate.
  ///
  /// In en, this message translates to:
  /// **'Cupping course certificate'**
  String get docCertificate;

  /// No description provided for @docId.
  ///
  /// In en, this message translates to:
  /// **'National ID'**
  String get docId;

  /// No description provided for @docDegree.
  ///
  /// In en, this message translates to:
  /// **'Degree certificate'**
  String get docDegree;

  /// No description provided for @docClearance.
  ///
  /// In en, this message translates to:
  /// **'Criminal-record clearance'**
  String get docClearance;

  /// No description provided for @docOther.
  ///
  /// In en, this message translates to:
  /// **'Other documents'**
  String get docOther;

  /// No description provided for @docNotUploaded.
  ///
  /// In en, this message translates to:
  /// **'Not uploaded yet'**
  String get docNotUploaded;

  /// No description provided for @docUpload.
  ///
  /// In en, this message translates to:
  /// **'Upload'**
  String get docUpload;

  /// No description provided for @docAddOther.
  ///
  /// In en, this message translates to:
  /// **'Add a document'**
  String get docAddOther;

  /// No description provided for @docUploaded.
  ///
  /// In en, this message translates to:
  /// **'Uploaded'**
  String get docUploaded;

  /// No description provided for @docRemoveConfirm.
  ///
  /// In en, this message translates to:
  /// **'Remove this document?'**
  String get docRemoveConfirm;

  /// No description provided for @delete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get delete;

  /// No description provided for @rowBank.
  ///
  /// In en, this message translates to:
  /// **'Bank account'**
  String get rowBank;

  /// No description provided for @helpRow.
  ///
  /// In en, this message translates to:
  /// **'Help and support'**
  String get helpRow;

  /// No description provided for @helpMeta.
  ///
  /// In en, this message translates to:
  /// **'Khutwa team · 8 am – 10 pm'**
  String get helpMeta;

  /// No description provided for @langName.
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get langName;

  /// No description provided for @updateBaseTitle.
  ///
  /// In en, this message translates to:
  /// **'Update your base location?'**
  String get updateBaseTitle;

  /// No description provided for @updateBaseBody.
  ///
  /// In en, this message translates to:
  /// **'We will use your current location to work out distances and which requests reach you. Patients see it rounded to about 1 km.'**
  String get updateBaseBody;

  /// No description provided for @useMyLocation.
  ///
  /// In en, this message translates to:
  /// **'Use my current location'**
  String get useMyLocation;

  /// No description provided for @baseUpdated.
  ///
  /// In en, this message translates to:
  /// **'Base location updated'**
  String get baseUpdated;

  /// No description provided for @homeSessionsCount.
  ///
  /// In en, this message translates to:
  /// **'{count} home sessions'**
  String homeSessionsCount(int count);

  /// No description provided for @appVersion.
  ///
  /// In en, this message translates to:
  /// **'Version {v}'**
  String appVersion(String v);

  /// No description provided for @applyTitle.
  ///
  /// In en, this message translates to:
  /// **'Join Khutwa'**
  String get applyTitle;

  /// No description provided for @applyDraftHeading.
  ///
  /// In en, this message translates to:
  /// **'Finish your application'**
  String get applyDraftHeading;

  /// No description provided for @applyDraftBody.
  ///
  /// In en, this message translates to:
  /// **'Three short steps, then the Khutwa team reviews your application. Patients won\'t see your profile until you\'re approved.'**
  String get applyDraftBody;

  /// No description provided for @applyStepDetails.
  ///
  /// In en, this message translates to:
  /// **'Professional details'**
  String get applyStepDetails;

  /// No description provided for @applyStepDetailsDone.
  ///
  /// In en, this message translates to:
  /// **'Complete'**
  String get applyStepDetailsDone;

  /// No description provided for @applyStepDetailsTodo.
  ///
  /// In en, this message translates to:
  /// **'Specialty, experience, area, licence'**
  String get applyStepDetailsTodo;

  /// No description provided for @applyStepDocs.
  ///
  /// In en, this message translates to:
  /// **'Documents'**
  String get applyStepDocs;

  /// No description provided for @applyStepDocsTodo.
  ///
  /// In en, this message translates to:
  /// **'{count} of 4 uploaded'**
  String applyStepDocsTodo(int count);

  /// No description provided for @applyStepDocsDone.
  ///
  /// In en, this message translates to:
  /// **'All documents uploaded'**
  String get applyStepDocsDone;

  /// No description provided for @applyStepSubmit.
  ///
  /// In en, this message translates to:
  /// **'Send for review'**
  String get applyStepSubmit;

  /// No description provided for @applyStepSubmitTodo.
  ///
  /// In en, this message translates to:
  /// **'After the first two steps'**
  String get applyStepSubmitTodo;

  /// No description provided for @applySubmit.
  ///
  /// In en, this message translates to:
  /// **'Send application for review'**
  String get applySubmit;

  /// No description provided for @applyResubmit.
  ///
  /// In en, this message translates to:
  /// **'Send application again'**
  String get applyResubmit;

  /// No description provided for @applySubmitConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Send your application?'**
  String get applySubmitConfirmTitle;

  /// No description provided for @applySubmitConfirmBody.
  ///
  /// In en, this message translates to:
  /// **'You can\'t edit your details while it\'s under review. Make sure they\'re correct and match your documents.'**
  String get applySubmitConfirmBody;

  /// No description provided for @applySend.
  ///
  /// In en, this message translates to:
  /// **'Send'**
  String get applySend;

  /// No description provided for @applySent.
  ///
  /// In en, this message translates to:
  /// **'Your application was sent for review'**
  String get applySent;

  /// No description provided for @applyReviewHeading.
  ///
  /// In en, this message translates to:
  /// **'Your application is under review'**
  String get applyReviewHeading;

  /// No description provided for @applyReviewBody.
  ///
  /// In en, this message translates to:
  /// **'The Khutwa team is checking your details and documents, usually within two working days. You\'ll be notified here and on WhatsApp as soon as there\'s a decision.'**
  String get applyReviewBody;

  /// No description provided for @applySubmittedOn.
  ///
  /// In en, this message translates to:
  /// **'Sent {date}'**
  String applySubmittedOn(String date);

  /// No description provided for @applyTimelineSent.
  ///
  /// In en, this message translates to:
  /// **'Application received'**
  String get applyTimelineSent;

  /// No description provided for @applyTimelineReview.
  ///
  /// In en, this message translates to:
  /// **'Details and documents reviewed'**
  String get applyTimelineReview;

  /// No description provided for @applyTimelineCall.
  ///
  /// In en, this message translates to:
  /// **'We may call you for a short interview'**
  String get applyTimelineCall;

  /// No description provided for @applyTimelineLive.
  ///
  /// In en, this message translates to:
  /// **'Profile goes live and requests start'**
  String get applyTimelineLive;

  /// No description provided for @applyDocsHeading.
  ///
  /// In en, this message translates to:
  /// **'Your application needs changes'**
  String get applyDocsHeading;

  /// No description provided for @applyDocsBody.
  ///
  /// In en, this message translates to:
  /// **'Read the Khutwa team\'s note, upload what\'s needed, then send your application again.'**
  String get applyDocsBody;

  /// No description provided for @applyReviewerNote.
  ///
  /// In en, this message translates to:
  /// **'Note from the Khutwa team'**
  String get applyReviewerNote;

  /// No description provided for @applyRejectedHeading.
  ///
  /// In en, this message translates to:
  /// **'Your application was not approved'**
  String get applyRejectedHeading;

  /// No description provided for @applyRejectedBody.
  ///
  /// In en, this message translates to:
  /// **'Thank you for your interest in joining Khutwa. If you have questions or new information, get in touch.'**
  String get applyRejectedBody;

  /// No description provided for @applyContactSupport.
  ///
  /// In en, this message translates to:
  /// **'Contact support'**
  String get applyContactSupport;

  /// No description provided for @applyViewDetails.
  ///
  /// In en, this message translates to:
  /// **'View submitted details'**
  String get applyViewDetails;

  /// No description provided for @applyApproved.
  ///
  /// In en, this message translates to:
  /// **'You\'re approved — welcome to Khutwa'**
  String get applyApproved;

  /// No description provided for @applyRefresh.
  ///
  /// In en, this message translates to:
  /// **'Refresh status'**
  String get applyRefresh;

  /// No description provided for @applyDetailsTitle.
  ///
  /// In en, this message translates to:
  /// **'Professional details'**
  String get applyDetailsTitle;

  /// No description provided for @applyFullName.
  ///
  /// In en, this message translates to:
  /// **'Full name as on your licence'**
  String get applyFullName;

  /// No description provided for @applyFullNameHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. Dr. Layan Haddad'**
  String get applyFullNameHint;

  /// No description provided for @applyGender.
  ///
  /// In en, this message translates to:
  /// **'Gender'**
  String get applyGender;

  /// No description provided for @applyMale.
  ///
  /// In en, this message translates to:
  /// **'Male'**
  String get applyMale;

  /// No description provided for @applyFemale.
  ///
  /// In en, this message translates to:
  /// **'Female'**
  String get applyFemale;

  /// No description provided for @applyCategory.
  ///
  /// In en, this message translates to:
  /// **'Field'**
  String get applyCategory;

  /// No description provided for @applySpecialty.
  ///
  /// In en, this message translates to:
  /// **'Specialty title'**
  String get applySpecialty;

  /// No description provided for @applySpecialtyHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. Sports injuries and knee rehab'**
  String get applySpecialtyHint;

  /// No description provided for @applyBio.
  ///
  /// In en, this message translates to:
  /// **'About you'**
  String get applyBio;

  /// No description provided for @applyBioHint.
  ///
  /// In en, this message translates to:
  /// **'Your experience, the conditions you treat, and how you work with patients (at least 20 characters)'**
  String get applyBioHint;

  /// No description provided for @applyExperience.
  ///
  /// In en, this message translates to:
  /// **'Years of experience'**
  String get applyExperience;

  /// No description provided for @applyPrice.
  ///
  /// In en, this message translates to:
  /// **'Home session fee (JOD)'**
  String get applyPrice;

  /// No description provided for @applyPriceHint.
  ///
  /// In en, this message translates to:
  /// **'Between 5 and 200'**
  String get applyPriceHint;

  /// No description provided for @applyArea.
  ///
  /// In en, this message translates to:
  /// **'Service area'**
  String get applyArea;

  /// No description provided for @applyAreaEmpty.
  ///
  /// In en, this message translates to:
  /// **'No service areas are open right now. Contact support.'**
  String get applyAreaEmpty;

  /// No description provided for @applyLicenseNumber.
  ///
  /// In en, this message translates to:
  /// **'Practising licence number'**
  String get applyLicenseNumber;

  /// No description provided for @applyLicenseExpiry.
  ///
  /// In en, this message translates to:
  /// **'Licence valid until'**
  String get applyLicenseExpiry;

  /// No description provided for @applyPickDate.
  ///
  /// In en, this message translates to:
  /// **'Pick a date'**
  String get applyPickDate;

  /// No description provided for @applySave.
  ///
  /// In en, this message translates to:
  /// **'Save details'**
  String get applySave;

  /// No description provided for @applySaved.
  ///
  /// In en, this message translates to:
  /// **'Details saved'**
  String get applySaved;

  /// No description provided for @applyRequired.
  ///
  /// In en, this message translates to:
  /// **'Required'**
  String get applyRequired;

  /// No description provided for @applyNameShort.
  ///
  /// In en, this message translates to:
  /// **'Enter your full name'**
  String get applyNameShort;

  /// No description provided for @applyBioShort.
  ///
  /// In en, this message translates to:
  /// **'Write at least 20 characters'**
  String get applyBioShort;

  /// No description provided for @applyPriceRange.
  ///
  /// In en, this message translates to:
  /// **'Enter a fee between 5 and 200'**
  String get applyPriceRange;

  /// No description provided for @applyExperienceRange.
  ///
  /// In en, this message translates to:
  /// **'Enter a number between 0 and 50'**
  String get applyExperienceRange;

  /// No description provided for @applyLicenseExpired.
  ///
  /// In en, this message translates to:
  /// **'The licence must be valid'**
  String get applyLicenseExpired;

  /// No description provided for @applyLocked.
  ///
  /// In en, this message translates to:
  /// **'Details can\'t be edited while under review.'**
  String get applyLocked;

  /// No description provided for @supportChatRow.
  ///
  /// In en, this message translates to:
  /// **'Chat with support'**
  String get supportChatRow;

  /// No description provided for @supportChatTitle.
  ///
  /// In en, this message translates to:
  /// **'Support'**
  String get supportChatTitle;

  /// No description provided for @supportPendingBanner.
  ///
  /// In en, this message translates to:
  /// **'Waiting for the support team to accept — you can send up to 3 messages until then.'**
  String get supportPendingBanner;

  /// No description provided for @supportClosedBanner.
  ///
  /// In en, this message translates to:
  /// **'This conversation was closed by the support team.'**
  String get supportClosedBanner;

  /// No description provided for @supportStartNew.
  ///
  /// In en, this message translates to:
  /// **'Start a new conversation'**
  String get supportStartNew;

  /// No description provided for @supportEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'Need help?'**
  String get supportEmptyTitle;

  /// No description provided for @supportEmptyBody.
  ///
  /// In en, this message translates to:
  /// **'Start a conversation with our support team and we\'ll get back to you soon.'**
  String get supportEmptyBody;

  /// No description provided for @supportLimitReached.
  ///
  /// In en, this message translates to:
  /// **'Waiting for support to accept — you can send more after that'**
  String get supportLimitReached;

  /// No description provided for @theme.
  ///
  /// In en, this message translates to:
  /// **'Appearance'**
  String get theme;

  /// No description provided for @themeLight.
  ///
  /// In en, this message translates to:
  /// **'Light'**
  String get themeLight;

  /// No description provided for @themeDark.
  ///
  /// In en, this message translates to:
  /// **'Dark'**
  String get themeDark;

  /// No description provided for @themeSystem.
  ///
  /// In en, this message translates to:
  /// **'Auto'**
  String get themeSystem;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['ar', 'en'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'ar':
      return AppLocalizationsAr();
    case 'en':
      return AppLocalizationsEn();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
