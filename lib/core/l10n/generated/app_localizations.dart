import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_bn.dart';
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
/// import 'generated/app_localizations.dart';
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
    Locale('bn'),
    Locale('en'),
  ];

  /// No description provided for @appName.
  ///
  /// In en, this message translates to:
  /// **'Cheering Partner'**
  String get appName;

  /// No description provided for @loginTitle.
  ///
  /// In en, this message translates to:
  /// **'Welcome back'**
  String get loginTitle;

  /// No description provided for @loginSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Sign in to continue'**
  String get loginSubtitle;

  /// No description provided for @loginButton.
  ///
  /// In en, this message translates to:
  /// **'Sign In'**
  String get loginButton;

  /// No description provided for @registerTitle.
  ///
  /// In en, this message translates to:
  /// **'Create account'**
  String get registerTitle;

  /// No description provided for @registerButton.
  ///
  /// In en, this message translates to:
  /// **'Sign Up'**
  String get registerButton;

  /// No description provided for @logoutButton.
  ///
  /// In en, this message translates to:
  /// **'Log Out'**
  String get logoutButton;

  /// No description provided for @otpTitle.
  ///
  /// In en, this message translates to:
  /// **'Verify your number'**
  String get otpTitle;

  /// No description provided for @otpSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Enter the 6-digit code sent to {phone}'**
  String otpSubtitle(String phone);

  /// No description provided for @emailLabel.
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get emailLabel;

  /// No description provided for @passwordLabel.
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get passwordLabel;

  /// No description provided for @phoneLabel.
  ///
  /// In en, this message translates to:
  /// **'Phone number'**
  String get phoneLabel;

  /// No description provided for @nameLabel.
  ///
  /// In en, this message translates to:
  /// **'Full name'**
  String get nameLabel;

  /// No description provided for @homeTitle.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get homeTitle;

  /// No description provided for @settingsTitle.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settingsTitle;

  /// No description provided for @languageLabel.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get languageLabel;

  /// No description provided for @themeLabel.
  ///
  /// In en, this message translates to:
  /// **'Theme'**
  String get themeLabel;

  /// No description provided for @themeDark.
  ///
  /// In en, this message translates to:
  /// **'Dark'**
  String get themeDark;

  /// No description provided for @themeLight.
  ///
  /// In en, this message translates to:
  /// **'Light'**
  String get themeLight;

  /// No description provided for @themeSystem.
  ///
  /// In en, this message translates to:
  /// **'System'**
  String get themeSystem;

  /// No description provided for @errorGeneric.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong. Please try again.'**
  String get errorGeneric;

  /// No description provided for @errorNetwork.
  ///
  /// In en, this message translates to:
  /// **'No internet connection.'**
  String get errorNetwork;

  /// No description provided for @errorUnauthorized.
  ///
  /// In en, this message translates to:
  /// **'Session expired. Please login again.'**
  String get errorUnauthorized;

  /// No description provided for @retryButton.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get retryButton;

  /// No description provided for @loadingText.
  ///
  /// In en, this message translates to:
  /// **'Loading...'**
  String get loadingText;

  /// No description provided for @getStartedButton.
  ///
  /// In en, this message translates to:
  /// **'Get Started'**
  String get getStartedButton;

  /// No description provided for @splashTitle.
  ///
  /// In en, this message translates to:
  /// **'CHEERING'**
  String get splashTitle;

  /// No description provided for @splashSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Order everything'**
  String get splashSubtitle;

  /// No description provided for @onboardingTitle1.
  ///
  /// In en, this message translates to:
  /// **'Order Food & Book Rides'**
  String get onboardingTitle1;

  /// No description provided for @onboardingSubtitle1.
  ///
  /// In en, this message translates to:
  /// **'Enjoy fast food delivery, instant ride booking, and trusted everyday services with just a few simple taps.'**
  String get onboardingSubtitle1;

  /// No description provided for @onboardingTitle2.
  ///
  /// In en, this message translates to:
  /// **'Pay & Top Up Instantly'**
  String get onboardingTitle2;

  /// No description provided for @onboardingSubtitle2.
  ///
  /// In en, this message translates to:
  /// **'Add money, make secure payments, and manage your wallet anytime with a smooth and simple experience.'**
  String get onboardingSubtitle2;

  /// No description provided for @onboardingTitle3.
  ///
  /// In en, this message translates to:
  /// **'Shop & Save Every Day'**
  String get onboardingTitle3;

  /// No description provided for @onboardingSubtitle3.
  ///
  /// In en, this message translates to:
  /// **'Buy groceries, order medicines, explore great deals, and enjoy everything you need in one convenient app.'**
  String get onboardingSubtitle3;

  /// No description provided for @favoritesTitle.
  ///
  /// In en, this message translates to:
  /// **'My Favorites'**
  String get favoritesTitle;

  /// No description provided for @favoritesEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'Your Favorite is empty'**
  String get favoritesEmptyTitle;

  /// No description provided for @favoritesEmptyMessage.
  ///
  /// In en, this message translates to:
  /// **'You haven\'t added anything to your favorite yet'**
  String get favoritesEmptyMessage;

  /// No description provided for @favoritesExploreButton.
  ///
  /// In en, this message translates to:
  /// **'Start Explore'**
  String get favoritesExploreButton;

  /// No description provided for @favoritesLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed to load favorites'**
  String get favoritesLoadFailed;

  /// No description provided for @aConcernOf.
  ///
  /// In en, this message translates to:
  /// **'A Concern of '**
  String get aConcernOf;

  /// No description provided for @privacyPolicy.
  ///
  /// In en, this message translates to:
  /// **'Privacy Policy'**
  String get privacyPolicy;

  /// No description provided for @termsConditions.
  ///
  /// In en, this message translates to:
  /// **'Terms & Conditions'**
  String get termsConditions;

  /// No description provided for @ourStory.
  ///
  /// In en, this message translates to:
  /// **'Our Story'**
  String get ourStory;

  /// No description provided for @aboutUs.
  ///
  /// In en, this message translates to:
  /// **'About Us'**
  String get aboutUs;

  /// No description provided for @saveAddress.
  ///
  /// In en, this message translates to:
  /// **'Save Address'**
  String get saveAddress;

  /// No description provided for @phoneNumber.
  ///
  /// In en, this message translates to:
  /// **'Phone Number'**
  String get phoneNumber;

  /// No description provided for @landmarkHelpsTheRiderFind.
  ///
  /// In en, this message translates to:
  /// **'Landmark (helps the rider find you)'**
  String get landmarkHelpsTheRiderFind;

  /// No description provided for @typeYouLocation.
  ///
  /// In en, this message translates to:
  /// **'type you location'**
  String get typeYouLocation;

  /// No description provided for @area.
  ///
  /// In en, this message translates to:
  /// **'Area'**
  String get area;

  /// No description provided for @houseRoadBlock.
  ///
  /// In en, this message translates to:
  /// **'House / road / block'**
  String get houseRoadBlock;

  /// No description provided for @addAddress.
  ///
  /// In en, this message translates to:
  /// **'Add Address'**
  String get addAddress;

  /// No description provided for @savedAddress.
  ///
  /// In en, this message translates to:
  /// **'Saved Address'**
  String get savedAddress;

  /// No description provided for @myAddress.
  ///
  /// In en, this message translates to:
  /// **'My Address'**
  String get myAddress;

  /// No description provided for @searchYourArea.
  ///
  /// In en, this message translates to:
  /// **'Search your area ...'**
  String get searchYourArea;

  /// No description provided for @pleaseSelectYourLocationOn.
  ///
  /// In en, this message translates to:
  /// **'Please select your location on the map'**
  String get pleaseSelectYourLocationOn;

  /// No description provided for @change.
  ///
  /// In en, this message translates to:
  /// **'Change'**
  String get change;

  /// No description provided for @tapToAddYourLocation.
  ///
  /// In en, this message translates to:
  /// **'Tap to add your location'**
  String get tapToAddYourLocation;

  /// No description provided for @enterManually.
  ///
  /// In en, this message translates to:
  /// **'Enter Manually'**
  String get enterManually;

  /// No description provided for @useCurrentLocation.
  ///
  /// In en, this message translates to:
  /// **'Use current location'**
  String get useCurrentLocation;

  /// No description provided for @delete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get delete;

  /// No description provided for @setAsDefault.
  ///
  /// In en, this message translates to:
  /// **'Set as Default'**
  String get setAsDefault;

  /// No description provided for @edit.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get edit;

  /// No description provided for @deliveryTo.
  ///
  /// In en, this message translates to:
  /// **'Delivery to'**
  String get deliveryTo;

  /// No description provided for @addYourDeliveryAddressFor.
  ///
  /// In en, this message translates to:
  /// **'Add your delivery address\nfor a faster checkout experience'**
  String get addYourDeliveryAddressFor;

  /// No description provided for @noSavedAddress.
  ///
  /// In en, this message translates to:
  /// **'No saved address'**
  String get noSavedAddress;

  /// No description provided for @confirmLocation.
  ///
  /// In en, this message translates to:
  /// **'Confirm Location'**
  String get confirmLocation;

  /// No description provided for @clear.
  ///
  /// In en, this message translates to:
  /// **'Clear'**
  String get clear;

  /// No description provided for @noPlacesFoundTryAdding.
  ///
  /// In en, this message translates to:
  /// **'No places found. Try adding area and city, e.g. Dhanmondi, Dhaka'**
  String get noPlacesFoundTryAdding;

  /// No description provided for @other.
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get other;

  /// No description provided for @work.
  ///
  /// In en, this message translates to:
  /// **'Work'**
  String get work;

  /// No description provided for @saveAs.
  ///
  /// In en, this message translates to:
  /// **'Save As'**
  String get saveAs;

  /// No description provided for @setAnotherAddressAsDefault.
  ///
  /// In en, this message translates to:
  /// **'Set another address as default before deleting this one'**
  String get setAnotherAddressAsDefault;

  /// No description provided for @tapToSave.
  ///
  /// In en, this message translates to:
  /// **'Tap to Save'**
  String get tapToSave;

  /// No description provided for @defaultLabel.
  ///
  /// In en, this message translates to:
  /// **'Default'**
  String get defaultLabel;

  /// No description provided for @confirm.
  ///
  /// In en, this message translates to:
  /// **'Confirm'**
  String get confirm;

  /// No description provided for @yourName.
  ///
  /// In en, this message translates to:
  /// **'Your Name'**
  String get yourName;

  /// No description provided for @enterYourNameToFinish.
  ///
  /// In en, this message translates to:
  /// **'Enter your name to finish creating your account.'**
  String get enterYourNameToFinish;

  /// No description provided for @tellUsAboutYou.
  ///
  /// In en, this message translates to:
  /// **'Tell us about you'**
  String get tellUsAboutYou;

  /// No description provided for @continueWithGoogle.
  ///
  /// In en, this message translates to:
  /// **'Continue with Google'**
  String get continueWithGoogle;

  /// No description provided for @or.
  ///
  /// In en, this message translates to:
  /// **'   Or   '**
  String get or;

  /// No description provided for @enterYourEmail.
  ///
  /// In en, this message translates to:
  /// **'Enter your email'**
  String get enterYourEmail;

  /// No description provided for @hiWelcomeBack.
  ///
  /// In en, this message translates to:
  /// **'Hi, Welcome Back! 👋'**
  String get hiWelcomeBack;

  /// No description provided for @maybeLater.
  ///
  /// In en, this message translates to:
  /// **'Maybe Later'**
  String get maybeLater;

  /// No description provided for @optionalEnableForFasterSign.
  ///
  /// In en, this message translates to:
  /// **'Optional — enable for faster sign-in, or continue to the app.'**
  String get optionalEnableForFasterSign;

  /// No description provided for @sendResetCode.
  ///
  /// In en, this message translates to:
  /// **'Send Reset Code'**
  String get sendResetCode;

  /// No description provided for @enterTheEmailAssociatedWith.
  ///
  /// In en, this message translates to:
  /// **'Enter the email associated with your account and we\'ll send you a verification code.'**
  String get enterTheEmailAssociatedWith;

  /// No description provided for @forgotPassword.
  ///
  /// In en, this message translates to:
  /// **'Forgot Password? 🔐'**
  String get forgotPassword;

  /// No description provided for @didnTReceiveCode.
  ///
  /// In en, this message translates to:
  /// **'Didn\'t receive code?'**
  String get didnTReceiveCode;

  /// No description provided for @confirmSubmit.
  ///
  /// In en, this message translates to:
  /// **'Confirm & Submit'**
  String get confirmSubmit;

  /// No description provided for @verificationCodeSent.
  ///
  /// In en, this message translates to:
  /// **'We have sent a verification code to {email}'**
  String verificationCodeSent(Object email);

  /// No description provided for @enterOtp.
  ///
  /// In en, this message translates to:
  /// **'Enter OTP'**
  String get enterOtp;

  /// No description provided for @loginWithPassword.
  ///
  /// In en, this message translates to:
  /// **'Login with Password'**
  String get loginWithPassword;

  /// No description provided for @forgotPassword2.
  ///
  /// In en, this message translates to:
  /// **'Forgot Password?'**
  String get forgotPassword2;

  /// No description provided for @enterYourPassword.
  ///
  /// In en, this message translates to:
  /// **'Enter your password'**
  String get enterYourPassword;

  /// No description provided for @enterYourPasswordFor.
  ///
  /// In en, this message translates to:
  /// **'Enter your password for {email}'**
  String enterYourPasswordFor(Object email);

  /// No description provided for @resetPassword.
  ///
  /// In en, this message translates to:
  /// **'Reset Password'**
  String get resetPassword;

  /// No description provided for @reEnterPassword.
  ///
  /// In en, this message translates to:
  /// **'Re-enter Password'**
  String get reEnterPassword;

  /// No description provided for @newPassword.
  ///
  /// In en, this message translates to:
  /// **'New Password'**
  String get newPassword;

  /// No description provided for @enterYourDesiredPasswordIn.
  ///
  /// In en, this message translates to:
  /// **'Enter your desired password in both fields.'**
  String get enterYourDesiredPasswordIn;

  /// No description provided for @setPassword.
  ///
  /// In en, this message translates to:
  /// **'Set Password'**
  String get setPassword;

  /// No description provided for @yourPasswordHasBeenUpdated.
  ///
  /// In en, this message translates to:
  /// **'Your password has been updated successfully. Please log in with your new password to continue.'**
  String get yourPasswordHasBeenUpdated;

  /// No description provided for @passwordChanged.
  ///
  /// In en, this message translates to:
  /// **'Password Changed!'**
  String get passwordChanged;

  /// No description provided for @loginSignUp.
  ///
  /// In en, this message translates to:
  /// **'Login / Sign up'**
  String get loginSignUp;

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @logInToYourCheering.
  ///
  /// In en, this message translates to:
  /// **'Log in to your Cheering account'**
  String get logInToYourCheering;

  /// No description provided for @looksLikeYouHavenT.
  ///
  /// In en, this message translates to:
  /// **'Looks like you haven\'t added anything yet.\nExplore restaurants to get started.'**
  String get looksLikeYouHavenT;

  /// No description provided for @yourCartIsEmpty.
  ///
  /// In en, this message translates to:
  /// **'Your cart is empty'**
  String get yourCartIsEmpty;

  /// No description provided for @pickupModeIsNotAvailable.
  ///
  /// In en, this message translates to:
  /// **'Pickup mode is not available yet'**
  String get pickupModeIsNotAvailable;

  /// No description provided for @yourCart.
  ///
  /// In en, this message translates to:
  /// **'Your cart'**
  String get yourCart;

  /// No description provided for @paymentMethod.
  ///
  /// In en, this message translates to:
  /// **'Payment method'**
  String get paymentMethod;

  /// No description provided for @placeOrder.
  ///
  /// In en, this message translates to:
  /// **'Place order'**
  String get placeOrder;

  /// No description provided for @checkout.
  ///
  /// In en, this message translates to:
  /// **'Checkout'**
  String get checkout;

  /// No description provided for @backToHome.
  ///
  /// In en, this message translates to:
  /// **'Back to home'**
  String get backToHome;

  /// No description provided for @trackOrder.
  ///
  /// In en, this message translates to:
  /// **'Track order'**
  String get trackOrder;

  /// No description provided for @orderId.
  ///
  /// In en, this message translates to:
  /// **'Order ID'**
  String get orderId;

  /// No description provided for @preparingOrderEta.
  ///
  /// In en, this message translates to:
  /// **'{restaurantName} is preparing your order.\nEstimated delivery in ~ {eta} mins.'**
  String preparingOrderEta(Object restaurantName, Object eta);

  /// No description provided for @orderPlaced.
  ///
  /// In en, this message translates to:
  /// **'Order placed!'**
  String get orderPlaced;

  /// No description provided for @modifyCountdown.
  ///
  /// In en, this message translates to:
  /// **'Modify(00:0{seconds})'**
  String modifyCountdown(Object seconds);

  /// No description provided for @pleaseWaitAMomentWhile.
  ///
  /// In en, this message translates to:
  /// **'Please wait a moment while we confirm your order This won\'t take long'**
  String get pleaseWaitAMomentWhile;

  /// No description provided for @placingYourOrder.
  ///
  /// In en, this message translates to:
  /// **'Placing your Order...'**
  String get placingYourOrder;

  /// No description provided for @billDetails.
  ///
  /// In en, this message translates to:
  /// **'Bill details'**
  String get billDetails;

  /// No description provided for @viewDetailsBillings.
  ///
  /// In en, this message translates to:
  /// **'View details billings'**
  String get viewDetailsBillings;

  /// No description provided for @includingFeeTaxes.
  ///
  /// In en, this message translates to:
  /// **'(Including fee, taxes)\n'**
  String get includingFeeTaxes;

  /// No description provided for @total.
  ///
  /// In en, this message translates to:
  /// **'Total '**
  String get total;

  /// No description provided for @addOns.
  ///
  /// In en, this message translates to:
  /// **'Add-ons'**
  String get addOns;

  /// No description provided for @addMoreItems.
  ///
  /// In en, this message translates to:
  /// **'Add more items'**
  String get addMoreItems;

  /// No description provided for @itemsCount.
  ///
  /// In en, this message translates to:
  /// **'{itemCount} Items'**
  String itemsCount(Object itemCount);

  /// No description provided for @etaRange.
  ///
  /// In en, this message translates to:
  /// **'{etaMinMinutes}-{etaMaxMinutes} min'**
  String etaRange(Object etaMinMinutes, Object etaMaxMinutes);

  /// No description provided for @payWhenYourOrderArrives.
  ///
  /// In en, this message translates to:
  /// **'Pay when your order arrives'**
  String get payWhenYourOrderArrives;

  /// No description provided for @cashOnDelivery.
  ///
  /// In en, this message translates to:
  /// **'Cash on delivery'**
  String get cashOnDelivery;

  /// No description provided for @tipGoesRightToThe.
  ///
  /// In en, this message translates to:
  /// **'100% tip goes right to the rider.'**
  String get tipGoesRightToThe;

  /// No description provided for @tipToYourRider.
  ///
  /// In en, this message translates to:
  /// **'Tip to your rider'**
  String get tipToYourRider;

  /// No description provided for @noMessagesYet.
  ///
  /// In en, this message translates to:
  /// **'No messages yet'**
  String get noMessagesYet;

  /// No description provided for @cellularCallIsNotAvailable.
  ///
  /// In en, this message translates to:
  /// **'Cellular call is not available'**
  String get cellularCallIsNotAvailable;

  /// No description provided for @typeAMessage.
  ///
  /// In en, this message translates to:
  /// **'Type a message ...'**
  String get typeAMessage;

  /// No description provided for @weAreWorkingHardTo.
  ///
  /// In en, this message translates to:
  /// **'We are working hard to bring you a vibrant community experience. Stay tuned for exciting updates!'**
  String get weAreWorkingHardTo;

  /// No description provided for @comingSoon.
  ///
  /// In en, this message translates to:
  /// **'Coming Soon!'**
  String get comingSoon;

  /// No description provided for @community.
  ///
  /// In en, this message translates to:
  /// **'Community'**
  String get community;

  /// No description provided for @noRestaurantsFound.
  ///
  /// In en, this message translates to:
  /// **'No restaurants found'**
  String get noRestaurantsFound;

  /// No description provided for @searchForRestaurant.
  ///
  /// In en, this message translates to:
  /// **'Search for restaurant...'**
  String get searchForRestaurant;

  /// No description provided for @noMenuAvailable.
  ///
  /// In en, this message translates to:
  /// **'No menu available'**
  String get noMenuAvailable;

  /// No description provided for @restaurantIsCurrentlyClosed.
  ///
  /// In en, this message translates to:
  /// **'Restaurant is currently closed'**
  String get restaurantIsCurrentlyClosed;

  /// No description provided for @close.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get close;

  /// No description provided for @category.
  ///
  /// In en, this message translates to:
  /// **'Category'**
  String get category;

  /// No description provided for @allRestaurants.
  ///
  /// In en, this message translates to:
  /// **'All Restaurants'**
  String get allRestaurants;

  /// No description provided for @discoverWhatEveryoneSEating.
  ///
  /// In en, this message translates to:
  /// **'Discover what everyone\'s eating'**
  String get discoverWhatEveryoneSEating;

  /// No description provided for @bites.
  ///
  /// In en, this message translates to:
  /// **'Bites 🔥'**
  String get bites;

  /// No description provided for @prepTime.
  ///
  /// In en, this message translates to:
  /// **' {avgPrepTimeMins} mins'**
  String prepTime(Object avgPrepTimeMins);

  /// No description provided for @closedForNow.
  ///
  /// In en, this message translates to:
  /// **'Closed for\nnow'**
  String get closedForNow;

  /// No description provided for @thisRestaurantIsCurrentlyClosed.
  ///
  /// In en, this message translates to:
  /// **'This restaurant is currently closed.'**
  String get thisRestaurantIsCurrentlyClosed;

  /// No description provided for @topRestaurants.
  ///
  /// In en, this message translates to:
  /// **'Top Restaurants'**
  String get topRestaurants;

  /// No description provided for @foodNear.
  ///
  /// In en, this message translates to:
  /// **'Food Near 🔥'**
  String get foodNear;

  /// No description provided for @todaySDeals.
  ///
  /// In en, this message translates to:
  /// **'Today’s Deals'**
  String get todaySDeals;

  /// No description provided for @topSellers.
  ///
  /// In en, this message translates to:
  /// **'Top Sellers'**
  String get topSellers;

  /// No description provided for @viewCart.
  ///
  /// In en, this message translates to:
  /// **'View cart'**
  String get viewCart;

  /// No description provided for @chooseVariant.
  ///
  /// In en, this message translates to:
  /// **'Choose Variant'**
  String get chooseVariant;

  /// No description provided for @added.
  ///
  /// In en, this message translates to:
  /// **'{count} added'**
  String added(Object count);

  /// No description provided for @distanceDot.
  ///
  /// In en, this message translates to:
  /// **'  •  {distance}Km'**
  String distanceDot(Object distance);

  /// No description provided for @view.
  ///
  /// In en, this message translates to:
  /// **'View'**
  String get view;

  /// No description provided for @searchMenu.
  ///
  /// In en, this message translates to:
  /// **'Search Menu'**
  String get searchMenu;

  /// No description provided for @distanceLine.
  ///
  /// In en, this message translates to:
  /// **' {distanceKm}Km\n'**
  String distanceLine(Object distanceKm);

  /// No description provided for @fastest.
  ///
  /// In en, this message translates to:
  /// **'Fastest'**
  String get fastest;

  /// No description provided for @rating.
  ///
  /// In en, this message translates to:
  /// **'Rating 4+'**
  String get rating;

  /// No description provided for @under.
  ///
  /// In en, this message translates to:
  /// **'Under ৳300'**
  String get under;

  /// No description provided for @prepTimePadded.
  ///
  /// In en, this message translates to:
  /// **' {avgPrepTimeMins} mins  '**
  String prepTimePadded(Object avgPrepTimeMins);

  /// No description provided for @ratingCountLabel.
  ///
  /// In en, this message translates to:
  /// **'({ratingCount} review) · '**
  String ratingCountLabel(Object ratingCount);

  /// No description provided for @closedForNow2.
  ///
  /// In en, this message translates to:
  /// **'Closed for now'**
  String get closedForNow2;

  /// No description provided for @viewCartTotal.
  ///
  /// In en, this message translates to:
  /// **'View cart · ৳{total}'**
  String viewCartTotal(Object total);

  /// No description provided for @trackOrder2.
  ///
  /// In en, this message translates to:
  /// **'Track Order'**
  String get trackOrder2;

  /// No description provided for @orderAgain.
  ///
  /// In en, this message translates to:
  /// **'Order Again'**
  String get orderAgain;

  /// No description provided for @rateOrder.
  ///
  /// In en, this message translates to:
  /// **'Rate Order'**
  String get rateOrder;

  /// No description provided for @orderIn.
  ///
  /// In en, this message translates to:
  /// **'Order In {scheduledFor}'**
  String orderIn(Object scheduledFor);

  /// No description provided for @unableToLoadOrder.
  ///
  /// In en, this message translates to:
  /// **'Unable to load order'**
  String get unableToLoadOrder;

  /// No description provided for @orderDetails.
  ///
  /// In en, this message translates to:
  /// **'Order Details'**
  String get orderDetails;

  /// No description provided for @looksLikeYouHavenT2.
  ///
  /// In en, this message translates to:
  /// **'Looks like you haven\'t any order yet.\nExplore our categories and order now.'**
  String get looksLikeYouHavenT2;

  /// No description provided for @noOrderYet.
  ///
  /// In en, this message translates to:
  /// **'No Order Yet'**
  String get noOrderYet;

  /// No description provided for @order.
  ///
  /// In en, this message translates to:
  /// **'Order'**
  String get order;

  /// No description provided for @submitReview.
  ///
  /// In en, this message translates to:
  /// **'Submit Review'**
  String get submitReview;

  /// No description provided for @rateYourOrder.
  ///
  /// In en, this message translates to:
  /// **'Rate Your Order'**
  String get rateYourOrder;

  /// No description provided for @thankYouYourReviewHas.
  ///
  /// In en, this message translates to:
  /// **'Thank you! Your review has been submitted.'**
  String get thankYouYourReviewHas;

  /// No description provided for @deliveredTo.
  ///
  /// In en, this message translates to:
  /// **'Delivered to'**
  String get deliveredTo;

  /// No description provided for @scheduledAt.
  ///
  /// In en, this message translates to:
  /// **'Scheduled at {scheduledFor}'**
  String scheduledAt(Object scheduledFor);

  /// No description provided for @yourOrdersWillAppearHere.
  ///
  /// In en, this message translates to:
  /// **'Your orders will appear here once you place one.'**
  String get yourOrdersWillAppearHere;

  /// No description provided for @tellUsWhatYouLiked.
  ///
  /// In en, this message translates to:
  /// **'Tell us what you liked or what could be better...'**
  String get tellUsWhatYouLiked;

  /// No description provided for @leaveACommentOptional.
  ///
  /// In en, this message translates to:
  /// **'Leave a comment (optional)'**
  String get leaveACommentOptional;

  /// No description provided for @rateRestaurant.
  ///
  /// In en, this message translates to:
  /// **'Rate restaurant'**
  String get rateRestaurant;

  /// No description provided for @whatWentWell.
  ///
  /// In en, this message translates to:
  /// **'What went well?'**
  String get whatWentWell;

  /// No description provided for @yourFeedbackHelpsOtherCustomers.
  ///
  /// In en, this message translates to:
  /// **'Your feedback helps other customers and the restaurant'**
  String get yourFeedbackHelpsOtherCustomers;

  /// No description provided for @howWas.
  ///
  /// In en, this message translates to:
  /// **'How was {restaurantName}?'**
  String howWas(Object restaurantName);

  /// No description provided for @deliveredInMins.
  ///
  /// In en, this message translates to:
  /// **'Delivered in {deliveryMinutes} mins'**
  String deliveredInMins(Object deliveryMinutes);

  /// No description provided for @rateYourRider.
  ///
  /// In en, this message translates to:
  /// **'Rate your rider'**
  String get rateYourRider;

  /// No description provided for @saveChanges.
  ///
  /// In en, this message translates to:
  /// **'Save Changes'**
  String get saveChanges;

  /// No description provided for @fullName.
  ///
  /// In en, this message translates to:
  /// **'Full Name'**
  String get fullName;

  /// No description provided for @accountSettings.
  ///
  /// In en, this message translates to:
  /// **'Account Settings'**
  String get accountSettings;

  /// No description provided for @youWillNeedToLogin.
  ///
  /// In en, this message translates to:
  /// **'You will need to login again to access your account'**
  String get youWillNeedToLogin;

  /// No description provided for @areYouSureWantTo.
  ///
  /// In en, this message translates to:
  /// **'Are you sure want\nto logout?'**
  String get areYouSureWantTo;

  /// No description provided for @logout.
  ///
  /// In en, this message translates to:
  /// **'Logout'**
  String get logout;

  /// No description provided for @aboutUs2.
  ///
  /// In en, this message translates to:
  /// **'About us'**
  String get aboutUs2;

  /// No description provided for @helpCenter.
  ///
  /// In en, this message translates to:
  /// **'Help Center'**
  String get helpCenter;

  /// No description provided for @support.
  ///
  /// In en, this message translates to:
  /// **'Support'**
  String get support;

  /// No description provided for @address.
  ///
  /// In en, this message translates to:
  /// **'Address'**
  String get address;

  /// No description provided for @editProfile.
  ///
  /// In en, this message translates to:
  /// **'Edit Profile'**
  String get editProfile;

  /// No description provided for @myAccount.
  ///
  /// In en, this message translates to:
  /// **'My Account'**
  String get myAccount;

  /// No description provided for @profile.
  ///
  /// In en, this message translates to:
  /// **'Profile'**
  String get profile;

  /// No description provided for @loginSignUp2.
  ///
  /// In en, this message translates to:
  /// **'Login/ Sign up'**
  String get loginSignUp2;

  /// No description provided for @signInToAccessYour.
  ///
  /// In en, this message translates to:
  /// **'Sign in to access your order, settings, reward, and exclusive benefits'**
  String get signInToAccessYour;

  /// No description provided for @welcomeToCheering.
  ///
  /// In en, this message translates to:
  /// **'Welcome to Cheering'**
  String get welcomeToCheering;

  /// No description provided for @noResultsFound.
  ///
  /// In en, this message translates to:
  /// **'No results found'**
  String get noResultsFound;

  /// No description provided for @searchFood.
  ///
  /// In en, this message translates to:
  /// **'Search Food'**
  String get searchFood;

  /// No description provided for @sort.
  ///
  /// In en, this message translates to:
  /// **'Sort'**
  String get sort;

  /// No description provided for @reset.
  ///
  /// In en, this message translates to:
  /// **'Reset'**
  String get reset;

  /// No description provided for @filterSort.
  ///
  /// In en, this message translates to:
  /// **'Filter & Sort'**
  String get filterSort;

  /// No description provided for @recentSearches.
  ///
  /// In en, this message translates to:
  /// **'Recent searches'**
  String get recentSearches;

  /// No description provided for @dishes.
  ///
  /// In en, this message translates to:
  /// **'Dishes'**
  String get dishes;

  /// No description provided for @restaurants.
  ///
  /// In en, this message translates to:
  /// **'Restaurants'**
  String get restaurants;

  /// No description provided for @topPicsForYou.
  ///
  /// In en, this message translates to:
  /// **'Top Pics for you'**
  String get topPicsForYou;

  /// No description provided for @allStores.
  ///
  /// In en, this message translates to:
  /// **'All Stores'**
  String get allStores;

  /// No description provided for @searchForProductOrBrands.
  ///
  /// In en, this message translates to:
  /// **'Search for product or brands...'**
  String get searchForProductOrBrands;

  /// No description provided for @grocery.
  ///
  /// In en, this message translates to:
  /// **'Grocery'**
  String get grocery;

  /// No description provided for @searchForHelp.
  ///
  /// In en, this message translates to:
  /// **'Search for help'**
  String get searchForHelp;

  /// No description provided for @youCanToggleStoreStatus.
  ///
  /// In en, this message translates to:
  /// **'You can toggle store status from your store settings or dashboard.'**
  String get youCanToggleStoreStatus;

  /// No description provided for @howDoIPauseMy.
  ///
  /// In en, this message translates to:
  /// **'How do I pause my store?'**
  String get howDoIPauseMy;

  /// No description provided for @yourRatingIsAnAverage.
  ///
  /// In en, this message translates to:
  /// **'Your rating is an average of customer reviews submitted over the last 90 days.'**
  String get yourRatingIsAnAverage;

  /// No description provided for @howIsMyRatingCalculated.
  ///
  /// In en, this message translates to:
  /// **'How is my rating calculated?'**
  String get howIsMyRatingCalculated;

  /// No description provided for @payoutsAreProcessedInstantlyTo.
  ///
  /// In en, this message translates to:
  /// **'Payouts are processed instantly to your mobile wallet or within 1–2 business days to your bank.'**
  String get payoutsAreProcessedInstantlyTo;

  /// No description provided for @whenDoPayoutsArrive.
  ///
  /// In en, this message translates to:
  /// **'When do payouts arrive?'**
  String get whenDoPayoutsArrive;

  /// No description provided for @youCanReachOurSupport.
  ///
  /// In en, this message translates to:
  /// **'You can reach our support team via the “Contact Us” option available in the app.'**
  String get youCanReachOurSupport;

  /// No description provided for @howDoRefundsWork.
  ///
  /// In en, this message translates to:
  /// **'How do refunds work?'**
  String get howDoRefundsWork;

  /// No description provided for @youCanAddOrEdit.
  ///
  /// In en, this message translates to:
  /// **'You can add or edit items directly in the Menu tab from the bottom navigation.'**
  String get youCanAddOrEdit;

  /// No description provided for @howDoIUpdateMy.
  ///
  /// In en, this message translates to:
  /// **'How do I update my menu?'**
  String get howDoIUpdateMy;

  /// No description provided for @delivered.
  ///
  /// In en, this message translates to:
  /// **'Delivered'**
  String get delivered;

  /// No description provided for @riderPickedUpOrder.
  ///
  /// In en, this message translates to:
  /// **'Rider picked up order'**
  String get riderPickedUpOrder;

  /// No description provided for @preparingYourOrder.
  ///
  /// In en, this message translates to:
  /// **'Preparing your order'**
  String get preparingYourOrder;

  /// No description provided for @orderPlacedTitle.
  ///
  /// In en, this message translates to:
  /// **'Order placed'**
  String get orderPlacedTitle;

  /// No description provided for @details.
  ///
  /// In en, this message translates to:
  /// **'Details'**
  String get details;

  /// No description provided for @myOrder.
  ///
  /// In en, this message translates to:
  /// **'My Order'**
  String get myOrder;

  /// No description provided for @orderIdLabel.
  ///
  /// In en, this message translates to:
  /// **'ID {id}'**
  String orderIdLabel(Object id);

  /// No description provided for @trackRider.
  ///
  /// In en, this message translates to:
  /// **'Track Rider'**
  String get trackRider;

  /// No description provided for @store.
  ///
  /// In en, this message translates to:
  /// **'Store'**
  String get store;

  /// No description provided for @food.
  ///
  /// In en, this message translates to:
  /// **'Food'**
  String get food;

  /// No description provided for @noOptionsAvailable.
  ///
  /// In en, this message translates to:
  /// **'No options available'**
  String get noOptionsAvailable;

  /// No description provided for @additionalNotes.
  ///
  /// In en, this message translates to:
  /// **'Additional Notes'**
  String get additionalNotes;

  /// No description provided for @enterStoreName.
  ///
  /// In en, this message translates to:
  /// **'Enter store name'**
  String get enterStoreName;

  /// No description provided for @storeName.
  ///
  /// In en, this message translates to:
  /// **'Store Name *'**
  String get storeName;

  /// No description provided for @cropImage.
  ///
  /// In en, this message translates to:
  /// **'Crop Image'**
  String get cropImage;

  /// No description provided for @errorPickingFile.
  ///
  /// In en, this message translates to:
  /// **'Error picking file: {e}'**
  String errorPickingFile(Object e);

  /// No description provided for @anyFile.
  ///
  /// In en, this message translates to:
  /// **'Any File'**
  String get anyFile;

  /// No description provided for @documents.
  ///
  /// In en, this message translates to:
  /// **'Documents'**
  String get documents;

  /// No description provided for @selectFileType.
  ///
  /// In en, this message translates to:
  /// **'Select File Type'**
  String get selectFileType;

  /// No description provided for @gallery.
  ///
  /// In en, this message translates to:
  /// **'Gallery'**
  String get gallery;

  /// No description provided for @camera.
  ///
  /// In en, this message translates to:
  /// **'Camera'**
  String get camera;

  /// No description provided for @selectPhoto.
  ///
  /// In en, this message translates to:
  /// **'Select Photo'**
  String get selectPhoto;

  /// No description provided for @selectRestaurantRating.
  ///
  /// In en, this message translates to:
  /// **'Please select a rating for the restaurant'**
  String get selectRestaurantRating;

  /// No description provided for @selectRiderRating.
  ///
  /// In en, this message translates to:
  /// **'Please select a rating for the rider'**
  String get selectRiderRating;

  /// No description provided for @errorTimeout.
  ///
  /// In en, this message translates to:
  /// **'Connection timed out. Please try again.'**
  String get errorTimeout;

  /// No description provided for @cartItemCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 item} other{{count} items}}'**
  String cartItemCount(int count);

  /// No description provided for @rider.
  ///
  /// In en, this message translates to:
  /// **'Rider'**
  String get rider;

  /// No description provided for @restaurant.
  ///
  /// In en, this message translates to:
  /// **'Restaurant'**
  String get restaurant;

  /// No description provided for @selectDeliveryAddress.
  ///
  /// In en, this message translates to:
  /// **'Select Delivery Address'**
  String get selectDeliveryAddress;

  /// No description provided for @applyPromo.
  ///
  /// In en, this message translates to:
  /// **'Apply Promo'**
  String get applyPromo;

  /// No description provided for @loginRequired.
  ///
  /// In en, this message translates to:
  /// **'Login Required'**
  String get loginRequired;

  /// No description provided for @loginRequiredSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Please log in or sign up to continue.'**
  String get loginRequiredSubtitle;

  /// No description provided for @locationServiceDisabled.
  ///
  /// In en, this message translates to:
  /// **'Location services are disabled on your device.'**
  String get locationServiceDisabled;

  /// No description provided for @locationPermissionDenied.
  ///
  /// In en, this message translates to:
  /// **'Location permissions are denied.'**
  String get locationPermissionDenied;

  /// No description provided for @locationPermissionDeniedForever.
  ///
  /// In en, this message translates to:
  /// **'Location permissions are permanently denied.'**
  String get locationPermissionDeniedForever;

  /// No description provided for @locationUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Unable to get your current location.'**
  String get locationUnavailable;

  /// No description provided for @totalItems.
  ///
  /// In en, this message translates to:
  /// **'Total Items'**
  String get totalItems;

  /// No description provided for @minOrderAmount.
  ///
  /// In en, this message translates to:
  /// **'Min Order Amount'**
  String get minOrderAmount;

  /// No description provided for @itemTotal.
  ///
  /// In en, this message translates to:
  /// **'Item total'**
  String get itemTotal;

  /// No description provided for @subtotal.
  ///
  /// In en, this message translates to:
  /// **'Subtotal'**
  String get subtotal;

  /// No description provided for @deliveryFee.
  ///
  /// In en, this message translates to:
  /// **'Delivery fee'**
  String get deliveryFee;

  /// No description provided for @free.
  ///
  /// In en, this message translates to:
  /// **'Free'**
  String get free;

  /// No description provided for @deliveryDiscount.
  ///
  /// In en, this message translates to:
  /// **'Delivery discount'**
  String get deliveryDiscount;

  /// No description provided for @priorityFee.
  ///
  /// In en, this message translates to:
  /// **'Priority fee'**
  String get priorityFee;

  /// No description provided for @tax.
  ///
  /// In en, this message translates to:
  /// **'Tax'**
  String get tax;

  /// No description provided for @platformFee.
  ///
  /// In en, this message translates to:
  /// **'Platform fee'**
  String get platformFee;

  /// No description provided for @riderTip.
  ///
  /// In en, this message translates to:
  /// **'Rider tip'**
  String get riderTip;

  /// No description provided for @discount.
  ///
  /// In en, this message translates to:
  /// **'Discount'**
  String get discount;

  /// No description provided for @grandTotal.
  ///
  /// In en, this message translates to:
  /// **'Grand Total'**
  String get grandTotal;

  /// No description provided for @shareRestaurant.
  ///
  /// In en, this message translates to:
  /// **'Check out {name} on Cheering!\n{link}'**
  String shareRestaurant(String name, String link);

  /// No description provided for @distanceKm.
  ///
  /// In en, this message translates to:
  /// **'{distance}Km'**
  String distanceKm(Object distance);

  /// No description provided for @gettingLocation.
  ///
  /// In en, this message translates to:
  /// **'Getting location...'**
  String get gettingLocation;

  /// No description provided for @packagingFee.
  ///
  /// In en, this message translates to:
  /// **'Packaging fee'**
  String get packagingFee;

  /// No description provided for @piecesCount.
  ///
  /// In en, this message translates to:
  /// **'{count} pcs'**
  String piecesCount(Object count);

  /// No description provided for @orderNumberLabel.
  ///
  /// In en, this message translates to:
  /// **'Order {id}'**
  String orderNumberLabel(Object id);

  /// No description provided for @todayAt.
  ///
  /// In en, this message translates to:
  /// **'Today, {time}'**
  String todayAt(Object time);

  /// No description provided for @sortBy.
  ///
  /// In en, this message translates to:
  /// **'Sort by'**
  String get sortBy;

  /// No description provided for @priceRange.
  ///
  /// In en, this message translates to:
  /// **'Price range'**
  String get priceRange;

  /// No description provided for @dietary.
  ///
  /// In en, this message translates to:
  /// **'Dietary'**
  String get dietary;

  /// No description provided for @emailSubtitleSignUp.
  ///
  /// In en, this message translates to:
  /// **'Enter your email to receive a verification code'**
  String get emailSubtitleSignUp;

  /// No description provided for @emailSubtitleSignIn.
  ///
  /// In en, this message translates to:
  /// **'Enter your email and password to sign in'**
  String get emailSubtitleSignIn;

  /// No description provided for @sendVerificationCode.
  ///
  /// In en, this message translates to:
  /// **'Send Verification Code'**
  String get sendVerificationCode;

  /// No description provided for @continueWithEmail.
  ///
  /// In en, this message translates to:
  /// **'Continue with Email'**
  String get continueWithEmail;

  /// No description provided for @alreadyHaveAccount.
  ///
  /// In en, this message translates to:
  /// **'Already have an account? '**
  String get alreadyHaveAccount;

  /// No description provided for @dontHaveAccount.
  ///
  /// In en, this message translates to:
  /// **'Don\'t have an account? '**
  String get dontHaveAccount;

  /// No description provided for @resendIn.
  ///
  /// In en, this message translates to:
  /// **'Resend in ({seconds}s)'**
  String resendIn(int seconds);

  /// No description provided for @resendCode.
  ///
  /// In en, this message translates to:
  /// **'Resend Code'**
  String get resendCode;

  /// No description provided for @loginNow.
  ///
  /// In en, this message translates to:
  /// **'Login Now'**
  String get loginNow;

  /// No description provided for @proceedToCheckout.
  ///
  /// In en, this message translates to:
  /// **'Proceed to checkout'**
  String get proceedToCheckout;

  /// No description provided for @delivery.
  ///
  /// In en, this message translates to:
  /// **'Delivery'**
  String get delivery;

  /// No description provided for @pickup.
  ///
  /// In en, this message translates to:
  /// **'Pickup'**
  String get pickup;

  /// No description provided for @tip.
  ///
  /// In en, this message translates to:
  /// **'Tip'**
  String get tip;

  /// No description provided for @notNow.
  ///
  /// In en, this message translates to:
  /// **'Not now'**
  String get notNow;

  /// No description provided for @deliveryAddress.
  ///
  /// In en, this message translates to:
  /// **'Delivery Address'**
  String get deliveryAddress;

  /// No description provided for @placing.
  ///
  /// In en, this message translates to:
  /// **'Placing...'**
  String get placing;

  /// No description provided for @looksGood.
  ///
  /// In en, this message translates to:
  /// **'Looks Good'**
  String get looksGood;

  /// No description provided for @watch.
  ///
  /// In en, this message translates to:
  /// **'Watch'**
  String get watch;

  /// No description provided for @open.
  ///
  /// In en, this message translates to:
  /// **'Open'**
  String get open;

  /// No description provided for @closed.
  ///
  /// In en, this message translates to:
  /// **'Closed'**
  String get closed;

  /// No description provided for @freeDelivery.
  ///
  /// In en, this message translates to:
  /// **'Free Delivery'**
  String get freeDelivery;

  /// No description provided for @currentLocation.
  ///
  /// In en, this message translates to:
  /// **'Current Location'**
  String get currentLocation;

  /// No description provided for @appVersion.
  ///
  /// In en, this message translates to:
  /// **'Version {version}'**
  String appVersion(String version);

  /// No description provided for @statusPending.
  ///
  /// In en, this message translates to:
  /// **'Pending'**
  String get statusPending;

  /// No description provided for @statusPreparing.
  ///
  /// In en, this message translates to:
  /// **'Preparing'**
  String get statusPreparing;

  /// No description provided for @statusReady.
  ///
  /// In en, this message translates to:
  /// **'Ready'**
  String get statusReady;

  /// No description provided for @statusPickedUp.
  ///
  /// In en, this message translates to:
  /// **'Picked up'**
  String get statusPickedUp;

  /// No description provided for @statusCancelled.
  ///
  /// In en, this message translates to:
  /// **'Cancelled'**
  String get statusCancelled;

  /// No description provided for @tagGreatTaste.
  ///
  /// In en, this message translates to:
  /// **'Great taste'**
  String get tagGreatTaste;

  /// No description provided for @tagFastDelivery.
  ///
  /// In en, this message translates to:
  /// **'Fast delivery'**
  String get tagFastDelivery;

  /// No description provided for @tagGoodPackaging.
  ///
  /// In en, this message translates to:
  /// **'Good packaging'**
  String get tagGoodPackaging;

  /// No description provided for @tagAccurateOrder.
  ///
  /// In en, this message translates to:
  /// **'Accurate order'**
  String get tagAccurateOrder;

  /// No description provided for @tagFriendlyRider.
  ///
  /// In en, this message translates to:
  /// **'Friendly rider'**
  String get tagFriendlyRider;

  /// No description provided for @tabAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get tabAll;

  /// No description provided for @tabOngoing.
  ///
  /// In en, this message translates to:
  /// **'Ongoing'**
  String get tabOngoing;

  /// No description provided for @onTheWay.
  ///
  /// In en, this message translates to:
  /// **'On the way'**
  String get onTheWay;

  /// No description provided for @arrivingSoon.
  ///
  /// In en, this message translates to:
  /// **'Arriving soon, please wait'**
  String get arrivingSoon;

  /// No description provided for @yourOrderIsReady.
  ///
  /// In en, this message translates to:
  /// **'Your order is ready'**
  String get yourOrderIsReady;

  /// No description provided for @orderUpdate.
  ///
  /// In en, this message translates to:
  /// **'Order update'**
  String get orderUpdate;

  /// No description provided for @trackingReadyMessage.
  ///
  /// In en, this message translates to:
  /// **'Your order is ready. A rider will pick it up soon.'**
  String get trackingReadyMessage;

  /// No description provided for @trackingOnTheWayMessage.
  ///
  /// In en, this message translates to:
  /// **'Your order is on the way. Get ready to enjoy your food!'**
  String get trackingOnTheWayMessage;

  /// No description provided for @trackingDeliveredMessage.
  ///
  /// In en, this message translates to:
  /// **'Your order has been delivered. Enjoy your food!'**
  String get trackingDeliveredMessage;

  /// No description provided for @trackingUpdatingMessage.
  ///
  /// In en, this message translates to:
  /// **'We are updating your order.'**
  String get trackingUpdatingMessage;

  /// No description provided for @restaurantReceivedOrder.
  ///
  /// In en, this message translates to:
  /// **'{restaurant} received your order.'**
  String restaurantReceivedOrder(String restaurant);

  /// No description provided for @restaurantPreparingOrder.
  ///
  /// In en, this message translates to:
  /// **'{restaurant} is preparing your order.'**
  String restaurantPreparingOrder(String restaurant);

  /// No description provided for @sortRelevance.
  ///
  /// In en, this message translates to:
  /// **'Relevance'**
  String get sortRelevance;

  /// No description provided for @sortPriceLowToHigh.
  ///
  /// In en, this message translates to:
  /// **'Price: low to high'**
  String get sortPriceLowToHigh;

  /// No description provided for @sortRating.
  ///
  /// In en, this message translates to:
  /// **'Rating'**
  String get sortRating;

  /// No description provided for @sortDeliveryTime.
  ///
  /// In en, this message translates to:
  /// **'Delivery time'**
  String get sortDeliveryTime;

  /// No description provided for @priceUnder200.
  ///
  /// In en, this message translates to:
  /// **'Under ৳200'**
  String get priceUnder200;

  /// No description provided for @dietHealthy.
  ///
  /// In en, this message translates to:
  /// **'Healthy'**
  String get dietHealthy;

  /// No description provided for @dietVegetarian.
  ///
  /// In en, this message translates to:
  /// **'Vegetarian'**
  String get dietVegetarian;

  /// No description provided for @dietSpicy.
  ///
  /// In en, this message translates to:
  /// **'Spicy'**
  String get dietSpicy;

  /// No description provided for @showResults.
  ///
  /// In en, this message translates to:
  /// **'Show results'**
  String get showResults;

  /// No description provided for @showResultCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Show 1 result} other{Show {count} results}}'**
  String showResultCount(int count);

  /// No description provided for @seeAll.
  ///
  /// In en, this message translates to:
  /// **'See All'**
  String get seeAll;

  /// No description provided for @noDataFound.
  ///
  /// In en, this message translates to:
  /// **'No data found'**
  String get noDataFound;

  /// No description provided for @browseFood.
  ///
  /// In en, this message translates to:
  /// **'Browse Food'**
  String get browseFood;

  /// No description provided for @payOnline.
  ///
  /// In en, this message translates to:
  /// **'Pay online'**
  String get payOnline;

  /// No description provided for @payOnlineSubtitle.
  ///
  /// In en, this message translates to:
  /// **'bKash, Nagad, Rocket or card'**
  String get payOnlineSubtitle;

  /// No description provided for @payWithEps.
  ///
  /// In en, this message translates to:
  /// **'Secure online payment by EPS'**
  String get payWithEps;

  /// No description provided for @payment.
  ///
  /// In en, this message translates to:
  /// **'Payment'**
  String get payment;

  /// No description provided for @confirmingPayment.
  ///
  /// In en, this message translates to:
  /// **'Confirming your payment...'**
  String get confirmingPayment;

  /// No description provided for @confirmingPaymentSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Please wait while we confirm your payment with EPS'**
  String get confirmingPaymentSubtitle;

  /// No description provided for @paymentFailed.
  ///
  /// In en, this message translates to:
  /// **'Payment failed'**
  String get paymentFailed;

  /// No description provided for @paymentFailedReason.
  ///
  /// In en, this message translates to:
  /// **'Payment failed: {reason}'**
  String paymentFailedReason(String reason);

  /// No description provided for @paymentCancelled.
  ///
  /// In en, this message translates to:
  /// **'Payment cancelled'**
  String get paymentCancelled;

  /// No description provided for @paymentExpired.
  ///
  /// In en, this message translates to:
  /// **'Payment expired. Please try again'**
  String get paymentExpired;

  /// No description provided for @paymentPendingUpdateShortly.
  ///
  /// In en, this message translates to:
  /// **'We\'ll update your order shortly'**
  String get paymentPendingUpdateShortly;

  /// No description provided for @addPhoneToPayOnline.
  ///
  /// In en, this message translates to:
  /// **'Add a phone number to your address to pay online'**
  String get addPhoneToPayOnline;

  /// No description provided for @addPhone.
  ///
  /// In en, this message translates to:
  /// **'Add phone'**
  String get addPhone;

  /// No description provided for @paymentUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Online payment isn\'t available right now. You can pay with cash on delivery'**
  String get paymentUnavailable;

  /// No description provided for @paymentGatewayError.
  ///
  /// In en, this message translates to:
  /// **'Payment service didn\'t respond. Try again. Nothing was charged'**
  String get paymentGatewayError;

  /// No description provided for @paymentResumedOrderPlaced.
  ///
  /// In en, this message translates to:
  /// **'Your online payment went through. Order {orderNumber} is placed'**
  String paymentResumedOrderPlaced(String orderNumber);

  /// No description provided for @paymentPaid.
  ///
  /// In en, this message translates to:
  /// **'Paid'**
  String get paymentPaid;

  /// No description provided for @paymentRefunded.
  ///
  /// In en, this message translates to:
  /// **'Refunded'**
  String get paymentRefunded;

  /// No description provided for @refundHandledByTeam.
  ///
  /// In en, this message translates to:
  /// **'Your refund is being handled by our team'**
  String get refundHandledByTeam;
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
      <String>['bn', 'en'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'bn':
      return AppLocalizationsBn();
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
