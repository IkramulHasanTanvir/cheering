// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Bengali Bangla (`bn`).
class AppLocalizationsBn extends AppLocalizations {
  AppLocalizationsBn([String locale = 'bn']) : super(locale);

  @override
  String get appName => 'চিয়ারিং পার্টনার';

  @override
  String get loginTitle => 'স্বাগতম';

  @override
  String get loginSubtitle => 'এগিয়ে যেতে লগইন করুন';

  @override
  String get loginButton => 'লগইন করুন';

  @override
  String get registerTitle => 'অ্যাকাউন্ট তৈরি করুন';

  @override
  String get registerButton => 'সাইন আপ';

  @override
  String get logoutButton => 'লগ আউট';

  @override
  String get otpTitle => 'নম্বর যাচাই করুন';

  @override
  String otpSubtitle(String phone) {
    return '$phone নম্বরে পাঠানো ৬-ডিজিটের কোডটি লিখুন';
  }

  @override
  String get emailLabel => 'ইমেইল';

  @override
  String get passwordLabel => 'পাসওয়ার্ড';

  @override
  String get phoneLabel => 'ফোন নম্বর';

  @override
  String get nameLabel => 'পুরো নাম';

  @override
  String get homeTitle => 'হোম';

  @override
  String get settingsTitle => 'সেটিংস';

  @override
  String get languageLabel => 'ভাষা';

  @override
  String get themeLabel => 'থিম';

  @override
  String get themeDark => 'ডার্ক';

  @override
  String get themeLight => 'লাইট';

  @override
  String get themeSystem => 'সিস্টেম';

  @override
  String get errorGeneric => 'কিছু একটা ভুল হয়েছে। আবার চেষ্টা করুন।';

  @override
  String get errorNetwork => 'ইন্টারনেট সংযোগ নেই।';

  @override
  String get errorUnauthorized => 'সেশন শেষ হয়ে গেছে। আবার লগইন করুন।';

  @override
  String get retryButton => 'আবার চেষ্টা করুন';

  @override
  String get loadingText => 'লোড হচ্ছে...';

  @override
  String get getStartedButton => 'শুরু করুন';

  @override
  String get splashTitle => 'চিয়ারিং';

  @override
  String get splashSubtitle => 'সবকিছু অর্ডার করুন';

  @override
  String get onboardingTitle1 => 'খাবার অর্ডার ও রাইড বুকিং';

  @override
  String get onboardingSubtitle1 =>
      'খুব সহজেই ফাস্ট ফুড ডেলিভারি, ইনস্ট্যান্ট রাইড বুকিং এবং বিশ্বস্ত দৈনন্দিন সেবা উপভোগ করুন।';

  @override
  String get onboardingTitle2 => 'মুহূর্তেই পে ও টপ আপ করুন';

  @override
  String get onboardingSubtitle2 =>
      'সহজে ও নিরাপদে ওয়ালেটে টাকা যোগ করুন, পেমেন্ট করুন এবং যেকোনো সময় আপনার ওয়ালেট ম্যানেজ করুন।';

  @override
  String get onboardingTitle3 => 'প্রতিদিন শপিং করুন ও সেভ করুন';

  @override
  String get onboardingSubtitle3 =>
      'গ্রোসারি কিনুন, ওষুধ অর্ডার করুন, দারুণ সব ডিলস এক্সপ্লোর করুন এবং আপনার প্রয়োজনীয় সবকিছু এক অ্যাপেই পান।';

  @override
  String get favoritesTitle => 'আমার পছন্দের তালিকা';

  @override
  String get favoritesEmptyTitle => 'আপনার পছন্দের তালিকা খালি';

  @override
  String get favoritesEmptyMessage =>
      'আপনি এখনো পছন্দের তালিকায় কিছু যোগ করেননি';

  @override
  String get favoritesExploreButton => 'এক্সপ্লোর শুরু করুন';

  @override
  String get favoritesLoadFailed => 'পছন্দের তালিকা লোড করা যায়নি';

  @override
  String get aConcernOf => 'একটি প্রতিষ্ঠান: ';

  @override
  String get privacyPolicy => 'প্রাইভেসি পলিসি';

  @override
  String get termsConditions => 'শর্তাবলী';

  @override
  String get ourStory => 'আমাদের গল্প';

  @override
  String get aboutUs => 'আমাদের সম্পর্কে';

  @override
  String get saveAddress => 'ঠিকানা সংরক্ষণ';

  @override
  String get phoneNumber => 'ফোন নম্বর';

  @override
  String get landmarkHelpsTheRiderFind =>
      'ল্যান্ডমার্ক (রাইডারকে খুঁজে পেতে সাহায্য করে)';

  @override
  String get typeYouLocation => 'আপনার লোকেশন লিখুন';

  @override
  String get area => 'এলাকা';

  @override
  String get houseRoadBlock => 'বাড়ি / রোড / ব্লক';

  @override
  String get addAddress => 'ঠিকানা যোগ করুন';

  @override
  String get savedAddress => 'সংরক্ষিত ঠিকানা';

  @override
  String get myAddress => 'আমার ঠিকানা';

  @override
  String get searchYourArea => 'আপনার এলাকা খুঁজুন ...';

  @override
  String get pleaseSelectYourLocationOn => 'ম্যাপে আপনার লোকেশন বেছে নিন';

  @override
  String get change => 'পরিবর্তন';

  @override
  String get tapToAddYourLocation => 'লোকেশন যোগ করতে ট্যাপ করুন';

  @override
  String get enterManually => 'নিজে লিখুন';

  @override
  String get useCurrentLocation => 'বর্তমান লোকেশন ব্যবহার করুন';

  @override
  String get delete => 'মুছে ফেলুন';

  @override
  String get setAsDefault => 'ডিফল্ট করুন';

  @override
  String get edit => 'এডিট';

  @override
  String get deliveryTo => 'ডেলিভারি ঠিকানা';

  @override
  String get addYourDeliveryAddressFor =>
      'দ্রুত চেকআউটের জন্য\nআপনার ডেলিভারি ঠিকানা যোগ করুন';

  @override
  String get noSavedAddress => 'কোনো সংরক্ষিত ঠিকানা নেই';

  @override
  String get confirmLocation => 'লোকেশন নিশ্চিত করুন';

  @override
  String get clear => 'মুছুন';

  @override
  String get noPlacesFoundTryAdding =>
      'কোনো জায়গা পাওয়া যায়নি। এলাকা ও শহর লিখে দেখুন, যেমন ধানমন্ডি, ঢাকা';

  @override
  String get other => 'অন্যান্য';

  @override
  String get work => 'অফিস';

  @override
  String get saveAs => 'হিসেবে সংরক্ষণ';

  @override
  String get setAnotherAddressAsDefault =>
      'এটি মুছার আগে অন্য ঠিকানাকে ডিফল্ট করুন';

  @override
  String get tapToSave => 'সংরক্ষণ করতে ট্যাপ করুন';

  @override
  String get defaultLabel => 'ডিফল্ট';

  @override
  String get confirm => 'নিশ্চিত করুন';

  @override
  String get yourName => 'আপনার নাম';

  @override
  String get enterYourNameToFinish =>
      'অ্যাকাউন্ট তৈরি শেষ করতে আপনার নাম লিখুন।';

  @override
  String get tellUsAboutYou => 'আপনার সম্পর্কে বলুন';

  @override
  String get continueWithGoogle => 'Google দিয়ে চালিয়ে যান';

  @override
  String get or => '   অথবা   ';

  @override
  String get enterYourEmail => 'আপনার ইমেইল লিখুন';

  @override
  String get hiWelcomeBack => 'হাই, আবার স্বাগতম! 👋';

  @override
  String get maybeLater => 'পরে করব';

  @override
  String get optionalEnableForFasterSign =>
      'ঐচ্ছিক — দ্রুত লগইনের জন্য চালু করুন, অথবা অ্যাপে যান।';

  @override
  String get sendResetCode => 'রিসেট কোড পাঠান';

  @override
  String get enterTheEmailAssociatedWith =>
      'আপনার অ্যাকাউন্টের ইমেইল দিন, আমরা একটি ভেরিফিকেশন কোড পাঠাব।';

  @override
  String get forgotPassword => 'পাসওয়ার্ড ভুলে গেছেন? 🔐';

  @override
  String get didnTReceiveCode => 'কোড পাননি?';

  @override
  String get confirmSubmit => 'নিশ্চিত করে জমা দিন';

  @override
  String verificationCodeSent(Object email) {
    return '$email এ একটি ভেরিফিকেশন কোড পাঠানো হয়েছে';
  }

  @override
  String get enterOtp => 'OTP দিন';

  @override
  String get loginWithPassword => 'পাসওয়ার্ড দিয়ে লগইন';

  @override
  String get forgotPassword2 => 'পাসওয়ার্ড ভুলে গেছেন?';

  @override
  String get enterYourPassword => 'আপনার পাসওয়ার্ড লিখুন';

  @override
  String enterYourPasswordFor(Object email) {
    return '$email এর পাসওয়ার্ড লিখুন';
  }

  @override
  String get resetPassword => 'পাসওয়ার্ড রিসেট';

  @override
  String get reEnterPassword => 'আবার পাসওয়ার্ড লিখুন';

  @override
  String get newPassword => 'নতুন পাসওয়ার্ড';

  @override
  String get enterYourDesiredPasswordIn =>
      'দুই ঘরেই আপনার নতুন পাসওয়ার্ড লিখুন।';

  @override
  String get setPassword => 'পাসওয়ার্ড সেট করুন';

  @override
  String get yourPasswordHasBeenUpdated =>
      'আপনার পাসওয়ার্ড আপডেট হয়েছে। চালিয়ে যেতে নতুন পাসওয়ার্ড দিয়ে লগইন করুন।';

  @override
  String get passwordChanged => 'পাসওয়ার্ড পরিবর্তন হয়েছে!';

  @override
  String get loginSignUp => 'লগইন / সাইন আপ';

  @override
  String get cancel => 'বাতিল';

  @override
  String get logInToYourCheering => 'আপনার Cheering অ্যাকাউন্টে লগইন করুন';

  @override
  String get looksLikeYouHavenT =>
      'মনে হচ্ছে আপনি এখনো কিছু যোগ করেননি।\nশুরু করতে রেস্টুরেন্ট দেখুন।';

  @override
  String get yourCartIsEmpty => 'আপনার কার্ট খালি';

  @override
  String get pickupModeIsNotAvailable => 'পিকআপ অপশন এখনো চালু হয়নি';

  @override
  String get yourCart => 'আপনার কার্ট';

  @override
  String get paymentMethod => 'পেমেন্ট পদ্ধতি';

  @override
  String get placeOrder => 'অর্ডার করুন';

  @override
  String get checkout => 'চেকআউট';

  @override
  String get backToHome => 'হোমে ফিরে যান';

  @override
  String get trackOrder => 'অর্ডার ট্র্যাক করুন';

  @override
  String get orderId => 'অর্ডার আইডি';

  @override
  String preparingOrderEta(Object restaurantName, Object eta) {
    return '$restaurantName আপনার অর্ডার তৈরি করছে।\nআনুমানিক ডেলিভারি ~ $eta মিনিটে।';
  }

  @override
  String get orderPlaced => 'অর্ডার সম্পন্ন!';

  @override
  String modifyCountdown(Object seconds) {
    return 'পরিবর্তন (00:0$seconds)';
  }

  @override
  String get pleaseWaitAMomentWhile =>
      'আপনার অর্ডার নিশ্চিত করা হচ্ছে, একটু অপেক্ষা করুন। বেশি সময় লাগবে না';

  @override
  String get placingYourOrder => 'আপনার অর্ডার করা হচ্ছে...';

  @override
  String get billDetails => 'বিলের বিবরণ';

  @override
  String get viewDetailsBillings => 'বিলের বিস্তারিত দেখুন';

  @override
  String get includingFeeTaxes => '(ফি ও ট্যাক্সসহ)\n';

  @override
  String get total => 'মোট ';

  @override
  String get addOns => 'অ্যাড-অন';

  @override
  String get addMoreItems => 'আরও আইটেম যোগ করুন';

  @override
  String itemsCount(Object itemCount) {
    return '$itemCountটি আইটেম';
  }

  @override
  String etaRange(Object etaMinMinutes, Object etaMaxMinutes) {
    return '$etaMinMinutes-$etaMaxMinutes মিনিট';
  }

  @override
  String get payWhenYourOrderArrives => 'অর্ডার পৌঁছালে টাকা দিন';

  @override
  String get cashOnDelivery => 'ক্যাশ অন ডেলিভারি';

  @override
  String get tipGoesRightToThe => 'টিপের ১০০% সরাসরি রাইডার পাবেন।';

  @override
  String get tipToYourRider => 'রাইডারকে টিপ দিন';

  @override
  String get noMessagesYet => 'এখনো কোনো মেসেজ নেই';

  @override
  String get cellularCallIsNotAvailable => 'মোবাইল কল করা যাচ্ছে না';

  @override
  String get typeAMessage => 'মেসেজ লিখুন ...';

  @override
  String get weAreWorkingHardTo =>
      'আপনার জন্য একটি প্রাণবন্ত কমিউনিটি তৈরিতে আমরা কাজ করছি। নতুন আপডেটের জন্য সাথে থাকুন!';

  @override
  String get comingSoon => 'শীঘ্রই আসছে!';

  @override
  String get community => 'কমিউনিটি';

  @override
  String get noRestaurantsFound => 'কোনো রেস্টুরেন্ট পাওয়া যায়নি';

  @override
  String get searchForRestaurant => 'রেস্টুরেন্ট খুঁজুন...';

  @override
  String get noMenuAvailable => 'কোনো মেনু নেই';

  @override
  String get restaurantIsCurrentlyClosed => 'রেস্টুরেন্ট এখন বন্ধ';

  @override
  String get close => 'বন্ধ';

  @override
  String get category => 'ক্যাটাগরি';

  @override
  String get allRestaurants => 'সব রেস্টুরেন্ট';

  @override
  String get discoverWhatEveryoneSEating => 'সবাই কী খাচ্ছে দেখুন';

  @override
  String get bites => 'বাইটস 🔥';

  @override
  String prepTime(Object avgPrepTimeMins) {
    return ' $avgPrepTimeMins মিনিট';
  }

  @override
  String get closedForNow => 'এখন\nবন্ধ';

  @override
  String get thisRestaurantIsCurrentlyClosed => 'এই রেস্টুরেন্ট এখন বন্ধ।';

  @override
  String get topRestaurants => 'সেরা রেস্টুরেন্ট';

  @override
  String get foodNear => 'কাছের খাবার 🔥';

  @override
  String get todaySDeals => 'আজকের অফার';

  @override
  String get topSellers => 'সর্বাধিক বিক্রিত';

  @override
  String get viewCart => 'কার্ট দেখুন';

  @override
  String get chooseVariant => 'ভ্যারিয়েন্ট বেছে নিন';

  @override
  String added(Object count) {
    return '$countটি যোগ হয়েছে';
  }

  @override
  String distanceDot(Object distance) {
    return '  •  $distance কিমি';
  }

  @override
  String get view => 'দেখুন';

  @override
  String get searchMenu => 'মেনুতে খুঁজুন';

  @override
  String distanceLine(Object distanceKm) {
    return ' $distanceKm কিমি\n';
  }

  @override
  String get fastest => 'সবচেয়ে দ্রুত';

  @override
  String get rating => 'রেটিং ৪+';

  @override
  String get under => '৳৩০০ এর নিচে';

  @override
  String prepTimePadded(Object avgPrepTimeMins) {
    return ' $avgPrepTimeMins মিনিট  ';
  }

  @override
  String ratingCountLabel(Object ratingCount) {
    return '($ratingCount রিভিউ) · ';
  }

  @override
  String get closedForNow2 => 'এখন বন্ধ';

  @override
  String viewCartTotal(Object total) {
    return 'কার্ট দেখুন · ৳$total';
  }

  @override
  String get trackOrder2 => 'অর্ডার ট্র্যাক করুন';

  @override
  String get orderAgain => 'আবার অর্ডার করুন';

  @override
  String get rateOrder => 'অর্ডার রেট করুন';

  @override
  String orderIn(Object scheduledFor) {
    return '$scheduledFor এ অর্ডার';
  }

  @override
  String get unableToLoadOrder => 'অর্ডার লোড করা যায়নি';

  @override
  String get orderDetails => 'অর্ডারের বিবরণ';

  @override
  String get looksLikeYouHavenT2 =>
      'মনে হচ্ছে আপনার এখনো কোনো অর্ডার নেই।\nক্যাটাগরি দেখে এখনই অর্ডার করুন।';

  @override
  String get noOrderYet => 'এখনো কোনো অর্ডার নেই';

  @override
  String get order => 'অর্ডার';

  @override
  String get submitReview => 'রিভিউ জমা দিন';

  @override
  String get rateYourOrder => 'আপনার অর্ডার রেট করুন';

  @override
  String get thankYouYourReviewHas => 'ধন্যবাদ! আপনার রিভিউ জমা হয়েছে।';

  @override
  String get deliveredTo => 'ডেলিভারি দেওয়া হয়েছে';

  @override
  String scheduledAt(Object scheduledFor) {
    return '$scheduledFor এ নির্ধারিত';
  }

  @override
  String get yourOrdersWillAppearHere => 'অর্ডার করলে এখানে দেখা যাবে।';

  @override
  String get tellUsWhatYouLiked =>
      'কী ভালো লেগেছে বা কী আরও ভালো হতে পারত বলুন...';

  @override
  String get leaveACommentOptional => 'মন্তব্য লিখুন (ঐচ্ছিক)';

  @override
  String get rateRestaurant => 'রেস্টুরেন্ট রেট করুন';

  @override
  String get whatWentWell => 'কী ভালো হয়েছে?';

  @override
  String get yourFeedbackHelpsOtherCustomers =>
      'আপনার মতামত অন্য গ্রাহক ও রেস্টুরেন্টকে সাহায্য করে';

  @override
  String howWas(Object restaurantName) {
    return '$restaurantName কেমন ছিল?';
  }

  @override
  String deliveredInMins(Object deliveryMinutes) {
    return '$deliveryMinutes মিনিটে ডেলিভারি হয়েছে';
  }

  @override
  String get rateYourRider => 'রাইডারকে রেট করুন';

  @override
  String get saveChanges => 'পরিবর্তন সংরক্ষণ';

  @override
  String get fullName => 'পুরো নাম';

  @override
  String get accountSettings => 'অ্যাকাউন্ট সেটিংস';

  @override
  String get youWillNeedToLogin => 'অ্যাকাউন্টে ঢুকতে আবার লগইন করতে হবে';

  @override
  String get areYouSureWantTo => 'আপনি কি নিশ্চিত\nলগআউট করতে চান?';

  @override
  String get logout => 'লগআউট';

  @override
  String get aboutUs2 => 'আমাদের সম্পর্কে';

  @override
  String get helpCenter => 'হেল্প সেন্টার';

  @override
  String get support => 'সাপোর্ট';

  @override
  String get address => 'ঠিকানা';

  @override
  String get editProfile => 'প্রোফাইল এডিট';

  @override
  String get myAccount => 'আমার অ্যাকাউন্ট';

  @override
  String get profile => 'প্রোফাইল';

  @override
  String get loginSignUp2 => 'লগইন / সাইন আপ';

  @override
  String get signInToAccessYour =>
      'অর্ডার, সেটিংস, রিওয়ার্ড ও বিশেষ সুবিধা পেতে লগইন করুন';

  @override
  String get welcomeToCheering => 'Cheering এ স্বাগতম';

  @override
  String get noResultsFound => 'কোনো ফলাফল পাওয়া যায়নি';

  @override
  String get searchFood => 'খাবার খুঁজুন';

  @override
  String get sort => 'সাজান';

  @override
  String get reset => 'রিসেট';

  @override
  String get filterSort => 'ফিল্টার ও সাজান';

  @override
  String get recentSearches => 'সাম্প্রতিক সার্চ';

  @override
  String get dishes => 'খাবার';

  @override
  String get restaurants => 'রেস্টুরেন্ট';

  @override
  String get topPicsForYou => 'আপনার জন্য সেরা বাছাই';

  @override
  String get allStores => 'সব স্টোর';

  @override
  String get searchForProductOrBrands => 'পণ্য বা ব্র্যান্ড খুঁজুন...';

  @override
  String get grocery => 'গ্রোসারি';

  @override
  String get searchForHelp => 'সাহায্য খুঁজুন';

  @override
  String get youCanToggleStoreStatus =>
      'স্টোর সেটিংস বা ড্যাশবোর্ড থেকে স্টোরের অবস্থা পরিবর্তন করতে পারবেন।';

  @override
  String get howDoIPauseMy => 'আমি কীভাবে আমার স্টোর বন্ধ রাখব?';

  @override
  String get yourRatingIsAnAverage =>
      'গত ৯০ দিনের গ্রাহক রিভিউয়ের গড় থেকে আপনার রেটিং হিসাব হয়।';

  @override
  String get howIsMyRatingCalculated => 'আমার রেটিং কীভাবে হিসাব হয়?';

  @override
  String get payoutsAreProcessedInstantlyTo =>
      'মোবাইল ওয়ালেটে পেমেন্ট সাথে সাথে যায়, ব্যাংকে ১–২ কর্মদিবসের মধ্যে।';

  @override
  String get whenDoPayoutsArrive => 'পেমেন্ট কখন আসে?';

  @override
  String get youCanReachOurSupport =>
      'অ্যাপের “যোগাযোগ করুন” অপশন থেকে আমাদের সাপোর্ট টিমের সাথে যোগাযোগ করতে পারবেন।';

  @override
  String get howDoRefundsWork => 'রিফান্ড কীভাবে কাজ করে?';

  @override
  String get youCanAddOrEdit =>
      'নিচের নেভিগেশনের মেনু ট্যাব থেকে সরাসরি আইটেম যোগ বা এডিট করতে পারবেন।';

  @override
  String get howDoIUpdateMy => 'আমি কীভাবে মেনু আপডেট করব?';

  @override
  String get delivered => 'ডেলিভারি হয়েছে';

  @override
  String get riderPickedUpOrder => 'রাইডার অর্ডার নিয়েছেন';

  @override
  String get preparingYourOrder => 'আপনার অর্ডার তৈরি হচ্ছে';

  @override
  String get orderPlacedTitle => 'অর্ডার করা হয়েছে';

  @override
  String get details => 'বিস্তারিত';

  @override
  String get myOrder => 'আমার অর্ডার';

  @override
  String orderIdLabel(Object id) {
    return 'আইডি $id';
  }

  @override
  String get trackRider => 'রাইডার ট্র্যাক করুন';

  @override
  String get store => 'স্টোর';

  @override
  String get food => 'খাবার';

  @override
  String get noOptionsAvailable => 'কোনো অপশন নেই';

  @override
  String get additionalNotes => 'অতিরিক্ত নোট';

  @override
  String get enterStoreName => 'স্টোরের নাম লিখুন';

  @override
  String get storeName => 'স্টোরের নাম *';

  @override
  String get cropImage => 'ছবি ক্রপ করুন';

  @override
  String errorPickingFile(Object e) {
    return 'ফাইল বাছাই করা যায়নি: $e';
  }

  @override
  String get anyFile => 'যেকোনো ফাইল';

  @override
  String get documents => 'ডকুমেন্টস';

  @override
  String get selectFileType => 'ফাইলের ধরন বেছে নিন';

  @override
  String get gallery => 'গ্যালারি';

  @override
  String get camera => 'ক্যামেরা';

  @override
  String get selectPhoto => 'ছবি বেছে নিন';

  @override
  String get selectRestaurantRating => 'রেস্টুরেন্টের জন্য একটি রেটিং দিন';

  @override
  String get selectRiderRating => 'রাইডারের জন্য একটি রেটিং দিন';

  @override
  String get errorTimeout => 'সংযোগের সময় শেষ। আবার চেষ্টা করুন।';

  @override
  String cartItemCount(int count) {
    return '$countটি আইটেম';
  }

  @override
  String get rider => 'রাইডার';

  @override
  String get restaurant => 'রেস্টুরেন্ট';

  @override
  String get selectDeliveryAddress => 'ডেলিভারি ঠিকানা বেছে নিন';

  @override
  String get applyPromo => 'প্রোমো ব্যবহার করুন';

  @override
  String get loginRequired => 'লগইন প্রয়োজন';

  @override
  String get loginRequiredSubtitle => 'চালিয়ে যেতে লগইন বা সাইন আপ করুন।';

  @override
  String get locationServiceDisabled =>
      'আপনার ডিভাইসে লোকেশন সার্ভিস বন্ধ আছে।';

  @override
  String get locationPermissionDenied => 'লোকেশনের অনুমতি দেওয়া হয়নি।';

  @override
  String get locationPermissionDeniedForever =>
      'লোকেশনের অনুমতি স্থায়ীভাবে বন্ধ। সেটিংস থেকে চালু করুন।';

  @override
  String get locationUnavailable => 'আপনার বর্তমান লোকেশন পাওয়া যায়নি।';

  @override
  String get totalItems => 'মোট আইটেম';

  @override
  String get minOrderAmount => 'সর্বনিম্ন অর্ডার';

  @override
  String get itemTotal => 'আইটেমের মোট';

  @override
  String get subtotal => 'সাবটোটাল';

  @override
  String get deliveryFee => 'ডেলিভারি ফি';

  @override
  String get free => 'ফ্রি';

  @override
  String get deliveryDiscount => 'ডেলিভারি ছাড়';

  @override
  String get priorityFee => 'প্রায়োরিটি ফি';

  @override
  String get tax => 'ট্যাক্স';

  @override
  String get platformFee => 'প্ল্যাটফর্ম ফি';

  @override
  String get riderTip => 'রাইডার টিপ';

  @override
  String get discount => 'ছাড়';

  @override
  String get grandTotal => 'সর্বমোট';

  @override
  String shareRestaurant(String name, String link) {
    return 'Cheering এ $name দেখুন!\n$link';
  }

  @override
  String distanceKm(Object distance) {
    return '$distance কিমি';
  }

  @override
  String get gettingLocation => 'লোকেশন খোঁজা হচ্ছে...';

  @override
  String get packagingFee => 'প্যাকেজিং ফি';

  @override
  String piecesCount(Object count) {
    return '$countটি';
  }

  @override
  String orderNumberLabel(Object id) {
    return 'অর্ডার $id';
  }

  @override
  String todayAt(Object time) {
    return 'আজ, $time';
  }

  @override
  String get sortBy => 'সাজান';

  @override
  String get priceRange => 'দামের সীমা';

  @override
  String get dietary => 'খাদ্যাভ্যাস';

  @override
  String get emailSubtitleSignUp => 'ভেরিফিকেশন কোড পেতে আপনার ইমেইল দিন';

  @override
  String get emailSubtitleSignIn => 'লগইন করতে ইমেইল ও পাসওয়ার্ড দিন';

  @override
  String get sendVerificationCode => 'ভেরিফিকেশন কোড পাঠান';

  @override
  String get continueWithEmail => 'ইমেইল দিয়ে চালিয়ে যান';

  @override
  String get alreadyHaveAccount => 'আগে থেকেই অ্যাকাউন্ট আছে? ';

  @override
  String get dontHaveAccount => 'অ্যাকাউন্ট নেই? ';

  @override
  String resendIn(int seconds) {
    return '$seconds সেকেন্ড পর আবার পাঠান';
  }

  @override
  String get resendCode => 'আবার কোড পাঠান';

  @override
  String get loginNow => 'এখনই লগইন করুন';

  @override
  String get proceedToCheckout => 'চেকআউটে যান';

  @override
  String get delivery => 'ডেলিভারি';

  @override
  String get pickup => 'পিকআপ';

  @override
  String get tip => 'টিপ';

  @override
  String get notNow => 'এখন না';

  @override
  String get deliveryAddress => 'ডেলিভারি ঠিকানা';

  @override
  String get placing => 'অর্ডার হচ্ছে...';

  @override
  String get looksGood => 'ঠিক আছে';

  @override
  String get watch => 'দেখুন';

  @override
  String get open => 'খোলা';

  @override
  String get closed => 'বন্ধ';

  @override
  String get freeDelivery => 'ফ্রি ডেলিভারি';

  @override
  String get currentLocation => 'বর্তমান লোকেশন';

  @override
  String appVersion(String version) {
    return 'ভার্সন $version';
  }

  @override
  String get statusPending => 'অপেক্ষমাণ';

  @override
  String get statusPreparing => 'তৈরি হচ্ছে';

  @override
  String get statusReady => 'প্রস্তুত';

  @override
  String get statusPickedUp => 'রাইডার নিয়েছেন';

  @override
  String get statusCancelled => 'বাতিল';

  @override
  String get tagGreatTaste => 'দারুণ স্বাদ';

  @override
  String get tagFastDelivery => 'দ্রুত ডেলিভারি';

  @override
  String get tagGoodPackaging => 'ভালো প্যাকেজিং';

  @override
  String get tagAccurateOrder => 'সঠিক অর্ডার';

  @override
  String get tagFriendlyRider => 'বন্ধুসুলভ রাইডার';

  @override
  String get tabAll => 'সব';

  @override
  String get tabOngoing => 'চলমান';

  @override
  String get onTheWay => 'পথে আছে';

  @override
  String get arrivingSoon => 'শীঘ্রই পৌঁছাবে, একটু অপেক্ষা করুন';

  @override
  String get yourOrderIsReady => 'আপনার অর্ডার প্রস্তুত';

  @override
  String get orderUpdate => 'অর্ডার আপডেট';

  @override
  String get trackingReadyMessage =>
      'আপনার অর্ডার প্রস্তুত। শীঘ্রই একজন রাইডার নিয়ে যাবেন।';

  @override
  String get trackingOnTheWayMessage =>
      'আপনার অর্ডার পথে আছে। খাবারের জন্য প্রস্তুত হোন!';

  @override
  String get trackingDeliveredMessage =>
      'আপনার অর্ডার পৌঁছে গেছে। খাবার উপভোগ করুন!';

  @override
  String get trackingUpdatingMessage => 'আপনার অর্ডার আপডেট করা হচ্ছে।';

  @override
  String restaurantReceivedOrder(String restaurant) {
    return '$restaurant আপনার অর্ডার পেয়েছে।';
  }

  @override
  String restaurantPreparingOrder(String restaurant) {
    return '$restaurant আপনার অর্ডার তৈরি করছে।';
  }

  @override
  String get sortRelevance => 'প্রাসঙ্গিকতা';

  @override
  String get sortPriceLowToHigh => 'দাম: কম থেকে বেশি';

  @override
  String get sortRating => 'রেটিং';

  @override
  String get sortDeliveryTime => 'ডেলিভারি সময়';

  @override
  String get priceUnder200 => '৳২০০ এর নিচে';

  @override
  String get dietHealthy => 'স্বাস্থ্যকর';

  @override
  String get dietVegetarian => 'নিরামিষ';

  @override
  String get dietSpicy => 'ঝাল';

  @override
  String get showResults => 'ফলাফল দেখুন';

  @override
  String showResultCount(int count) {
    return '$countটি ফলাফল দেখুন';
  }

  @override
  String get seeAll => 'সব দেখুন';

  @override
  String get noDataFound => 'কোনো তথ্য পাওয়া যায়নি';

  @override
  String get browseFood => 'খাবার দেখুন';

  @override
  String get payOnline => 'অনলাইনে পেমেন্ট';

  @override
  String get payOnlineSubtitle => 'বিকাশ, নগদ, রকেট বা কার্ড';

  @override
  String get payWithEps => 'EPS-এর মাধ্যমে নিরাপদ অনলাইন পেমেন্ট';

  @override
  String get payment => 'পেমেন্ট';

  @override
  String get confirmingPayment => 'আপনার পেমেন্ট নিশ্চিত করা হচ্ছে...';

  @override
  String get confirmingPaymentSubtitle =>
      'EPS থেকে আপনার পেমেন্ট নিশ্চিত হওয়া পর্যন্ত অপেক্ষা করুন';

  @override
  String get paymentFailed => 'পেমেন্ট ব্যর্থ হয়েছে';

  @override
  String paymentFailedReason(String reason) {
    return 'পেমেন্ট ব্যর্থ হয়েছে: $reason';
  }

  @override
  String get paymentCancelled => 'পেমেন্ট বাতিল হয়েছে';

  @override
  String get paymentExpired => 'পেমেন্টের সময় শেষ। আবার চেষ্টা করুন';

  @override
  String get paymentPendingUpdateShortly =>
      'শীঘ্রই আপনার অর্ডারের আপডেট জানানো হবে';

  @override
  String get addPhoneToPayOnline =>
      'অনলাইনে পেমেন্ট করতে ঠিকানায় একটি ফোন নম্বর যোগ করুন';

  @override
  String get addPhone => 'ফোন যোগ করুন';

  @override
  String get paymentUnavailable =>
      'এই মুহূর্তে অনলাইন পেমেন্ট চালু নেই। ক্যাশ অন ডেলিভারিতে পেমেন্ট করতে পারেন';

  @override
  String get paymentGatewayError =>
      'পেমেন্ট সার্ভিস সাড়া দেয়নি। আবার চেষ্টা করুন। কোনো টাকা কাটা হয়নি';

  @override
  String paymentResumedOrderPlaced(String orderNumber) {
    return 'আপনার অনলাইন পেমেন্ট সম্পন্ন হয়েছে। অর্ডার $orderNumber দেওয়া হয়েছে';
  }

  @override
  String get paymentPaid => 'পরিশোধিত';

  @override
  String get paymentRefunded => 'ফেরত দেওয়া হয়েছে';

  @override
  String get refundHandledByTeam =>
      'আমাদের টিম আপনার টাকা ফেরতের ব্যবস্থা করছে';
}
