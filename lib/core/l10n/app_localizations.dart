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
    Locale('en')
  ];

  /// No description provided for @appName.
  ///
  /// In en, this message translates to:
  /// **'TEFL'**
  String get appName;

  /// No description provided for @tagline.
  ///
  /// In en, this message translates to:
  /// **'With you from pregnancy to school age'**
  String get tagline;

  /// No description provided for @chooseLanguage.
  ///
  /// In en, this message translates to:
  /// **'Choose your language'**
  String get chooseLanguage;

  /// No description provided for @getStarted.
  ///
  /// In en, this message translates to:
  /// **'Create account'**
  String get getStarted;

  /// No description provided for @haveAccount.
  ///
  /// In en, this message translates to:
  /// **'I already have an account'**
  String get haveAccount;

  /// No description provided for @continueGuest.
  ///
  /// In en, this message translates to:
  /// **'Browse as a guest'**
  String get continueGuest;

  /// No description provided for @signIn.
  ///
  /// In en, this message translates to:
  /// **'Sign in'**
  String get signIn;

  /// No description provided for @signUp.
  ///
  /// In en, this message translates to:
  /// **'Create account'**
  String get signUp;

  /// No description provided for @signOut.
  ///
  /// In en, this message translates to:
  /// **'Sign out'**
  String get signOut;

  /// No description provided for @fullName.
  ///
  /// In en, this message translates to:
  /// **'Full name'**
  String get fullName;

  /// No description provided for @email.
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get email;

  /// No description provided for @password.
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get password;

  /// No description provided for @passwordHint.
  ///
  /// In en, this message translates to:
  /// **'At least 8 characters'**
  String get passwordHint;

  /// No description provided for @consent.
  ///
  /// In en, this message translates to:
  /// **'I agree to the privacy policy and to TEFL storing my pregnancy and child dates to personalize my content.'**
  String get consent;

  /// No description provided for @privacyPolicy.
  ///
  /// In en, this message translates to:
  /// **'Privacy policy'**
  String get privacyPolicy;

  /// No description provided for @privacyBody.
  ///
  /// In en, this message translates to:
  /// **'TEFL stores your name, email, optional phone, home area, and your children\'s optional names, gender and dates, only to personalize content. We do not store photos or national IDs. You can export or delete your data at any time from Profile, in line with Egypt\'s Personal Data Protection Law (No. 151 of 2020).'**
  String get privacyBody;

  /// No description provided for @consentRequired.
  ///
  /// In en, this message translates to:
  /// **'Please accept the privacy policy to continue.'**
  String get consentRequired;

  /// No description provided for @checkEmail.
  ///
  /// In en, this message translates to:
  /// **'Check your email to confirm your account, then sign in.'**
  String get checkEmail;

  /// No description provided for @required.
  ///
  /// In en, this message translates to:
  /// **'Required'**
  String get required;

  /// No description provided for @invalidEmail.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid email'**
  String get invalidEmail;

  /// No description provided for @tooShort.
  ///
  /// In en, this message translates to:
  /// **'Must be at least 8 characters'**
  String get tooShort;

  /// No description provided for @genericError.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong. Please try again.'**
  String get genericError;

  /// No description provided for @invalidLogin.
  ///
  /// In en, this message translates to:
  /// **'Incorrect email or password.'**
  String get invalidLogin;

  /// No description provided for @retry.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get retry;

  /// No description provided for @offlineNotice.
  ///
  /// In en, this message translates to:
  /// **'You are offline. Showing your last saved content.'**
  String get offlineNotice;

  /// No description provided for @tabHome.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get tabHome;

  /// No description provided for @tabDirectory.
  ///
  /// In en, this message translates to:
  /// **'Directory'**
  String get tabDirectory;

  /// No description provided for @tabProducts.
  ///
  /// In en, this message translates to:
  /// **'Products'**
  String get tabProducts;

  /// No description provided for @tabSaved.
  ///
  /// In en, this message translates to:
  /// **'Saved'**
  String get tabSaved;

  /// No description provided for @tabProfile.
  ///
  /// In en, this message translates to:
  /// **'Profile'**
  String get tabProfile;

  /// No description provided for @addFirst.
  ///
  /// In en, this message translates to:
  /// **'Tell us about your pregnancy or child'**
  String get addFirst;

  /// No description provided for @addFirstBody.
  ///
  /// In en, this message translates to:
  /// **'We use the dates to show content that fits your stage.'**
  String get addFirstBody;

  /// No description provided for @addNow.
  ///
  /// In en, this message translates to:
  /// **'Get started'**
  String get addNow;

  /// No description provided for @addChild.
  ///
  /// In en, this message translates to:
  /// **'Add pregnancy or child'**
  String get addChild;

  /// No description provided for @editChild.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get editChild;

  /// No description provided for @isPregnant.
  ///
  /// In en, this message translates to:
  /// **'Are you currently pregnant?'**
  String get isPregnant;

  /// No description provided for @yes.
  ///
  /// In en, this message translates to:
  /// **'Yes'**
  String get yes;

  /// No description provided for @no.
  ///
  /// In en, this message translates to:
  /// **'No'**
  String get no;

  /// No description provided for @useWeek.
  ///
  /// In en, this message translates to:
  /// **'Pregnancy week'**
  String get useWeek;

  /// No description provided for @useDueDate.
  ///
  /// In en, this message translates to:
  /// **'Due date'**
  String get useDueDate;

  /// No description provided for @weekLabel.
  ///
  /// In en, this message translates to:
  /// **'Pregnancy week (1 to 40)'**
  String get weekLabel;

  /// No description provided for @invalidWeek.
  ///
  /// In en, this message translates to:
  /// **'Enter a week from 1 to 40'**
  String get invalidWeek;

  /// No description provided for @pickDate.
  ///
  /// In en, this message translates to:
  /// **'Pick a date'**
  String get pickDate;

  /// No description provided for @birthDate.
  ///
  /// In en, this message translates to:
  /// **'Birth date'**
  String get birthDate;

  /// No description provided for @childNameOptional.
  ///
  /// In en, this message translates to:
  /// **'Name (optional)'**
  String get childNameOptional;

  /// No description provided for @gender.
  ///
  /// In en, this message translates to:
  /// **'Gender (optional)'**
  String get gender;

  /// No description provided for @boy.
  ///
  /// In en, this message translates to:
  /// **'Boy'**
  String get boy;

  /// No description provided for @girl.
  ///
  /// In en, this message translates to:
  /// **'Girl'**
  String get girl;

  /// No description provided for @save.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get save;

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @delete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get delete;

  /// No description provided for @addAnother.
  ///
  /// In en, this message translates to:
  /// **'Add another child?'**
  String get addAnother;

  /// No description provided for @addAnotherBody.
  ///
  /// In en, this message translates to:
  /// **'You can follow more than one pregnancy or child.'**
  String get addAnotherBody;

  /// No description provided for @notNow.
  ///
  /// In en, this message translates to:
  /// **'Not now'**
  String get notNow;

  /// No description provided for @myBaby.
  ///
  /// In en, this message translates to:
  /// **'My baby'**
  String get myBaby;

  /// No description provided for @myPregnancy.
  ///
  /// In en, this message translates to:
  /// **'My pregnancy'**
  String get myPregnancy;

  /// No description provided for @arrivedTitle.
  ///
  /// In en, this message translates to:
  /// **'Has your baby arrived?'**
  String get arrivedTitle;

  /// No description provided for @arrivedBody.
  ///
  /// In en, this message translates to:
  /// **'Your due date has passed. Enter the birth date to move to newborn content.'**
  String get arrivedBody;

  /// No description provided for @enterBirthDate.
  ///
  /// In en, this message translates to:
  /// **'Enter birth date'**
  String get enterBirthDate;

  /// No description provided for @thisMonth.
  ///
  /// In en, this message translates to:
  /// **'This month'**
  String get thisMonth;

  /// No description provided for @dailyTips.
  ///
  /// In en, this message translates to:
  /// **'Daily tips'**
  String get dailyTips;

  /// No description provided for @youllNeed.
  ///
  /// In en, this message translates to:
  /// **'You\'ll need'**
  String get youllNeed;

  /// No description provided for @seeAll.
  ///
  /// In en, this message translates to:
  /// **'See all'**
  String get seeAll;

  /// No description provided for @from.
  ///
  /// In en, this message translates to:
  /// **'From'**
  String get from;

  /// No description provided for @articles.
  ///
  /// In en, this message translates to:
  /// **'Articles'**
  String get articles;

  /// No description provided for @all.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get all;

  /// No description provided for @guestHome.
  ///
  /// In en, this message translates to:
  /// **'Create an account to get content for your stage'**
  String get guestHome;

  /// No description provided for @guestHomeBody.
  ///
  /// In en, this message translates to:
  /// **'As a guest you can browse the directory and product guide.'**
  String get guestHomeBody;

  /// No description provided for @signInToSave.
  ///
  /// In en, this message translates to:
  /// **'Sign in to save items'**
  String get signInToSave;

  /// No description provided for @disclaimer.
  ///
  /// In en, this message translates to:
  /// **'This is educational content and does not replace your doctor.'**
  String get disclaimer;

  /// No description provided for @source.
  ///
  /// In en, this message translates to:
  /// **'Source'**
  String get source;

  /// No description provided for @openSource.
  ///
  /// In en, this message translates to:
  /// **'Open source'**
  String get openSource;

  /// No description provided for @reviewedBy.
  ///
  /// In en, this message translates to:
  /// **'Reviewed by {name}'**
  String reviewedBy(String name);

  /// No description provided for @notReviewed.
  ///
  /// In en, this message translates to:
  /// **'Summarized from the source below. Not yet reviewed by a doctor.'**
  String get notReviewed;

  /// No description provided for @searchDirectory.
  ///
  /// In en, this message translates to:
  /// **'Search by name or specialty'**
  String get searchDirectory;

  /// No description provided for @forMyStage.
  ///
  /// In en, this message translates to:
  /// **'For my stage'**
  String get forMyStage;

  /// No description provided for @typeObstetrician.
  ///
  /// In en, this message translates to:
  /// **'Obstetricians'**
  String get typeObstetrician;

  /// No description provided for @typePediatrician.
  ///
  /// In en, this message translates to:
  /// **'Pediatricians'**
  String get typePediatrician;

  /// No description provided for @typeMaternity.
  ///
  /// In en, this message translates to:
  /// **'Maternity hospitals'**
  String get typeMaternity;

  /// No description provided for @typeChildrens.
  ///
  /// In en, this message translates to:
  /// **'Children\'s hospitals'**
  String get typeChildrens;

  /// No description provided for @typeNursery.
  ///
  /// In en, this message translates to:
  /// **'Nurseries'**
  String get typeNursery;

  /// No description provided for @typeSchool.
  ///
  /// In en, this message translates to:
  /// **'Schools'**
  String get typeSchool;

  /// No description provided for @allAreas.
  ///
  /// In en, this message translates to:
  /// **'All areas'**
  String get allAreas;

  /// No description provided for @area.
  ///
  /// In en, this message translates to:
  /// **'Area'**
  String get area;

  /// No description provided for @list.
  ///
  /// In en, this message translates to:
  /// **'List'**
  String get list;

  /// No description provided for @map.
  ///
  /// In en, this message translates to:
  /// **'Map'**
  String get map;

  /// No description provided for @loadMore.
  ///
  /// In en, this message translates to:
  /// **'Load more'**
  String get loadMore;

  /// No description provided for @noResults.
  ///
  /// In en, this message translates to:
  /// **'No results found.'**
  String get noResults;

  /// No description provided for @call.
  ///
  /// In en, this message translates to:
  /// **'Call'**
  String get call;

  /// No description provided for @directions.
  ///
  /// In en, this message translates to:
  /// **'Directions'**
  String get directions;

  /// No description provided for @website.
  ///
  /// In en, this message translates to:
  /// **'Open listing'**
  String get website;

  /// No description provided for @approxLocation.
  ///
  /// In en, this message translates to:
  /// **'Approximate location'**
  String get approxLocation;

  /// No description provided for @lastUpdated.
  ///
  /// In en, this message translates to:
  /// **'Last updated {date}'**
  String lastUpdated(String date);

  /// No description provided for @feesPerVisit.
  ///
  /// In en, this message translates to:
  /// **'{amount} per visit'**
  String feesPerVisit(String amount);

  /// No description provided for @feesPerYear.
  ///
  /// In en, this message translates to:
  /// **'{amount} per year'**
  String feesPerYear(String amount);

  /// No description provided for @feesPerMonth.
  ///
  /// In en, this message translates to:
  /// **'{amount} per month'**
  String feesPerMonth(String amount);

  /// No description provided for @feesContact.
  ///
  /// In en, this message translates to:
  /// **'Contact for fees'**
  String get feesContact;

  /// No description provided for @compare.
  ///
  /// In en, this message translates to:
  /// **'Compare'**
  String get compare;

  /// No description provided for @compareCount.
  ///
  /// In en, this message translates to:
  /// **'Compare ({count})'**
  String compareCount(int count);

  /// No description provided for @compareLimit.
  ///
  /// In en, this message translates to:
  /// **'You can compare up to 3 of the same type.'**
  String get compareLimit;

  /// No description provided for @location.
  ///
  /// In en, this message translates to:
  /// **'Location'**
  String get location;

  /// No description provided for @fees.
  ///
  /// In en, this message translates to:
  /// **'Fees'**
  String get fees;

  /// No description provided for @curricula.
  ///
  /// In en, this message translates to:
  /// **'Curricula'**
  String get curricula;

  /// No description provided for @languages.
  ///
  /// In en, this message translates to:
  /// **'Languages'**
  String get languages;

  /// No description provided for @educationalStages.
  ///
  /// In en, this message translates to:
  /// **'Stages'**
  String get educationalStages;

  /// No description provided for @services.
  ///
  /// In en, this message translates to:
  /// **'Services'**
  String get services;

  /// No description provided for @activities.
  ///
  /// In en, this message translates to:
  /// **'Activities'**
  String get activities;

  /// No description provided for @admission.
  ///
  /// In en, this message translates to:
  /// **'Admission'**
  String get admission;

  /// No description provided for @minAge.
  ///
  /// In en, this message translates to:
  /// **'Minimum age'**
  String get minAge;

  /// No description provided for @ageRange.
  ///
  /// In en, this message translates to:
  /// **'Age range'**
  String get ageRange;

  /// No description provided for @workingHours.
  ///
  /// In en, this message translates to:
  /// **'Working hours'**
  String get workingHours;

  /// No description provided for @transport.
  ///
  /// In en, this message translates to:
  /// **'Transport'**
  String get transport;

  /// No description provided for @months.
  ///
  /// In en, this message translates to:
  /// **'{n} months'**
  String months(int n);

  /// No description provided for @notAvailable.
  ///
  /// In en, this message translates to:
  /// **'Not available'**
  String get notAvailable;

  /// No description provided for @allStages.
  ///
  /// In en, this message translates to:
  /// **'All stages'**
  String get allStages;

  /// No description provided for @bestPrice.
  ///
  /// In en, this message translates to:
  /// **'Best price'**
  String get bestPrice;

  /// No description provided for @whereToBuy.
  ///
  /// In en, this message translates to:
  /// **'Where to buy'**
  String get whereToBuy;

  /// No description provided for @buy.
  ///
  /// In en, this message translates to:
  /// **'Open store'**
  String get buy;

  /// No description provided for @outOfStock.
  ///
  /// In en, this message translates to:
  /// **'Out of stock'**
  String get outOfStock;

  /// No description provided for @inStock.
  ///
  /// In en, this message translates to:
  /// **'In stock'**
  String get inStock;

  /// No description provided for @priceOld.
  ///
  /// In en, this message translates to:
  /// **'Price may be outdated'**
  String get priceOld;

  /// No description provided for @nothingSaved.
  ///
  /// In en, this message translates to:
  /// **'Nothing saved yet.'**
  String get nothingSaved;

  /// No description provided for @profile.
  ///
  /// In en, this message translates to:
  /// **'Profile'**
  String get profile;

  /// No description provided for @phoneOptional.
  ///
  /// In en, this message translates to:
  /// **'Phone (optional)'**
  String get phoneOptional;

  /// No description provided for @homeArea.
  ///
  /// In en, this message translates to:
  /// **'Home area'**
  String get homeArea;

  /// No description provided for @language.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get language;

  /// No description provided for @arabic.
  ///
  /// In en, this message translates to:
  /// **'العربية'**
  String get arabic;

  /// No description provided for @english.
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get english;

  /// No description provided for @myChildren.
  ///
  /// In en, this message translates to:
  /// **'My pregnancies and children'**
  String get myChildren;

  /// No description provided for @notifications.
  ///
  /// In en, this message translates to:
  /// **'Notifications'**
  String get notifications;

  /// No description provided for @noNotifications.
  ///
  /// In en, this message translates to:
  /// **'No notifications yet.'**
  String get noNotifications;

  /// No description provided for @exportData.
  ///
  /// In en, this message translates to:
  /// **'Export my data'**
  String get exportData;

  /// No description provided for @exported.
  ///
  /// In en, this message translates to:
  /// **'Your data was copied to the clipboard.'**
  String get exported;

  /// No description provided for @deleteAccount.
  ///
  /// In en, this message translates to:
  /// **'Delete account'**
  String get deleteAccount;

  /// No description provided for @deleteAccountBody.
  ///
  /// In en, this message translates to:
  /// **'This permanently deletes your account, children and saved items. This cannot be undone.'**
  String get deleteAccountBody;

  /// No description provided for @saved.
  ///
  /// In en, this message translates to:
  /// **'Saved'**
  String get saved;

  /// No description provided for @guestProfile.
  ///
  /// In en, this message translates to:
  /// **'Sign in to manage your profile'**
  String get guestProfile;

  /// No description provided for @verifyTitle.
  ///
  /// In en, this message translates to:
  /// **'Verify your email'**
  String get verifyTitle;

  /// No description provided for @verifyBody.
  ///
  /// In en, this message translates to:
  /// **'Enter the code we sent to'**
  String get verifyBody;

  /// No description provided for @codeLabel.
  ///
  /// In en, this message translates to:
  /// **'Code'**
  String get codeLabel;

  /// No description provided for @verify.
  ///
  /// In en, this message translates to:
  /// **'Verify'**
  String get verify;

  /// No description provided for @resend.
  ///
  /// In en, this message translates to:
  /// **'Resend code'**
  String get resend;

  /// No description provided for @resendIn.
  ///
  /// In en, this message translates to:
  /// **'Resend code in {seconds}s'**
  String resendIn(int seconds);

  /// No description provided for @codeInvalid.
  ///
  /// In en, this message translates to:
  /// **'This code is incorrect or has expired.'**
  String get codeInvalid;

  /// No description provided for @codeResent.
  ///
  /// In en, this message translates to:
  /// **'A new code was sent.'**
  String get codeResent;

  /// No description provided for @accountExists.
  ///
  /// In en, this message translates to:
  /// **'This email already has an account. Please sign in.'**
  String get accountExists;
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
      'that was used.');
}
