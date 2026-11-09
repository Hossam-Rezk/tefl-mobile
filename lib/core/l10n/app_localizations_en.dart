// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appName => 'TEFL';

  @override
  String get tagline => 'With you from pregnancy to school age';

  @override
  String get chooseLanguage => 'Choose your language';

  @override
  String get getStarted => 'Create account';

  @override
  String get haveAccount => 'I already have an account';

  @override
  String get continueGuest => 'Browse as a guest';

  @override
  String get signIn => 'Sign in';

  @override
  String get signUp => 'Create account';

  @override
  String get signOut => 'Sign out';

  @override
  String get fullName => 'Full name';

  @override
  String get email => 'Email';

  @override
  String get password => 'Password';

  @override
  String get passwordHint => 'At least 8 characters';

  @override
  String get consent =>
      'I agree to the privacy policy and to TEFL storing my pregnancy and child dates to personalize my content.';

  @override
  String get privacyPolicy => 'Privacy policy';

  @override
  String get privacyBody =>
      'TEFL stores your name, email, optional phone, home area, and your children\'s optional names, gender and dates, only to personalize content. We do not store photos or national IDs. You can export or delete your data at any time from Profile, in line with Egypt\'s Personal Data Protection Law (No. 151 of 2020).';

  @override
  String get consentRequired => 'Please accept the privacy policy to continue.';

  @override
  String get checkEmail =>
      'Check your email to confirm your account, then sign in.';

  @override
  String get required => 'Required';

  @override
  String get invalidEmail => 'Enter a valid email';

  @override
  String get tooShort => 'Must be at least 8 characters';

  @override
  String get genericError => 'Something went wrong. Please try again.';

  @override
  String get invalidLogin => 'Incorrect email or password.';

  @override
  String get retry => 'Try again';

  @override
  String get offlineNotice =>
      'You are offline. Showing your last saved content.';

  @override
  String get tabHome => 'Home';

  @override
  String get tabDirectory => 'Directory';

  @override
  String get tabProducts => 'Products';

  @override
  String get tabSaved => 'Saved';

  @override
  String get tabProfile => 'Profile';

  @override
  String get addFirst => 'Tell us about your pregnancy or child';

  @override
  String get addFirstBody =>
      'We use the dates to show content that fits your stage.';

  @override
  String get addNow => 'Get started';

  @override
  String get addChild => 'Add pregnancy or child';

  @override
  String get editChild => 'Edit';

  @override
  String get isPregnant => 'Are you currently pregnant?';

  @override
  String get yes => 'Yes';

  @override
  String get no => 'No';

  @override
  String get useWeek => 'Pregnancy week';

  @override
  String get useDueDate => 'Due date';

  @override
  String get weekLabel => 'Pregnancy week (1 to 40)';

  @override
  String get invalidWeek => 'Enter a week from 1 to 40';

  @override
  String get pickDate => 'Pick a date';

  @override
  String get birthDate => 'Birth date';

  @override
  String get childNameOptional => 'Name (optional)';

  @override
  String get gender => 'Gender (optional)';

  @override
  String get boy => 'Boy';

  @override
  String get girl => 'Girl';

  @override
  String get save => 'Save';

  @override
  String get cancel => 'Cancel';

  @override
  String get delete => 'Delete';

  @override
  String get addAnother => 'Add another child?';

  @override
  String get addAnotherBody =>
      'You can follow more than one pregnancy or child.';

  @override
  String get notNow => 'Not now';

  @override
  String get myBaby => 'My baby';

  @override
  String get myPregnancy => 'My pregnancy';

  @override
  String get arrivedTitle => 'Has your baby arrived?';

  @override
  String get arrivedBody =>
      'Your due date has passed. Enter the birth date to move to newborn content.';

  @override
  String get enterBirthDate => 'Enter birth date';

  @override
  String get thisMonth => 'This month';

  @override
  String get dailyTips => 'Daily tips';

  @override
  String get youllNeed => 'You\'ll need';

  @override
  String get seeAll => 'See all';

  @override
  String get from => 'From';

  @override
  String get articles => 'Articles';

  @override
  String get all => 'All';

  @override
  String get guestHome => 'Create an account to get content for your stage';

  @override
  String get guestHomeBody =>
      'As a guest you can browse the directory and product guide.';

  @override
  String get signInToSave => 'Sign in to save items';

  @override
  String get disclaimer =>
      'This is educational content and does not replace your doctor.';

  @override
  String get source => 'Source';

  @override
  String get openSource => 'Open source';

  @override
  String reviewedBy(String name) {
    return 'Reviewed by $name';
  }

  @override
  String get notReviewed =>
      'Summarized from the source below. Not yet reviewed by a doctor.';

  @override
  String get searchDirectory => 'Search by name or specialty';

  @override
  String get forMyStage => 'For my stage';

  @override
  String get typeObstetrician => 'Obstetricians';

  @override
  String get typePediatrician => 'Pediatricians';

  @override
  String get typeMaternity => 'Maternity hospitals';

  @override
  String get typeChildrens => 'Children\'s hospitals';

  @override
  String get typeNursery => 'Nurseries';

  @override
  String get typeSchool => 'Schools';

  @override
  String get allAreas => 'All areas';

  @override
  String get area => 'Area';

  @override
  String get list => 'List';

  @override
  String get map => 'Map';

  @override
  String get loadMore => 'Load more';

  @override
  String get noResults => 'No results found.';

  @override
  String get call => 'Call';

  @override
  String get directions => 'Directions';

  @override
  String get website => 'Open listing';

  @override
  String get approxLocation => 'Approximate location';

  @override
  String lastUpdated(String date) {
    return 'Last updated $date';
  }

  @override
  String feesPerVisit(String amount) {
    return '$amount per visit';
  }

  @override
  String feesPerYear(String amount) {
    return '$amount per year';
  }

  @override
  String feesPerMonth(String amount) {
    return '$amount per month';
  }

  @override
  String get feesContact => 'Contact for fees';

  @override
  String get compare => 'Compare';

  @override
  String compareCount(int count) {
    return 'Compare ($count)';
  }

  @override
  String get compareLimit => 'You can compare up to 3 of the same type.';

  @override
  String get location => 'Location';

  @override
  String get fees => 'Fees';

  @override
  String get curricula => 'Curricula';

  @override
  String get languages => 'Languages';

  @override
  String get educationalStages => 'Stages';

  @override
  String get services => 'Services';

  @override
  String get activities => 'Activities';

  @override
  String get admission => 'Admission';

  @override
  String get minAge => 'Minimum age';

  @override
  String get ageRange => 'Age range';

  @override
  String get workingHours => 'Working hours';

  @override
  String get transport => 'Transport';

  @override
  String months(int n) {
    return '$n months';
  }

  @override
  String get notAvailable => 'Not available';

  @override
  String get allStages => 'All stages';

  @override
  String get bestPrice => 'Best price';

  @override
  String get whereToBuy => 'Where to buy';

  @override
  String get buy => 'Open store';

  @override
  String get outOfStock => 'Out of stock';

  @override
  String get inStock => 'In stock';

  @override
  String get priceOld => 'Price may be outdated';

  @override
  String get nothingSaved => 'Nothing saved yet.';

  @override
  String get profile => 'Profile';

  @override
  String get phoneOptional => 'Phone (optional)';

  @override
  String get homeArea => 'Home area';

  @override
  String get language => 'Language';

  @override
  String get arabic => 'العربية';

  @override
  String get english => 'English';

  @override
  String get myChildren => 'My pregnancies and children';

  @override
  String get notifications => 'Notifications';

  @override
  String get noNotifications => 'No notifications yet.';

  @override
  String get exportData => 'Export my data';

  @override
  String get exported => 'Your data was copied to the clipboard.';

  @override
  String get deleteAccount => 'Delete account';

  @override
  String get deleteAccountBody =>
      'This permanently deletes your account, children and saved items. This cannot be undone.';

  @override
  String get saved => 'Saved';

  @override
  String get guestProfile => 'Sign in to manage your profile';

  @override
  String get verifyTitle => 'Verify your email';

  @override
  String get verifyBody => 'Enter the code we sent to';

  @override
  String get codeLabel => 'Code';

  @override
  String get verify => 'Verify';

  @override
  String get resend => 'Resend code';

  @override
  String resendIn(int seconds) {
    return 'Resend code in ${seconds}s';
  }

  @override
  String get codeInvalid => 'This code is incorrect or has expired.';

  @override
  String get codeResent => 'A new code was sent.';

  @override
  String get accountExists =>
      'This email already has an account. Please sign in.';
}
