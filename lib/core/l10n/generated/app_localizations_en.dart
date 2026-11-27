// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appName => 'Cheering Partner';

  @override
  String get loginTitle => 'Welcome back';

  @override
  String get loginSubtitle => 'Sign in to continue';

  @override
  String get loginButton => 'Sign In';

  @override
  String get registerTitle => 'Create account';

  @override
  String get registerButton => 'Sign Up';

  @override
  String get logoutButton => 'Log Out';

  @override
  String get otpTitle => 'Verify your number';

  @override
  String otpSubtitle(String phone) {
    return 'Enter the 6-digit code sent to $phone';
  }

  @override
  String get emailLabel => 'Email';

  @override
  String get passwordLabel => 'Password';

  @override
  String get phoneLabel => 'Phone number';

  @override
  String get nameLabel => 'Full name';

  @override
  String get homeTitle => 'Home';

  @override
  String get settingsTitle => 'Settings';

  @override
  String get languageLabel => 'Language';

  @override
  String get themeLabel => 'Theme';

  @override
  String get themeDark => 'Dark';

  @override
  String get themeLight => 'Light';

  @override
  String get themeSystem => 'System';

  @override
  String get errorGeneric => 'Something went wrong. Please try again.';

  @override
  String get errorNetwork => 'No internet connection.';

  @override
  String get errorUnauthorized => 'Session expired. Please login again.';

  @override
  String get retryButton => 'Retry';

  @override
  String get loadingText => 'Loading...';

  @override
  String get getStartedButton => 'Get Started';

  @override
  String get splashTitle => 'CHEERING';

  @override
  String get splashSubtitle => 'Order everything';

  @override
  String get onboardingTitle1 => 'Order Food & Book Rides';

  @override
  String get onboardingSubtitle1 =>
      'Enjoy fast food delivery, instant ride booking, and trusted everyday services with just a few simple taps.';

  @override
  String get onboardingTitle2 => 'Pay & Top Up Instantly';

  @override
  String get onboardingSubtitle2 =>
      'Add money, make secure payments, and manage your wallet anytime with a smooth and simple experience.';

  @override
  String get onboardingTitle3 => 'Shop & Save Every Day';

  @override
  String get onboardingSubtitle3 =>
      'Buy groceries, order medicines, explore great deals, and enjoy everything you need in one convenient app.';

  @override
  String get favoritesTitle => 'My Favorites';

  @override
  String get favoritesEmptyTitle => 'Your Favorite is empty';

  @override
  String get favoritesEmptyMessage =>
      'You haven\'t added anything to your favorite yet';

  @override
  String get favoritesExploreButton => 'Start Explore';

  @override
  String get favoritesLoadFailed => 'Failed to load favorites';

  @override
  String get aConcernOf => 'A Concern of ';

  @override
  String get privacyPolicy => 'Privacy Policy';

  @override
  String get termsConditions => 'Terms & Conditions';

  @override
  String get ourStory => 'Our Story';

  @override
  String get aboutUs => 'About Us';

  @override
  String get saveAddress => 'Save Address';

  @override
  String get phoneNumber => 'Phone Number';

  @override
  String get landmarkHelpsTheRiderFind => 'Landmark (helps the rider find you)';

  @override
  String get typeYouLocation => 'type you location';

  @override
  String get area => 'Area';

  @override
  String get houseRoadBlock => 'House / road / block';

  @override
  String get addAddress => 'Add Address';

  @override
  String get savedAddress => 'Saved Address';

  @override
  String get myAddress => 'My Address';

  @override
  String get searchYourArea => 'Search your area ...';

  @override
  String get pleaseSelectYourLocationOn =>
      'Please select your location on the map';

  @override
  String get change => 'Change';

  @override
  String get tapToAddYourLocation => 'Tap to add your location';

  @override
  String get enterManually => 'Enter Manually';

  @override
  String get useCurrentLocation => 'Use current location';

  @override
  String get delete => 'Delete';

  @override
  String get setAsDefault => 'Set as Default';

  @override
  String get edit => 'Edit';

  @override
  String get deliveryTo => 'Delivery to';

  @override
  String get addYourDeliveryAddressFor =>
      'Add your delivery address\nfor a faster checkout experience';

  @override
  String get noSavedAddress => 'No saved address';

  @override
  String get confirmLocation => 'Confirm Location';

  @override
  String get clear => 'Clear';

  @override
  String get noPlacesFoundTryAdding =>
      'No places found. Try adding area and city, e.g. Dhanmondi, Dhaka';

  @override
  String get other => 'Other';

  @override
  String get work => 'Work';

  @override
  String get saveAs => 'Save As';

  @override
  String get setAnotherAddressAsDefault =>
      'Set another address as default before deleting this one';

  @override
  String get tapToSave => 'Tap to Save';

  @override
  String get defaultLabel => 'Default';

  @override
  String get confirm => 'Confirm';

  @override
  String get yourName => 'Your Name';

  @override
  String get enterYourNameToFinish =>
      'Enter your name to finish creating your account.';

  @override
  String get tellUsAboutYou => 'Tell us about you';

  @override
  String get continueWithGoogle => 'Continue with Google';

  @override
  String get or => '   Or   ';

  @override
  String get enterYourEmail => 'Enter your email';

  @override
  String get hiWelcomeBack => 'Hi, Welcome Back! 👋';

  @override
  String get maybeLater => 'Maybe Later';

  @override
  String get optionalEnableForFasterSign =>
      'Optional — enable for faster sign-in, or continue to the app.';

  @override
  String get sendResetCode => 'Send Reset Code';

  @override
  String get enterTheEmailAssociatedWith =>
      'Enter the email associated with your account and we\'ll send you a verification code.';

  @override
  String get forgotPassword => 'Forgot Password? 🔐';

  @override
  String get didnTReceiveCode => 'Didn\'t receive code?';

  @override
  String get confirmSubmit => 'Confirm & Submit';

  @override
  String verificationCodeSent(Object email) {
    return 'We have sent a verification code to $email';
  }

  @override
  String get enterOtp => 'Enter OTP';

  @override
  String get loginWithPassword => 'Login with Password';

  @override
  String get forgotPassword2 => 'Forgot Password?';

  @override
  String get enterYourPassword => 'Enter your password';

  @override
  String enterYourPasswordFor(Object email) {
    return 'Enter your password for $email';
  }

  @override
  String get resetPassword => 'Reset Password';

  @override
  String get reEnterPassword => 'Re-enter Password';

  @override
  String get newPassword => 'New Password';

  @override
  String get enterYourDesiredPasswordIn =>
      'Enter your desired password in both fields.';

  @override
  String get setPassword => 'Set Password';

  @override
  String get yourPasswordHasBeenUpdated =>
      'Your password has been updated successfully. Please log in with your new password to continue.';

  @override
  String get passwordChanged => 'Password Changed!';

  @override
  String get loginSignUp => 'Login / Sign up';

  @override
  String get cancel => 'Cancel';

  @override
  String get logInToYourCheering => 'Log in to your Cheering account';

  @override
  String get looksLikeYouHavenT =>
      'Looks like you haven\'t added anything yet.\nExplore restaurants to get started.';

  @override
  String get yourCartIsEmpty => 'Your cart is empty';

  @override
  String get pickupModeIsNotAvailable => 'Pickup mode is not available yet';

  @override
  String get yourCart => 'Your cart';

  @override
  String get paymentMethod => 'Payment method';

  @override
  String get placeOrder => 'Place order';

  @override
  String get checkout => 'Checkout';

  @override
  String get backToHome => 'Back to home';

  @override
  String get trackOrder => 'Track order';

  @override
  String get orderId => 'Order ID';

  @override
  String preparingOrderEta(Object restaurantName, Object eta) {
    return '$restaurantName is preparing your order.\nEstimated delivery in ~ $eta mins.';
  }

  @override
  String get orderPlaced => 'Order placed!';

  @override
  String modifyCountdown(Object seconds) {
    return 'Modify(00:0$seconds)';
  }

  @override
  String get pleaseWaitAMomentWhile =>
      'Please wait a moment while we confirm your order This won\'t take long';

  @override
  String get placingYourOrder => 'Placing your Order...';

  @override
  String get billDetails => 'Bill details';

  @override
  String get viewDetailsBillings => 'View details billings';

  @override
  String get includingFeeTaxes => '(Including fee, taxes)\n';

  @override
  String get total => 'Total ';

  @override
  String get addOns => 'Add-ons';

  @override
  String get addMoreItems => 'Add more items';

  @override
  String itemsCount(Object itemCount) {
    return '$itemCount Items';
  }

  @override
  String etaRange(Object etaMinMinutes, Object etaMaxMinutes) {
    return '$etaMinMinutes-$etaMaxMinutes min';
  }

  @override
  String get payWhenYourOrderArrives => 'Pay when your order arrives';

  @override
  String get cashOnDelivery => 'Cash on delivery';

  @override
  String get tipGoesRightToThe => '100% tip goes right to the rider.';

  @override
  String get tipToYourRider => 'Tip to your rider';

  @override
  String get noMessagesYet => 'No messages yet';

  @override
  String get cellularCallIsNotAvailable => 'Cellular call is not available';

  @override
  String get typeAMessage => 'Type a message ...';

  @override
  String get weAreWorkingHardTo =>
      'We are working hard to bring you a vibrant community experience. Stay tuned for exciting updates!';

  @override
  String get comingSoon => 'Coming Soon!';

  @override
  String get community => 'Community';

  @override
  String get noRestaurantsFound => 'No restaurants found';

  @override
  String get searchForRestaurant => 'Search for restaurant...';

  @override
  String get noMenuAvailable => 'No menu available';

  @override
  String get restaurantIsCurrentlyClosed => 'Restaurant is currently closed';

  @override
  String get close => 'Close';

  @override
  String get category => 'Category';

  @override
  String get allRestaurants => 'All Restaurants';

  @override
  String get discoverWhatEveryoneSEating => 'Discover what everyone\'s eating';

  @override
  String get bites => 'Bites 🔥';

  @override
  String prepTime(Object avgPrepTimeMins) {
    return ' $avgPrepTimeMins mins';
  }

  @override
  String get closedForNow => 'Closed for\nnow';

  @override
  String get thisRestaurantIsCurrentlyClosed =>
      'This restaurant is currently closed.';

  @override
  String get topRestaurants => 'Top Restaurants';

  @override
  String get foodNear => 'Food Near 🔥';

  @override
  String get todaySDeals => 'Today’s Deals';

  @override
  String get topSellers => 'Top Sellers';

  @override
  String get viewCart => 'View cart';

  @override
  String get chooseVariant => 'Choose Variant';

  @override
  String added(Object count) {
    return '$count added';
  }

  @override
  String distanceDot(Object distance) {
    return '  •  ${distance}Km';
  }

  @override
  String get view => 'View';

  @override
  String get searchMenu => 'Search Menu';

  @override
  String distanceLine(Object distanceKm) {
    return ' ${distanceKm}Km\n';
  }

  @override
  String get fastest => 'Fastest';

  @override
  String get rating => 'Rating 4+';

  @override
  String get under => 'Under ৳300';

  @override
  String prepTimePadded(Object avgPrepTimeMins) {
    return ' $avgPrepTimeMins mins  ';
  }

  @override
  String ratingCountLabel(Object ratingCount) {
    return '($ratingCount review) · ';
  }

  @override
  String get closedForNow2 => 'Closed for now';

  @override
  String viewCartTotal(Object total) {
    return 'View cart · ৳$total';
  }

  @override
  String get trackOrder2 => 'Track Order';

  @override
  String get orderAgain => 'Order Again';

  @override
  String get rateOrder => 'Rate Order';

  @override
  String orderIn(Object scheduledFor) {
    return 'Order In $scheduledFor';
  }

  @override
  String get unableToLoadOrder => 'Unable to load order';

  @override
  String get orderDetails => 'Order Details';

  @override
  String get looksLikeYouHavenT2 =>
      'Looks like you haven\'t any order yet.\nExplore our categories and order now.';

  @override
  String get noOrderYet => 'No Order Yet';

  @override
  String get order => 'Order';

  @override
  String get submitReview => 'Submit Review';

  @override
  String get rateYourOrder => 'Rate Your Order';

  @override
  String get thankYouYourReviewHas =>
      'Thank you! Your review has been submitted.';

  @override
  String get deliveredTo => 'Delivered to';

  @override
  String scheduledAt(Object scheduledFor) {
    return 'Scheduled at $scheduledFor';
  }

  @override
  String get yourOrdersWillAppearHere =>
      'Your orders will appear here once you place one.';

  @override
  String get tellUsWhatYouLiked =>
      'Tell us what you liked or what could be better...';

  @override
  String get leaveACommentOptional => 'Leave a comment (optional)';

  @override
  String get rateRestaurant => 'Rate restaurant';

  @override
  String get whatWentWell => 'What went well?';

  @override
  String get yourFeedbackHelpsOtherCustomers =>
      'Your feedback helps other customers and the restaurant';

  @override
  String howWas(Object restaurantName) {
    return 'How was $restaurantName?';
  }

  @override
  String deliveredInMins(Object deliveryMinutes) {
    return 'Delivered in $deliveryMinutes mins';
  }

  @override
  String get rateYourRider => 'Rate your rider';

  @override
  String get saveChanges => 'Save Changes';

  @override
  String get fullName => 'Full Name';

  @override
  String get accountSettings => 'Account Settings';

  @override
  String get youWillNeedToLogin =>
      'You will need to login again to access your account';

  @override
  String get areYouSureWantTo => 'Are you sure want\nto logout?';

  @override
  String get logout => 'Logout';

  @override
  String get aboutUs2 => 'About us';

  @override
  String get helpCenter => 'Help Center';

  @override
  String get support => 'Support';

  @override
  String get address => 'Address';

  @override
  String get editProfile => 'Edit Profile';

  @override
  String get myAccount => 'My Account';

  @override
  String get profile => 'Profile';

  @override
  String get loginSignUp2 => 'Login/ Sign up';

  @override
  String get signInToAccessYour =>
      'Sign in to access your order, settings, reward, and exclusive benefits';

  @override
  String get welcomeToCheering => 'Welcome to Cheering';

  @override
  String get noResultsFound => 'No results found';

  @override
  String get searchFood => 'Search Food';

  @override
  String get sort => 'Sort';

  @override
  String get reset => 'Reset';

  @override
  String get filterSort => 'Filter & Sort';

  @override
  String get recentSearches => 'Recent searches';

  @override
  String get dishes => 'Dishes';

  @override
  String get restaurants => 'Restaurants';

  @override
  String get topPicsForYou => 'Top Pics for you';

  @override
  String get allStores => 'All Stores';

  @override
  String get searchForProductOrBrands => 'Search for product or brands...';

  @override
  String get grocery => 'Grocery';

  @override
  String get searchForHelp => 'Search for help';

  @override
  String get youCanToggleStoreStatus =>
      'You can toggle store status from your store settings or dashboard.';

  @override
  String get howDoIPauseMy => 'How do I pause my store?';

  @override
  String get yourRatingIsAnAverage =>
      'Your rating is an average of customer reviews submitted over the last 90 days.';

  @override
  String get howIsMyRatingCalculated => 'How is my rating calculated?';

  @override
  String get payoutsAreProcessedInstantlyTo =>
      'Payouts are processed instantly to your mobile wallet or within 1–2 business days to your bank.';

  @override
  String get whenDoPayoutsArrive => 'When do payouts arrive?';

  @override
  String get youCanReachOurSupport =>
      'You can reach our support team via the “Contact Us” option available in the app.';

  @override
  String get howDoRefundsWork => 'How do refunds work?';

  @override
  String get youCanAddOrEdit =>
      'You can add or edit items directly in the Menu tab from the bottom navigation.';

  @override
  String get howDoIUpdateMy => 'How do I update my menu?';

  @override
  String get delivered => 'Delivered';

  @override
  String get riderPickedUpOrder => 'Rider picked up order';

  @override
  String get preparingYourOrder => 'Preparing your order';

  @override
  String get orderPlacedTitle => 'Order placed';

  @override
  String get details => 'Details';

  @override
  String get myOrder => 'My Order';

  @override
  String orderIdLabel(Object id) {
    return 'ID $id';
  }

  @override
  String get trackRider => 'Track Rider';

  @override
  String get store => 'Store';

  @override
  String get food => 'Food';

  @override
  String get noOptionsAvailable => 'No options available';

  @override
  String get additionalNotes => 'Additional Notes';

  @override
  String get enterStoreName => 'Enter store name';

  @override
  String get storeName => 'Store Name *';

  @override
  String get cropImage => 'Crop Image';

  @override
  String errorPickingFile(Object e) {
    return 'Error picking file: $e';
  }

  @override
  String get anyFile => 'Any File';

  @override
  String get documents => 'Documents';

  @override
  String get selectFileType => 'Select File Type';

  @override
  String get gallery => 'Gallery';

  @override
  String get camera => 'Camera';

  @override
  String get selectPhoto => 'Select Photo';

  @override
  String get selectRestaurantRating =>
      'Please select a rating for the restaurant';

  @override
  String get selectRiderRating => 'Please select a rating for the rider';

  @override
  String get errorTimeout => 'Connection timed out. Please try again.';

  @override
  String cartItemCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count items',
      one: '1 item',
    );
    return '$_temp0';
  }

  @override
  String get rider => 'Rider';

  @override
  String get restaurant => 'Restaurant';

  @override
  String get selectDeliveryAddress => 'Select Delivery Address';

  @override
  String get applyPromo => 'Apply Promo';

  @override
  String get loginRequired => 'Login Required';

  @override
  String get loginRequiredSubtitle => 'Please log in or sign up to continue.';

  @override
  String get locationServiceDisabled =>
      'Location services are disabled on your device.';

  @override
  String get locationPermissionDenied => 'Location permissions are denied.';

  @override
  String get locationPermissionDeniedForever =>
      'Location permissions are permanently denied.';

  @override
  String get locationUnavailable => 'Unable to get your current location.';

  @override
  String get totalItems => 'Total Items';

  @override
  String get minOrderAmount => 'Min Order Amount';

  @override
  String get itemTotal => 'Item total';

  @override
  String get subtotal => 'Subtotal';

  @override
  String get deliveryFee => 'Delivery fee';

  @override
  String get free => 'Free';

  @override
  String get deliveryDiscount => 'Delivery discount';

  @override
  String get priorityFee => 'Priority fee';

  @override
  String get tax => 'Tax';

  @override
  String get platformFee => 'Platform fee';

  @override
  String get riderTip => 'Rider tip';

  @override
  String get discount => 'Discount';

  @override
  String get grandTotal => 'Grand Total';

  @override
  String shareRestaurant(String name, String link) {
    return 'Check out $name on Cheering!\n$link';
  }

  @override
  String distanceKm(Object distance) {
    return '${distance}Km';
  }

  @override
  String get gettingLocation => 'Getting location...';

  @override
  String get packagingFee => 'Packaging fee';

  @override
  String piecesCount(Object count) {
    return '$count pcs';
  }

  @override
  String orderNumberLabel(Object id) {
    return 'Order $id';
  }

  @override
  String todayAt(Object time) {
    return 'Today, $time';
  }

  @override
  String get sortBy => 'Sort by';

  @override
  String get priceRange => 'Price range';

  @override
  String get dietary => 'Dietary';

  @override
  String get emailSubtitleSignUp =>
      'Enter your email to receive a verification code';

  @override
  String get emailSubtitleSignIn => 'Enter your email and password to sign in';

  @override
  String get sendVerificationCode => 'Send Verification Code';

  @override
  String get continueWithEmail => 'Continue with Email';

  @override
  String get alreadyHaveAccount => 'Already have an account? ';

  @override
  String get dontHaveAccount => 'Don\'t have an account? ';

  @override
  String resendIn(int seconds) {
    return 'Resend in (${seconds}s)';
  }

  @override
  String get resendCode => 'Resend Code';

  @override
  String get loginNow => 'Login Now';

  @override
  String get proceedToCheckout => 'Proceed to checkout';

  @override
  String get delivery => 'Delivery';

  @override
  String get pickup => 'Pickup';

  @override
  String get tip => 'Tip';

  @override
  String get notNow => 'Not now';

  @override
  String get deliveryAddress => 'Delivery Address';

  @override
  String get placing => 'Placing...';

  @override
  String get looksGood => 'Looks Good';

  @override
  String get watch => 'Watch';

  @override
  String get open => 'Open';

  @override
  String get closed => 'Closed';

  @override
  String get freeDelivery => 'Free Delivery';

  @override
  String get currentLocation => 'Current Location';

  @override
  String appVersion(String version) {
    return 'Version $version';
  }

  @override
  String get statusPending => 'Pending';

  @override
  String get statusPreparing => 'Preparing';

  @override
  String get statusReady => 'Ready';

  @override
  String get statusPickedUp => 'Picked up';

  @override
  String get statusCancelled => 'Cancelled';

  @override
  String get tagGreatTaste => 'Great taste';

  @override
  String get tagFastDelivery => 'Fast delivery';

  @override
  String get tagGoodPackaging => 'Good packaging';

  @override
  String get tagAccurateOrder => 'Accurate order';

  @override
  String get tagFriendlyRider => 'Friendly rider';

  @override
  String get tabAll => 'All';

  @override
  String get tabOngoing => 'Ongoing';

  @override
  String get onTheWay => 'On the way';

  @override
  String get arrivingSoon => 'Arriving soon, please wait';

  @override
  String get yourOrderIsReady => 'Your order is ready';

  @override
  String get orderUpdate => 'Order update';

  @override
  String get trackingReadyMessage =>
      'Your order is ready. A rider will pick it up soon.';

  @override
  String get trackingOnTheWayMessage =>
      'Your order is on the way. Get ready to enjoy your food!';

  @override
  String get trackingDeliveredMessage =>
      'Your order has been delivered. Enjoy your food!';

  @override
  String get trackingUpdatingMessage => 'We are updating your order.';

  @override
  String restaurantReceivedOrder(String restaurant) {
    return '$restaurant received your order.';
  }

  @override
  String restaurantPreparingOrder(String restaurant) {
    return '$restaurant is preparing your order.';
  }

  @override
  String get sortRelevance => 'Relevance';

  @override
  String get sortPriceLowToHigh => 'Price: low to high';

  @override
  String get sortRating => 'Rating';

  @override
  String get sortDeliveryTime => 'Delivery time';

  @override
  String get priceUnder200 => 'Under ৳200';

  @override
  String get dietHealthy => 'Healthy';

  @override
  String get dietVegetarian => 'Vegetarian';

  @override
  String get dietSpicy => 'Spicy';

  @override
  String get showResults => 'Show results';

  @override
  String showResultCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Show $count results',
      one: 'Show 1 result',
    );
    return '$_temp0';
  }

  @override
  String get seeAll => 'See All';

  @override
  String get noDataFound => 'No data found';

  @override
  String get browseFood => 'Browse Food';

  @override
  String get payOnline => 'Pay online';

  @override
  String get payOnlineSubtitle => 'bKash, Nagad, Rocket or card';

  @override
  String get payWithEps => 'Secure online payment by EPS';

  @override
  String get payment => 'Payment';

  @override
  String get confirmingPayment => 'Confirming your payment...';

  @override
  String get confirmingPaymentSubtitle =>
      'Please wait while we confirm your payment with EPS';

  @override
  String get paymentFailed => 'Payment failed';

  @override
  String paymentFailedReason(String reason) {
    return 'Payment failed: $reason';
  }

  @override
  String get paymentCancelled => 'Payment cancelled';

  @override
  String get paymentExpired => 'Payment expired. Please try again';

  @override
  String get paymentPendingUpdateShortly => 'We\'ll update your order shortly';

  @override
  String get addPhoneToPayOnline =>
      'Add a phone number to your address to pay online';

  @override
  String get addPhone => 'Add phone';

  @override
  String get paymentUnavailable =>
      'Online payment isn\'t available right now. You can pay with cash on delivery';

  @override
  String get paymentGatewayError =>
      'Payment service didn\'t respond. Try again. Nothing was charged';

  @override
  String paymentResumedOrderPlaced(String orderNumber) {
    return 'Your online payment went through. Order $orderNumber is placed';
  }

  @override
  String get paymentPaid => 'Paid';

  @override
  String get paymentRefunded => 'Refunded';

  @override
  String get refundHandledByTeam => 'Your refund is being handled by our team';
}
