import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_si.dart';
import 'app_localizations_ta.dart';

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
    Locale('en'),
    Locale('si'),
    Locale('ta'),
  ];

  /// No description provided for @appTitle.
  ///
  /// In en, this message translates to:
  /// **'MindCare'**
  String get appTitle;

  /// No description provided for @welcomeBack.
  ///
  /// In en, this message translates to:
  /// **'Welcome Back'**
  String get welcomeBack;

  /// No description provided for @getStarted.
  ///
  /// In en, this message translates to:
  /// **'Get Started'**
  String get getStarted;

  /// No description provided for @login.
  ///
  /// In en, this message translates to:
  /// **'Login'**
  String get login;

  /// No description provided for @register.
  ///
  /// In en, this message translates to:
  /// **'Register'**
  String get register;

  /// No description provided for @logout.
  ///
  /// In en, this message translates to:
  /// **'Logout'**
  String get logout;

  /// No description provided for @confirmLogout.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to logout?'**
  String get confirmLogout;

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @back.
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get back;

  /// No description provided for @dismiss.
  ///
  /// In en, this message translates to:
  /// **'Dismiss'**
  String get dismiss;

  /// No description provided for @email.
  ///
  /// In en, this message translates to:
  /// **'Email Address'**
  String get email;

  /// No description provided for @password.
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get password;

  /// No description provided for @confirmPassword.
  ///
  /// In en, this message translates to:
  /// **'Confirm Password'**
  String get confirmPassword;

  /// No description provided for @fullName.
  ///
  /// In en, this message translates to:
  /// **'Full Name'**
  String get fullName;

  /// No description provided for @phoneNumber.
  ///
  /// In en, this message translates to:
  /// **'Phone Number'**
  String get phoneNumber;

  /// No description provided for @rememberMe.
  ///
  /// In en, this message translates to:
  /// **'Remember Me'**
  String get rememberMe;

  /// No description provided for @forgotPassword.
  ///
  /// In en, this message translates to:
  /// **'Forgot Password?'**
  String get forgotPassword;

  /// No description provided for @forgotPasswordTitle.
  ///
  /// In en, this message translates to:
  /// **'Forgot Password?'**
  String get forgotPasswordTitle;

  /// No description provided for @forgotPasswordSubtitle.
  ///
  /// In en, this message translates to:
  /// **'No worries! Enter your email address and we\'ll send you a link to reset your password.'**
  String get forgotPasswordSubtitle;

  /// No description provided for @sendResetLink.
  ///
  /// In en, this message translates to:
  /// **'Send Reset Link'**
  String get sendResetLink;

  /// No description provided for @emailSent.
  ///
  /// In en, this message translates to:
  /// **'Email Sent!'**
  String get emailSent;

  /// No description provided for @checkInbox.
  ///
  /// In en, this message translates to:
  /// **'Check your inbox and click the link to reset your password.'**
  String get checkInbox;

  /// No description provided for @backToLogin.
  ///
  /// In en, this message translates to:
  /// **'Back to Login'**
  String get backToLogin;

  /// No description provided for @didntReceiveEmail.
  ///
  /// In en, this message translates to:
  /// **'Didn\'t receive the email? Try again'**
  String get didntReceiveEmail;

  /// No description provided for @alreadyHaveAccount.
  ///
  /// In en, this message translates to:
  /// **'Already have an account?'**
  String get alreadyHaveAccount;

  /// No description provided for @newHere.
  ///
  /// In en, this message translates to:
  /// **'New here?'**
  String get newHere;

  /// No description provided for @agreeToTerms.
  ///
  /// In en, this message translates to:
  /// **'I agree to the'**
  String get agreeToTerms;

  /// No description provided for @termsAndConditions.
  ///
  /// In en, this message translates to:
  /// **'Terms & Conditions'**
  String get termsAndConditions;

  /// No description provided for @and.
  ///
  /// In en, this message translates to:
  /// **'and'**
  String get and;

  /// No description provided for @privacyPolicy.
  ///
  /// In en, this message translates to:
  /// **'Privacy Policy'**
  String get privacyPolicy;

  /// No description provided for @myProfile.
  ///
  /// In en, this message translates to:
  /// **'My Profile'**
  String get myProfile;

  /// No description provided for @yourStatistics.
  ///
  /// In en, this message translates to:
  /// **'Your Statistics'**
  String get yourStatistics;

  /// No description provided for @videosWatched.
  ///
  /// In en, this message translates to:
  /// **'Videos Watched'**
  String get videosWatched;

  /// No description provided for @completed.
  ///
  /// In en, this message translates to:
  /// **'Completed'**
  String get completed;

  /// No description provided for @watchTime.
  ///
  /// In en, this message translates to:
  /// **'Watch Time'**
  String get watchTime;

  /// No description provided for @completionRate.
  ///
  /// In en, this message translates to:
  /// **'Completion Rate'**
  String get completionRate;

  /// No description provided for @yourProgress.
  ///
  /// In en, this message translates to:
  /// **'Your Progress'**
  String get yourProgress;

  /// No description provided for @motivationStart.
  ///
  /// In en, this message translates to:
  /// **'🌟 Start your wellness journey today!'**
  String get motivationStart;

  /// No description provided for @motivationGreat.
  ///
  /// In en, this message translates to:
  /// **'💪 Great start! Keep going!'**
  String get motivationGreat;

  /// No description provided for @motivationFire.
  ///
  /// In en, this message translates to:
  /// **'🔥 You\'re on fire! Keep it up!'**
  String get motivationFire;

  /// No description provided for @motivationChampion.
  ///
  /// In en, this message translates to:
  /// **'🎯 Amazing progress! You\'re a wellness champion!'**
  String get motivationChampion;

  /// No description provided for @keepPracticing.
  ///
  /// In en, this message translates to:
  /// **'Keep practicing for better mental wellness'**
  String get keepPracticing;

  /// No description provided for @suggestedForYou.
  ///
  /// In en, this message translates to:
  /// **'Suggested for You'**
  String get suggestedForYou;

  /// No description provided for @wellnessResources.
  ///
  /// In en, this message translates to:
  /// **'Wellness Resources'**
  String get wellnessResources;

  /// No description provided for @guidedVideos.
  ///
  /// In en, this message translates to:
  /// **'Guided videos for your mental wellness'**
  String get guidedVideos;

  /// No description provided for @searchResources.
  ///
  /// In en, this message translates to:
  /// **'Search resources...'**
  String get searchResources;

  /// No description provided for @watched.
  ///
  /// In en, this message translates to:
  /// **'watched'**
  String get watched;

  /// No description provided for @all.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get all;

  /// No description provided for @meditation.
  ///
  /// In en, this message translates to:
  /// **'Meditation'**
  String get meditation;

  /// No description provided for @therapy.
  ///
  /// In en, this message translates to:
  /// **'Therapy'**
  String get therapy;

  /// No description provided for @breathing.
  ///
  /// In en, this message translates to:
  /// **'Breathing'**
  String get breathing;

  /// No description provided for @sleep.
  ///
  /// In en, this message translates to:
  /// **'Sleep'**
  String get sleep;

  /// No description provided for @focus.
  ///
  /// In en, this message translates to:
  /// **'Focus'**
  String get focus;

  /// No description provided for @selfMotivation.
  ///
  /// In en, this message translates to:
  /// **'Self Motivation'**
  String get selfMotivation;

  /// No description provided for @stress.
  ///
  /// In en, this message translates to:
  /// **'Stress'**
  String get stress;

  /// No description provided for @wellness.
  ///
  /// In en, this message translates to:
  /// **'Wellness'**
  String get wellness;

  /// No description provided for @music.
  ///
  /// In en, this message translates to:
  /// **'Music'**
  String get music;

  /// No description provided for @myFavorites.
  ///
  /// In en, this message translates to:
  /// **'My Favorites'**
  String get myFavorites;

  /// No description provided for @recentlyUsed.
  ///
  /// In en, this message translates to:
  /// **'Recently Used'**
  String get recentlyUsed;

  /// No description provided for @guidedMeditation.
  ///
  /// In en, this message translates to:
  /// **'Guided meditation for your mental wellness'**
  String get guidedMeditation;

  /// No description provided for @tools.
  ///
  /// In en, this message translates to:
  /// **'TOOLS'**
  String get tools;

  /// No description provided for @exercises.
  ///
  /// In en, this message translates to:
  /// **'EXERCISES'**
  String get exercises;

  /// No description provided for @videoCompleted.
  ///
  /// In en, this message translates to:
  /// **'Video Completed!'**
  String get videoCompleted;

  /// No description provided for @greatJob.
  ///
  /// In en, this message translates to:
  /// **'Great job! Keep practicing for better mental wellness.'**
  String get greatJob;

  /// No description provided for @done.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get done;

  /// No description provided for @videoUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Video Unavailable'**
  String get videoUnavailable;

  /// No description provided for @videoError.
  ///
  /// In en, this message translates to:
  /// **'This video cannot be played. It may be private or restricted.'**
  String get videoError;

  /// No description provided for @goBack.
  ///
  /// In en, this message translates to:
  /// **'Go Back'**
  String get goBack;

  /// No description provided for @aboutThisVideo.
  ///
  /// In en, this message translates to:
  /// **'About this video'**
  String get aboutThisVideo;

  /// No description provided for @mentalWellnessTips.
  ///
  /// In en, this message translates to:
  /// **'Mental Wellness Tips'**
  String get mentalWellnessTips;

  /// No description provided for @accountSettings.
  ///
  /// In en, this message translates to:
  /// **'Account Settings'**
  String get accountSettings;

  /// No description provided for @changePassword.
  ///
  /// In en, this message translates to:
  /// **'Change Password'**
  String get changePassword;

  /// No description provided for @privacySettings.
  ///
  /// In en, this message translates to:
  /// **'Privacy Settings'**
  String get privacySettings;

  /// No description provided for @languages.
  ///
  /// In en, this message translates to:
  /// **'Languages'**
  String get languages;

  /// No description provided for @supportHelp.
  ///
  /// In en, this message translates to:
  /// **'Support / Help Center'**
  String get supportHelp;

  /// No description provided for @feedback.
  ///
  /// In en, this message translates to:
  /// **'Feedback'**
  String get feedback;

  /// No description provided for @selectLanguage.
  ///
  /// In en, this message translates to:
  /// **'Select Language'**
  String get selectLanguage;

  /// No description provided for @languageDescription.
  ///
  /// In en, this message translates to:
  /// **'Choose your preferred language for the app'**
  String get languageDescription;

  /// No description provided for @currentLanguage.
  ///
  /// In en, this message translates to:
  /// **'Current Language'**
  String get currentLanguage;

  /// No description provided for @english.
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get english;

  /// No description provided for @sinhala.
  ///
  /// In en, this message translates to:
  /// **'සිංහල'**
  String get sinhala;

  /// No description provided for @tamil.
  ///
  /// In en, this message translates to:
  /// **'தமிழ்'**
  String get tamil;

  /// No description provided for @languageChanged.
  ///
  /// In en, this message translates to:
  /// **'Language changed successfully!'**
  String get languageChanged;

  /// No description provided for @errorLoading.
  ///
  /// In en, this message translates to:
  /// **'Error loading'**
  String get errorLoading;

  /// No description provided for @retry.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get retry;

  /// No description provided for @noVideosAvailable.
  ///
  /// In en, this message translates to:
  /// **'No videos available'**
  String get noVideosAvailable;

  /// No description provided for @checkBackSoon.
  ///
  /// In en, this message translates to:
  /// **'Check back soon for new content'**
  String get checkBackSoon;

  /// No description provided for @noVideosFound.
  ///
  /// In en, this message translates to:
  /// **'No videos found'**
  String get noVideosFound;

  /// No description provided for @orContinueWith.
  ///
  /// In en, this message translates to:
  /// **'Or continue with'**
  String get orContinueWith;

  /// No description provided for @orSignInWith.
  ///
  /// In en, this message translates to:
  /// **'Or sign in with'**
  String get orSignInWith;

  /// No description provided for @loginWithGoogle.
  ///
  /// In en, this message translates to:
  /// **'Login with Google'**
  String get loginWithGoogle;

  /// No description provided for @loginWithFacebook.
  ///
  /// In en, this message translates to:
  /// **'Login with Facebook'**
  String get loginWithFacebook;

  /// No description provided for @signInWithGoogle.
  ///
  /// In en, this message translates to:
  /// **'Sign in with Google'**
  String get signInWithGoogle;

  /// No description provided for @signInWithFacebook.
  ///
  /// In en, this message translates to:
  /// **'Sign in with Facebook'**
  String get signInWithFacebook;

  /// No description provided for @loggingIn.
  ///
  /// In en, this message translates to:
  /// **'Logging in...'**
  String get loggingIn;

  /// No description provided for @createAccount.
  ///
  /// In en, this message translates to:
  /// **'Create Account'**
  String get createAccount;

  /// No description provided for @registering.
  ///
  /// In en, this message translates to:
  /// **'Registering...'**
  String get registering;

  /// No description provided for @loggingOut.
  ///
  /// In en, this message translates to:
  /// **'Logging out...'**
  String get loggingOut;

  /// No description provided for @loginSuccessful.
  ///
  /// In en, this message translates to:
  /// **'Login successful!'**
  String get loginSuccessful;

  /// No description provided for @googleSignInSuccessful.
  ///
  /// In en, this message translates to:
  /// **'Google sign-in successful!'**
  String get googleSignInSuccessful;

  /// No description provided for @googleSignInCancelled.
  ///
  /// In en, this message translates to:
  /// **'Google sign-in was cancelled.'**
  String get googleSignInCancelled;

  /// No description provided for @facebookSignInSuccessful.
  ///
  /// In en, this message translates to:
  /// **'Facebook sign-in successful!'**
  String get facebookSignInSuccessful;

  /// No description provided for @facebookSignInCancelled.
  ///
  /// In en, this message translates to:
  /// **'Facebook sign-in was cancelled.'**
  String get facebookSignInCancelled;

  /// No description provided for @invalidEmailOrPassword.
  ///
  /// In en, this message translates to:
  /// **'Invalid email or password'**
  String get invalidEmailOrPassword;

  /// No description provided for @userNotFound.
  ///
  /// In en, this message translates to:
  /// **'No account found with this email. Please sign up first.'**
  String get userNotFound;

  /// No description provided for @wrongPassword.
  ///
  /// In en, this message translates to:
  /// **'Incorrect password. Please try again.'**
  String get wrongPassword;

  /// No description provided for @invalidEmail.
  ///
  /// In en, this message translates to:
  /// **'Invalid email address format.'**
  String get invalidEmail;

  /// No description provided for @userDisabled.
  ///
  /// In en, this message translates to:
  /// **'This account has been disabled. Please contact support.'**
  String get userDisabled;

  /// No description provided for @emailAlreadyInUse.
  ///
  /// In en, this message translates to:
  /// **'This email is already registered. Please login instead.'**
  String get emailAlreadyInUse;

  /// No description provided for @weakPassword.
  ///
  /// In en, this message translates to:
  /// **'Password is too weak. Please use a stronger password.'**
  String get weakPassword;

  /// No description provided for @operationNotAllowed.
  ///
  /// In en, this message translates to:
  /// **'Operation is currently disabled. Please contact support.'**
  String get operationNotAllowed;

  /// No description provided for @tooManyRequests.
  ///
  /// In en, this message translates to:
  /// **'Too many failed attempts. Please try again later.'**
  String get tooManyRequests;

  /// No description provided for @invalidCredential.
  ///
  /// In en, this message translates to:
  /// **'Invalid email or password. Please check your credentials.'**
  String get invalidCredential;

  /// No description provided for @networkError.
  ///
  /// In en, this message translates to:
  /// **'Network error. Please check your internet connection.'**
  String get networkError;

  /// No description provided for @accountExistsWithDifferentCredential.
  ///
  /// In en, this message translates to:
  /// **'An account already exists with a different sign-in method.'**
  String get accountExistsWithDifferentCredential;

  /// No description provided for @googleCredentialError.
  ///
  /// In en, this message translates to:
  /// **'Invalid Google credentials. Please try again.'**
  String get googleCredentialError;

  /// No description provided for @googleSignInNotEnabled.
  ///
  /// In en, this message translates to:
  /// **'Google sign-in is not enabled. Please contact support.'**
  String get googleSignInNotEnabled;

  /// No description provided for @facebookCredentialError.
  ///
  /// In en, this message translates to:
  /// **'Invalid Facebook credentials. Please try again.'**
  String get facebookCredentialError;

  /// No description provided for @facebookSignInNotEnabled.
  ///
  /// In en, this message translates to:
  /// **'Facebook sign-in is not enabled. Please contact support.'**
  String get facebookSignInNotEnabled;

  /// No description provided for @googleSignInError.
  ///
  /// In en, this message translates to:
  /// **'Google sign-in failed. Please try again.'**
  String get googleSignInError;

  /// No description provided for @facebookSignInError.
  ///
  /// In en, this message translates to:
  /// **'Facebook sign-in failed. Please try again.'**
  String get facebookSignInError;

  /// No description provided for @loginFailed.
  ///
  /// In en, this message translates to:
  /// **'Login failed. Please try again.'**
  String get loginFailed;

  /// No description provided for @registrationFailed.
  ///
  /// In en, this message translates to:
  /// **'Registration failed. Please try again.'**
  String get registrationFailed;

  /// No description provided for @unknownError.
  ///
  /// In en, this message translates to:
  /// **'An unexpected error occurred'**
  String get unknownError;

  /// No description provided for @logoutFailed.
  ///
  /// In en, this message translates to:
  /// **'Logout failed'**
  String get logoutFailed;

  /// No description provided for @passwordsDoNotMatch.
  ///
  /// In en, this message translates to:
  /// **'Passwords do not match'**
  String get passwordsDoNotMatch;

  /// No description provided for @pleaseAgreeToTerms.
  ///
  /// In en, this message translates to:
  /// **'Please agree to the Terms & Conditions'**
  String get pleaseAgreeToTerms;

  /// No description provided for @registrationSuccessful.
  ///
  /// In en, this message translates to:
  /// **'Account created successfully! Please log in.'**
  String get registrationSuccessful;

  /// No description provided for @welcomeToMindcare.
  ///
  /// In en, this message translates to:
  /// **'Welcome to MindCare!'**
  String get welcomeToMindcare;

  /// No description provided for @discardChanges.
  ///
  /// In en, this message translates to:
  /// **'Discard Changes?'**
  String get discardChanges;

  /// No description provided for @unsavedChangesMessage.
  ///
  /// In en, this message translates to:
  /// **'You have unsaved changes. Are you sure you want to go back?'**
  String get unsavedChangesMessage;

  /// No description provided for @discard.
  ///
  /// In en, this message translates to:
  /// **'Discard'**
  String get discard;

  /// No description provided for @welcomeToMindCare.
  ///
  /// In en, this message translates to:
  /// **'Welcome to MindCare'**
  String get welcomeToMindCare;

  /// No description provided for @yourMentalHealthJourney.
  ///
  /// In en, this message translates to:
  /// **'Your mental health journey starts here'**
  String get yourMentalHealthJourney;

  /// No description provided for @connectWithProfessionals.
  ///
  /// In en, this message translates to:
  /// **'Connect with Certified Professionals'**
  String get connectWithProfessionals;

  /// No description provided for @scheduleOnlineMeetings.
  ///
  /// In en, this message translates to:
  /// **'Schedule online meetings with our specialists anytime'**
  String get scheduleOnlineMeetings;

  /// No description provided for @trackYourProgress.
  ///
  /// In en, this message translates to:
  /// **'Track Your Progress'**
  String get trackYourProgress;

  /// No description provided for @monitorYourGrowth.
  ///
  /// In en, this message translates to:
  /// **'Monitor your growth and mental wellness journey with us'**
  String get monitorYourGrowth;

  /// No description provided for @hello.
  ///
  /// In en, this message translates to:
  /// **'Hello'**
  String get hello;

  /// No description provided for @goodMorning.
  ///
  /// In en, this message translates to:
  /// **'Good Morning'**
  String get goodMorning;

  /// No description provided for @goodAfternoon.
  ///
  /// In en, this message translates to:
  /// **'Good Afternoon'**
  String get goodAfternoon;

  /// No description provided for @goodEvening.
  ///
  /// In en, this message translates to:
  /// **'Good Evening'**
  String get goodEvening;

  /// No description provided for @goodNight.
  ///
  /// In en, this message translates to:
  /// **'Good Night'**
  String get goodNight;

  /// No description provided for @helloGoodMorning.
  ///
  /// In en, this message translates to:
  /// **'Hello, Good Morning'**
  String get helloGoodMorning;

  /// No description provided for @helloGoodAfternoon.
  ///
  /// In en, this message translates to:
  /// **'Hello, Good Afternoon'**
  String get helloGoodAfternoon;

  /// No description provided for @helloGoodEvening.
  ///
  /// In en, this message translates to:
  /// **'Hello, Good Evening'**
  String get helloGoodEvening;

  /// No description provided for @helloGoodNight.
  ///
  /// In en, this message translates to:
  /// **'Hello, Good Night'**
  String get helloGoodNight;

  /// No description provided for @morningReflection.
  ///
  /// In en, this message translates to:
  /// **'Morning Reflection'**
  String get morningReflection;

  /// No description provided for @afternoonReflection.
  ///
  /// In en, this message translates to:
  /// **'Afternoon Reflection'**
  String get afternoonReflection;

  /// No description provided for @eveningReflection.
  ///
  /// In en, this message translates to:
  /// **'Evening Reflection'**
  String get eveningReflection;

  /// No description provided for @nightReflection.
  ///
  /// In en, this message translates to:
  /// **'Night Reflection'**
  String get nightReflection;

  /// No description provided for @mood.
  ///
  /// In en, this message translates to:
  /// **'Mood'**
  String get mood;

  /// No description provided for @moodImproving.
  ///
  /// In en, this message translates to:
  /// **'Improving'**
  String get moodImproving;

  /// No description provided for @moodDropping.
  ///
  /// In en, this message translates to:
  /// **'Dropping'**
  String get moodDropping;

  /// No description provided for @moodStable.
  ///
  /// In en, this message translates to:
  /// **'Stable'**
  String get moodStable;

  /// No description provided for @dailyInspiration.
  ///
  /// In en, this message translates to:
  /// **'Daily Inspiration'**
  String get dailyInspiration;

  /// No description provided for @ratingGuide.
  ///
  /// In en, this message translates to:
  /// **'Rating Guide'**
  String get ratingGuide;

  /// No description provided for @howAreYouFeeling.
  ///
  /// In en, this message translates to:
  /// **'How are you feeling today?'**
  String get howAreYouFeeling;

  /// No description provided for @selectYourMood.
  ///
  /// In en, this message translates to:
  /// **'Select your mood'**
  String get selectYourMood;

  /// No description provided for @confirmMood.
  ///
  /// In en, this message translates to:
  /// **'Confirm Mood'**
  String get confirmMood;

  /// No description provided for @rateYourMoodToday.
  ///
  /// In en, this message translates to:
  /// **'Rate your overall mood today'**
  String get rateYourMoodToday;

  /// No description provided for @tapEmojiToSetMood.
  ///
  /// In en, this message translates to:
  /// **'Tap an emoji to set your mood'**
  String get tapEmojiToSetMood;

  /// No description provided for @todayMoodPrefix.
  ///
  /// In en, this message translates to:
  /// **'Today:'**
  String get todayMoodPrefix;

  /// No description provided for @veryLow.
  ///
  /// In en, this message translates to:
  /// **'Very Low'**
  String get veryLow;

  /// No description provided for @low.
  ///
  /// In en, this message translates to:
  /// **'Low'**
  String get low;

  /// No description provided for @neutral.
  ///
  /// In en, this message translates to:
  /// **'Neutral'**
  String get neutral;

  /// No description provided for @good.
  ///
  /// In en, this message translates to:
  /// **'Good'**
  String get good;

  /// No description provided for @excellent.
  ///
  /// In en, this message translates to:
  /// **'Excellent'**
  String get excellent;

  /// No description provided for @moodRatingScale.
  ///
  /// In en, this message translates to:
  /// **'🎭 Mood Rating Scale'**
  String get moodRatingScale;

  /// No description provided for @veryLowDesc.
  ///
  /// In en, this message translates to:
  /// **'Feeling very down, sad, or hopeless'**
  String get veryLowDesc;

  /// No description provided for @lowDesc.
  ///
  /// In en, this message translates to:
  /// **'Feeling somewhat down or unmotivated'**
  String get lowDesc;

  /// No description provided for @neutralDesc.
  ///
  /// In en, this message translates to:
  /// **'Feeling okay, neither good nor bad'**
  String get neutralDesc;

  /// No description provided for @goodDesc.
  ///
  /// In en, this message translates to:
  /// **'Feeling positive and content'**
  String get goodDesc;

  /// No description provided for @excellentDesc.
  ///
  /// In en, this message translates to:
  /// **'Feeling great, happy, and energized'**
  String get excellentDesc;

  /// No description provided for @dailyCheckInScale.
  ///
  /// In en, this message translates to:
  /// **'📋 Daily Check-In Scale'**
  String get dailyCheckInScale;

  /// No description provided for @forStressQuestions.
  ///
  /// In en, this message translates to:
  /// **'For Stress Questions:'**
  String get forStressQuestions;

  /// No description provided for @notStressedAtAll.
  ///
  /// In en, this message translates to:
  /// **'1 - Not stressed at all'**
  String get notStressedAtAll;

  /// No description provided for @slightlyStressed.
  ///
  /// In en, this message translates to:
  /// **'2 - Slightly stressed'**
  String get slightlyStressed;

  /// No description provided for @moderatelyStressed.
  ///
  /// In en, this message translates to:
  /// **'3 - Moderately stressed'**
  String get moderatelyStressed;

  /// No description provided for @veryStressed.
  ///
  /// In en, this message translates to:
  /// **'4 - Very stressed'**
  String get veryStressed;

  /// No description provided for @extremelyStressed.
  ///
  /// In en, this message translates to:
  /// **'5 - Extremely stressed'**
  String get extremelyStressed;

  /// No description provided for @forAnxietyQuestions.
  ///
  /// In en, this message translates to:
  /// **'For Anxiety Questions:'**
  String get forAnxietyQuestions;

  /// No description provided for @notAnxiousAtAll.
  ///
  /// In en, this message translates to:
  /// **'1 - Not anxious at all'**
  String get notAnxiousAtAll;

  /// No description provided for @slightlyAnxious.
  ///
  /// In en, this message translates to:
  /// **'2 - Slightly anxious'**
  String get slightlyAnxious;

  /// No description provided for @moderatelyAnxious.
  ///
  /// In en, this message translates to:
  /// **'3 - Moderately anxious'**
  String get moderatelyAnxious;

  /// No description provided for @veryAnxious.
  ///
  /// In en, this message translates to:
  /// **'4 - Very anxious'**
  String get veryAnxious;

  /// No description provided for @extremelyAnxious.
  ///
  /// In en, this message translates to:
  /// **'5 - Extremely anxious'**
  String get extremelyAnxious;

  /// No description provided for @forLonelinessQuestions.
  ///
  /// In en, this message translates to:
  /// **'For Loneliness Questions:'**
  String get forLonelinessQuestions;

  /// No description provided for @neverFeelLonely.
  ///
  /// In en, this message translates to:
  /// **'1 - Never feel lonely'**
  String get neverFeelLonely;

  /// No description provided for @rarelyFeelLonely.
  ///
  /// In en, this message translates to:
  /// **'2 - Rarely feel lonely'**
  String get rarelyFeelLonely;

  /// No description provided for @sometimesFeelLonely.
  ///
  /// In en, this message translates to:
  /// **'3 - Sometimes feel lonely'**
  String get sometimesFeelLonely;

  /// No description provided for @oftenFeelLonely.
  ///
  /// In en, this message translates to:
  /// **'4 - Often feel lonely'**
  String get oftenFeelLonely;

  /// No description provided for @alwaysFeelLonely.
  ///
  /// In en, this message translates to:
  /// **'5 - Always feel lonely'**
  String get alwaysFeelLonely;

  /// No description provided for @quickTips.
  ///
  /// In en, this message translates to:
  /// **'Quick Tips'**
  String get quickTips;

  /// No description provided for @beHonestWithResponses.
  ///
  /// In en, this message translates to:
  /// **'Be honest with your responses'**
  String get beHonestWithResponses;

  /// No description provided for @noRightOrWrong.
  ///
  /// In en, this message translates to:
  /// **'There are no right or wrong answers'**
  String get noRightOrWrong;

  /// No description provided for @thinkAboutToday.
  ///
  /// In en, this message translates to:
  /// **'Think about how you felt today'**
  String get thinkAboutToday;

  /// No description provided for @helpPersonalizeSupport.
  ///
  /// In en, this message translates to:
  /// **'Your responses help us personalize support'**
  String get helpPersonalizeSupport;

  /// No description provided for @gotIt.
  ///
  /// In en, this message translates to:
  /// **'Got it!'**
  String get gotIt;

  /// No description provided for @yourMoodForToday.
  ///
  /// In en, this message translates to:
  /// **'Your mood for today'**
  String get yourMoodForToday;

  /// No description provided for @moodSaved.
  ///
  /// In en, this message translates to:
  /// **'Mood saved successfully!'**
  String get moodSaved;

  /// No description provided for @moodSaveError.
  ///
  /// In en, this message translates to:
  /// **'Failed to save mood'**
  String get moodSaveError;

  /// No description provided for @nextCheckIn.
  ///
  /// In en, this message translates to:
  /// **'Write in your Journal'**
  String get nextCheckIn;

  /// No description provided for @completeToChatMindCare.
  ///
  /// In en, this message translates to:
  /// **'Complete it to chat with MindCare'**
  String get completeToChatMindCare;

  /// No description provided for @viewWeeklyTrend.
  ///
  /// In en, this message translates to:
  /// **'View Weekly Trend'**
  String get viewWeeklyTrend;

  /// No description provided for @hideWeeklyTrend.
  ///
  /// In en, this message translates to:
  /// **'Hide Weekly Trend'**
  String get hideWeeklyTrend;

  /// No description provided for @weeklyMoodTrend.
  ///
  /// In en, this message translates to:
  /// **'Weekly Mood Trend'**
  String get weeklyMoodTrend;

  /// No description provided for @avgMood.
  ///
  /// In en, this message translates to:
  /// **'Avg Mood'**
  String get avgMood;

  /// No description provided for @quickDailyCheckIn.
  ///
  /// In en, this message translates to:
  /// **'Quick Daily Check-In'**
  String get quickDailyCheckIn;

  /// No description provided for @todaysFocus.
  ///
  /// In en, this message translates to:
  /// **'Today\'s focus: Stress, Anxiety & Loneliness'**
  String get todaysFocus;

  /// No description provided for @completedTodayCheckIn.
  ///
  /// In en, this message translates to:
  /// **'Completed today\'s check-in'**
  String get completedTodayCheckIn;

  /// No description provided for @questions.
  ///
  /// In en, this message translates to:
  /// **'questions'**
  String get questions;

  /// No description provided for @start.
  ///
  /// In en, this message translates to:
  /// **'Start'**
  String get start;

  /// No description provided for @review.
  ///
  /// In en, this message translates to:
  /// **'Review'**
  String get review;

  /// No description provided for @checking.
  ///
  /// In en, this message translates to:
  /// **'Checking...'**
  String get checking;

  /// No description provided for @checkInComplete.
  ///
  /// In en, this message translates to:
  /// **'Check-In Complete!'**
  String get checkInComplete;

  /// No description provided for @checkInThankYou.
  ///
  /// In en, this message translates to:
  /// **'Thank you for completing today\'s check-in. Your responses have been recorded.'**
  String get checkInThankYou;

  /// No description provided for @talkToMindCare.
  ///
  /// In en, this message translates to:
  /// **'Talk to MindCare'**
  String get talkToMindCare;

  /// No description provided for @aiCompanionReady.
  ///
  /// In en, this message translates to:
  /// **'Your AI companion is ready to help.'**
  String get aiCompanionReady;

  /// No description provided for @quickWellness.
  ///
  /// In en, this message translates to:
  /// **'Quick Wellness'**
  String get quickWellness;

  /// No description provided for @affirmations.
  ///
  /// In en, this message translates to:
  /// **'Affirmations'**
  String get affirmations;

  /// No description provided for @quickReset.
  ///
  /// In en, this message translates to:
  /// **'Quick Reset'**
  String get quickReset;

  /// No description provided for @dailyReflection.
  ///
  /// In en, this message translates to:
  /// **'Daily Reflection'**
  String get dailyReflection;

  /// No description provided for @writeDownThoughts.
  ///
  /// In en, this message translates to:
  /// **'Write down your thoughts...'**
  String get writeDownThoughts;

  /// No description provided for @writeEntry.
  ///
  /// In en, this message translates to:
  /// **'Write Entry'**
  String get writeEntry;

  /// No description provided for @personalizedInsight.
  ///
  /// In en, this message translates to:
  /// **'Personalized Insight'**
  String get personalizedInsight;

  /// No description provided for @stressIncreased.
  ///
  /// In en, this message translates to:
  /// **'Your stress level has increased this week. Try a short breathing exercise to reset.'**
  String get stressIncreased;

  /// No description provided for @sleepingLess.
  ///
  /// In en, this message translates to:
  /// **'You\'ve been sleeping less than usual. Consider winding down earlier tonight.'**
  String get sleepingLess;

  /// No description provided for @exploreResources.
  ///
  /// In en, this message translates to:
  /// **'Explore Resources'**
  String get exploreResources;

  /// No description provided for @startExercise.
  ///
  /// In en, this message translates to:
  /// **'Start Exercise'**
  String get startExercise;

  /// No description provided for @dailyCheckIn.
  ///
  /// In en, this message translates to:
  /// **'Daily Check-In'**
  String get dailyCheckIn;

  /// No description provided for @pleaseAnswer.
  ///
  /// In en, this message translates to:
  /// **'Please answer before continuing'**
  String get pleaseAnswer;

  /// No description provided for @canNowJournal.
  ///
  /// In en, this message translates to:
  /// **'You can now journal or start a conversation.'**
  String get canNowJournal;

  /// No description provided for @categoryStress.
  ///
  /// In en, this message translates to:
  /// **'Stress'**
  String get categoryStress;

  /// No description provided for @categoryAnxiety.
  ///
  /// In en, this message translates to:
  /// **'Anxiety'**
  String get categoryAnxiety;

  /// No description provided for @categoryLoneliness.
  ///
  /// In en, this message translates to:
  /// **'Loneliness'**
  String get categoryLoneliness;

  /// No description provided for @totalAnswered.
  ///
  /// In en, this message translates to:
  /// **'total'**
  String get totalAnswered;

  /// No description provided for @previous.
  ///
  /// In en, this message translates to:
  /// **'Previous'**
  String get previous;

  /// No description provided for @next.
  ///
  /// In en, this message translates to:
  /// **'Next'**
  String get next;

  /// No description provided for @submit.
  ///
  /// In en, this message translates to:
  /// **'Submit'**
  String get submit;

  /// No description provided for @notAtAll.
  ///
  /// In en, this message translates to:
  /// **'Not at all'**
  String get notAtAll;

  /// No description provided for @extremely.
  ///
  /// In en, this message translates to:
  /// **'Extremely'**
  String get extremely;

  /// No description provided for @ofLabel.
  ///
  /// In en, this message translates to:
  /// **'of'**
  String get ofLabel;

  /// No description provided for @stressQ1.
  ///
  /// In en, this message translates to:
  /// **'How stressed have you felt today on a scale of 1-5?'**
  String get stressQ1;

  /// No description provided for @stressQ2.
  ///
  /// In en, this message translates to:
  /// **'Did you feel overwhelmed by your responsibilities?'**
  String get stressQ2;

  /// No description provided for @stressQ3.
  ///
  /// In en, this message translates to:
  /// **'Were you able to manage your stress effectively?'**
  String get stressQ3;

  /// No description provided for @stressQ4.
  ///
  /// In en, this message translates to:
  /// **'Did stress affect your daily activities?'**
  String get stressQ4;

  /// No description provided for @stressQ5.
  ///
  /// In en, this message translates to:
  /// **'How often did you feel tensed or on edge?'**
  String get stressQ5;

  /// No description provided for @stressQ6.
  ///
  /// In en, this message translates to:
  /// **'Did you experience physical symptoms of stress?'**
  String get stressQ6;

  /// No description provided for @anxietyQ1.
  ///
  /// In en, this message translates to:
  /// **'Were you able to focus on tasks without feeling restless?'**
  String get anxietyQ1;

  /// No description provided for @anxietyQ2.
  ///
  /// In en, this message translates to:
  /// **'Did you feel nervous or anxious today?'**
  String get anxietyQ2;

  /// No description provided for @anxietyQ3.
  ///
  /// In en, this message translates to:
  /// **'How often did you worry about things?'**
  String get anxietyQ3;

  /// No description provided for @anxietyQ4.
  ///
  /// In en, this message translates to:
  /// **'Did anxiety interfere with your sleep?'**
  String get anxietyQ4;

  /// No description provided for @anxietyQ5.
  ///
  /// In en, this message translates to:
  /// **'Were you able to relax when needed?'**
  String get anxietyQ5;

  /// No description provided for @anxietyQ6.
  ///
  /// In en, this message translates to:
  /// **'Did you experience panic or fear?'**
  String get anxietyQ6;

  /// No description provided for @lonelinessQ1.
  ///
  /// In en, this message translates to:
  /// **'Did you feel lonely or isolated today?'**
  String get lonelinessQ1;

  /// No description provided for @lonelinessQ2.
  ///
  /// In en, this message translates to:
  /// **'How connected did you feel to others?'**
  String get lonelinessQ2;

  /// No description provided for @lonelinessQ3.
  ///
  /// In en, this message translates to:
  /// **'Did you have meaningful social interactions?'**
  String get lonelinessQ3;

  /// No description provided for @lonelinessQ4.
  ///
  /// In en, this message translates to:
  /// **'Were you satisfied with your relationships?'**
  String get lonelinessQ4;

  /// No description provided for @lonelinessQ5.
  ///
  /// In en, this message translates to:
  /// **'Did you feel supported by people around you?'**
  String get lonelinessQ5;

  /// No description provided for @lonelinessQ6.
  ///
  /// In en, this message translates to:
  /// **'How often did you feel left out?'**
  String get lonelinessQ6;

  /// No description provided for @motivationMorning.
  ///
  /// In en, this message translates to:
  /// **'Start your day with a calm mind.'**
  String get motivationMorning;

  /// No description provided for @motivationAfternoon.
  ///
  /// In en, this message translates to:
  /// **'Keep going. You are doing better than you think.'**
  String get motivationAfternoon;

  /// No description provided for @motivationEvening.
  ///
  /// In en, this message translates to:
  /// **'Every sunset is an opportunity to reset.'**
  String get motivationEvening;

  /// No description provided for @motivationNight.
  ///
  /// In en, this message translates to:
  /// **'Slow down, breathe, and give yourself rest.'**
  String get motivationNight;

  /// No description provided for @user.
  ///
  /// In en, this message translates to:
  /// **'User'**
  String get user;

  /// No description provided for @confirmLogoutTitle.
  ///
  /// In en, this message translates to:
  /// **'Confirm Logout'**
  String get confirmLogoutTitle;

  /// No description provided for @journalEntry.
  ///
  /// In en, this message translates to:
  /// **'Journal Entry'**
  String get journalEntry;

  /// No description provided for @captureThoughts.
  ///
  /// In en, this message translates to:
  /// **'Capture your thoughts and emotions'**
  String get captureThoughts;

  /// No description provided for @yourTracking.
  ///
  /// In en, this message translates to:
  /// **'YOUR TRACKING'**
  String get yourTracking;

  /// No description provided for @customize.
  ///
  /// In en, this message translates to:
  /// **'Customize'**
  String get customize;

  /// No description provided for @noWidgetsActive.
  ///
  /// In en, this message translates to:
  /// **'No widgets active. Add some.'**
  String get noWidgetsActive;

  /// No description provided for @addSome.
  ///
  /// In en, this message translates to:
  /// **'Add some'**
  String get addSome;

  /// No description provided for @medium.
  ///
  /// In en, this message translates to:
  /// **'Medium'**
  String get medium;

  /// No description provided for @high.
  ///
  /// In en, this message translates to:
  /// **'High'**
  String get high;

  /// No description provided for @confirm.
  ///
  /// In en, this message translates to:
  /// **'Confirm'**
  String get confirm;

  /// No description provided for @today.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get today;

  /// No description provided for @searchVideos.
  ///
  /// In en, this message translates to:
  /// **'Search videos...'**
  String get searchVideos;

  /// No description provided for @loading.
  ///
  /// In en, this message translates to:
  /// **'Loading...'**
  String get loading;

  /// No description provided for @duration.
  ///
  /// In en, this message translates to:
  /// **'Duration'**
  String get duration;

  /// No description provided for @watchNow.
  ///
  /// In en, this message translates to:
  /// **'Watch Now'**
  String get watchNow;

  /// No description provided for @errorLoadingVideos.
  ///
  /// In en, this message translates to:
  /// **'Error loading videos'**
  String get errorLoadingVideos;

  /// No description provided for @tapToRetry.
  ///
  /// In en, this message translates to:
  /// **'Tap to retry'**
  String get tapToRetry;

  /// No description provided for @myProgress.
  ///
  /// In en, this message translates to:
  /// **'My Progress'**
  String get myProgress;

  /// No description provided for @totalWatched.
  ///
  /// In en, this message translates to:
  /// **'Total Watched'**
  String get totalWatched;

  /// No description provided for @avgCompletionRate.
  ///
  /// In en, this message translates to:
  /// **'Avg Completion Rate'**
  String get avgCompletionRate;

  /// No description provided for @recentActivity.
  ///
  /// In en, this message translates to:
  /// **'Recent Activity'**
  String get recentActivity;

  /// No description provided for @categoryBreakdown.
  ///
  /// In en, this message translates to:
  /// **'Category Breakdown'**
  String get categoryBreakdown;

  /// No description provided for @lessStress.
  ///
  /// In en, this message translates to:
  /// **'Less Stress'**
  String get lessStress;

  /// No description provided for @morePositivity.
  ///
  /// In en, this message translates to:
  /// **'More Positivity'**
  String get morePositivity;

  /// No description provided for @betterFocus.
  ///
  /// In en, this message translates to:
  /// **'Better Focus'**
  String get betterFocus;

  /// No description provided for @betterSleep.
  ///
  /// In en, this message translates to:
  /// **'Better Sleep'**
  String get betterSleep;

  /// No description provided for @designYourDay.
  ///
  /// In en, this message translates to:
  /// **'Design your day'**
  String get designYourDay;

  /// No description provided for @cbtCycle.
  ///
  /// In en, this message translates to:
  /// **'CBT cycle'**
  String get cbtCycle;

  /// No description provided for @detachMindfully.
  ///
  /// In en, this message translates to:
  /// **'Detach mindfully'**
  String get detachMindfully;

  /// No description provided for @groundAndReset.
  ///
  /// In en, this message translates to:
  /// **'Ground and reset'**
  String get groundAndReset;

  /// No description provided for @forYourDay.
  ///
  /// In en, this message translates to:
  /// **'For your day'**
  String get forYourDay;

  /// No description provided for @yourCounselor.
  ///
  /// In en, this message translates to:
  /// **'Your counselor'**
  String get yourCounselor;

  /// No description provided for @latestConfirmedCounselor.
  ///
  /// In en, this message translates to:
  /// **'Latest confirmed counselor'**
  String get latestConfirmedCounselor;

  /// No description provided for @recommendedTools.
  ///
  /// In en, this message translates to:
  /// **'Recommended tools'**
  String get recommendedTools;

  /// No description provided for @basedOnOnboardingPreferences.
  ///
  /// In en, this message translates to:
  /// **'Based on your onboarding preferences'**
  String get basedOnOnboardingPreferences;

  /// No description provided for @guidedAudio.
  ///
  /// In en, this message translates to:
  /// **'Guided audio'**
  String get guidedAudio;

  /// No description provided for @calmingVoiceSupport.
  ///
  /// In en, this message translates to:
  /// **'Calming voice support'**
  String get calmingVoiceSupport;

  /// No description provided for @shortWalks.
  ///
  /// In en, this message translates to:
  /// **'Short walks'**
  String get shortWalks;

  /// No description provided for @refreshBodyAndMind.
  ///
  /// In en, this message translates to:
  /// **'Refresh body and mind'**
  String get refreshBodyAndMind;

  /// No description provided for @journalingTool.
  ///
  /// In en, this message translates to:
  /// **'Journaling'**
  String get journalingTool;

  /// No description provided for @captureYourThoughts.
  ///
  /// In en, this message translates to:
  /// **'Capture your thoughts'**
  String get captureYourThoughts;

  /// No description provided for @guidedVideosTool.
  ///
  /// In en, this message translates to:
  /// **'Guided videos'**
  String get guidedVideosTool;

  /// No description provided for @watchFocusedWellnessVideos.
  ///
  /// In en, this message translates to:
  /// **'Watch focused wellness videos'**
  String get watchFocusedWellnessVideos;

  /// No description provided for @slowAndSteadyBreathing.
  ///
  /// In en, this message translates to:
  /// **'Slow and steady breathing'**
  String get slowAndSteadyBreathing;

  /// No description provided for @buildCalmAndFocus.
  ///
  /// In en, this message translates to:
  /// **'Build calm and focus'**
  String get buildCalmAndFocus;

  /// No description provided for @relaxWithSoothingSounds.
  ///
  /// In en, this message translates to:
  /// **'Relax with soothing sounds'**
  String get relaxWithSoothingSounds;

  /// No description provided for @creativeActivities.
  ///
  /// In en, this message translates to:
  /// **'Creative activities'**
  String get creativeActivities;

  /// No description provided for @expressYourselfCreatively.
  ///
  /// In en, this message translates to:
  /// **'Express yourself creatively'**
  String get expressYourselfCreatively;

  /// No description provided for @talkToCounselor.
  ///
  /// In en, this message translates to:
  /// **'Talk to counselor'**
  String get talkToCounselor;

  /// No description provided for @professionalSupport.
  ///
  /// In en, this message translates to:
  /// **'Professional support'**
  String get professionalSupport;

  /// No description provided for @wellbeingCheck.
  ///
  /// In en, this message translates to:
  /// **'Wellbeing check'**
  String get wellbeingCheck;

  /// No description provided for @understandYourWellbeing.
  ///
  /// In en, this message translates to:
  /// **'Understand your wellbeing'**
  String get understandYourWellbeing;

  /// No description provided for @wellbeingCheckDescription.
  ///
  /// In en, this message translates to:
  /// **'Answer a few quick questions to understand how you are doing today.'**
  String get wellbeingCheckDescription;

  /// No description provided for @startWellbeingCheck.
  ///
  /// In en, this message translates to:
  /// **'Start wellbeing check'**
  String get startWellbeingCheck;

  /// No description provided for @tapTrackerCardToLog.
  ///
  /// In en, this message translates to:
  /// **'Tap a tracker card to log today\'s value'**
  String get tapTrackerCardToLog;

  /// No description provided for @log.
  ///
  /// In en, this message translates to:
  /// **'Log'**
  String get log;

  /// No description provided for @thisWeek.
  ///
  /// In en, this message translates to:
  /// **'This week'**
  String get thisWeek;

  /// No description provided for @quickJournalPrompt.
  ///
  /// In en, this message translates to:
  /// **'Write one line about your day'**
  String get quickJournalPrompt;

  /// No description provided for @friend.
  ///
  /// In en, this message translates to:
  /// **'Friend'**
  String get friend;

  /// No description provided for @crisisHelp.
  ///
  /// In en, this message translates to:
  /// **'Crisis Help'**
  String get crisisHelp;

  /// No description provided for @nationalMentalHealthHelpline.
  ///
  /// In en, this message translates to:
  /// **'National Mental Health Helpline'**
  String get nationalMentalHealthHelpline;

  /// No description provided for @cccMentalHealthHelpline.
  ///
  /// In en, this message translates to:
  /// **'CCC Mental Health Helpline'**
  String get cccMentalHealthHelpline;

  /// No description provided for @youAreNotAloneReachOut.
  ///
  /// In en, this message translates to:
  /// **'You are not alone. Reach out now if you need immediate support.'**
  String get youAreNotAloneReachOut;

  /// No description provided for @imOkay.
  ///
  /// In en, this message translates to:
  /// **'I\'m okay'**
  String get imOkay;

  /// No description provided for @notifications.
  ///
  /// In en, this message translates to:
  /// **'Notifications'**
  String get notifications;

  /// No description provided for @markAllRead.
  ///
  /// In en, this message translates to:
  /// **'Mark all read'**
  String get markAllRead;

  /// No description provided for @noNotificationsToday.
  ///
  /// In en, this message translates to:
  /// **'No notifications today'**
  String get noNotificationsToday;

  /// No description provided for @newRemindersAppearHere.
  ///
  /// In en, this message translates to:
  /// **'New reminders will appear here'**
  String get newRemindersAppearHere;

  /// No description provided for @justNow.
  ///
  /// In en, this message translates to:
  /// **'Just now'**
  String get justNow;

  /// No description provided for @minutesAgoShort.
  ///
  /// In en, this message translates to:
  /// **'m ago'**
  String get minutesAgoShort;

  /// No description provided for @hoursAgoShort.
  ///
  /// In en, this message translates to:
  /// **'h ago'**
  String get hoursAgoShort;

  /// No description provided for @daysAgoShort.
  ///
  /// In en, this message translates to:
  /// **'d ago'**
  String get daysAgoShort;

  /// No description provided for @notificationMorningGreetingTitle.
  ///
  /// In en, this message translates to:
  /// **'Good morning'**
  String get notificationMorningGreetingTitle;

  /// No description provided for @notificationMorningGreetingBody.
  ///
  /// In en, this message translates to:
  /// **'Take a calm breath and begin your day with intention.'**
  String get notificationMorningGreetingBody;

  /// No description provided for @notificationAfternoonCheckinTitle.
  ///
  /// In en, this message translates to:
  /// **'Afternoon check-in'**
  String get notificationAfternoonCheckinTitle;

  /// No description provided for @notificationAfternoonCheckinBody.
  ///
  /// In en, this message translates to:
  /// **'Pause for a moment and notice how you feel right now.'**
  String get notificationAfternoonCheckinBody;

  /// No description provided for @notificationMoodReminderTitle.
  ///
  /// In en, this message translates to:
  /// **'Mood reminder'**
  String get notificationMoodReminderTitle;

  /// No description provided for @notificationMoodReminderBody.
  ///
  /// In en, this message translates to:
  /// **'Log your mood to keep your progress up to date.'**
  String get notificationMoodReminderBody;

  /// No description provided for @notificationJournalReminderTitle.
  ///
  /// In en, this message translates to:
  /// **'Journal reminder'**
  String get notificationJournalReminderTitle;

  /// No description provided for @notificationJournalReminderBody.
  ///
  /// In en, this message translates to:
  /// **'Write a quick note about your thoughts today.'**
  String get notificationJournalReminderBody;

  /// No description provided for @notificationGoodnightTitle.
  ///
  /// In en, this message translates to:
  /// **'Good night'**
  String get notificationGoodnightTitle;

  /// No description provided for @notificationGoodnightBody.
  ///
  /// In en, this message translates to:
  /// **'Unwind gently and prepare for restful sleep.'**
  String get notificationGoodnightBody;

  /// No description provided for @notificationMotivationTitle.
  ///
  /// In en, this message translates to:
  /// **'Daily motivation'**
  String get notificationMotivationTitle;

  /// No description provided for @notificationMotivationBody.
  ///
  /// In en, this message translates to:
  /// **'Small steady steps still move you forward.'**
  String get notificationMotivationBody;

  /// No description provided for @notificationWaterReminderTitle.
  ///
  /// In en, this message translates to:
  /// **'Hydration reminder'**
  String get notificationWaterReminderTitle;

  /// No description provided for @notificationWaterReminderBody.
  ///
  /// In en, this message translates to:
  /// **'Drink some water and refresh your body.'**
  String get notificationWaterReminderBody;

  /// No description provided for @notificationExerciseReminderTitle.
  ///
  /// In en, this message translates to:
  /// **'Exercise reminder'**
  String get notificationExerciseReminderTitle;

  /// No description provided for @notificationExerciseReminderBody.
  ///
  /// In en, this message translates to:
  /// **'A short movement break can boost your mood.'**
  String get notificationExerciseReminderBody;

  /// No description provided for @notificationSleepReminderTitle.
  ///
  /// In en, this message translates to:
  /// **'Sleep reminder'**
  String get notificationSleepReminderTitle;

  /// No description provided for @notificationSleepReminderBody.
  ///
  /// In en, this message translates to:
  /// **'Start winding down for better rest tonight.'**
  String get notificationSleepReminderBody;

  /// No description provided for @notificationMeditationReminderTitle.
  ///
  /// In en, this message translates to:
  /// **'Meditation reminder'**
  String get notificationMeditationReminderTitle;

  /// No description provided for @notificationMeditationReminderBody.
  ///
  /// In en, this message translates to:
  /// **'Take a minute to breathe and center yourself.'**
  String get notificationMeditationReminderBody;

  /// No description provided for @notificationBookingReminderTitle.
  ///
  /// In en, this message translates to:
  /// **'Session reminder'**
  String get notificationBookingReminderTitle;

  /// No description provided for @notificationBookingReminderBody.
  ///
  /// In en, this message translates to:
  /// **'You have an upcoming counseling session.'**
  String get notificationBookingReminderBody;

  /// No description provided for @dailyJournalTitle.
  ///
  /// In en, this message translates to:
  /// **'Daily Journal'**
  String get dailyJournalTitle;

  /// No description provided for @dailyJournalPrompt.
  ///
  /// In en, this message translates to:
  /// **'What\'s on your mind today?'**
  String get dailyJournalPrompt;

  /// No description provided for @lastEntryLabel.
  ///
  /// In en, this message translates to:
  /// **'Last entry'**
  String get lastEntryLabel;

  /// No description provided for @counselorBookingTitle.
  ///
  /// In en, this message translates to:
  /// **'Counselor Booking'**
  String get counselorBookingTitle;

  /// No description provided for @bookingSearchHint.
  ///
  /// In en, this message translates to:
  /// **'Search by counselor or specialization...'**
  String get bookingSearchHint;

  /// No description provided for @counselorsFoundLabel.
  ///
  /// In en, this message translates to:
  /// **'counsellor(s) found'**
  String get counselorsFoundLabel;

  /// No description provided for @noCounselorsFound.
  ///
  /// In en, this message translates to:
  /// **'No counsellors found'**
  String get noCounselorsFound;

  /// No description provided for @tryDifferentSearchOrFilter.
  ///
  /// In en, this message translates to:
  /// **'Try a different search or filter'**
  String get tryDifferentSearchOrFilter;

  /// No description provided for @verifiedLabel.
  ///
  /// In en, this message translates to:
  /// **'Verified'**
  String get verifiedLabel;

  /// No description provided for @licenseShortLabel.
  ///
  /// In en, this message translates to:
  /// **'Lic'**
  String get licenseShortLabel;

  /// No description provided for @newLabel.
  ///
  /// In en, this message translates to:
  /// **'New'**
  String get newLabel;

  /// No description provided for @yearsShortLabel.
  ///
  /// In en, this message translates to:
  /// **'yrs'**
  String get yearsShortLabel;

  /// No description provided for @perSessionLabel.
  ///
  /// In en, this message translates to:
  /// **'Per Session'**
  String get perSessionLabel;

  /// No description provided for @bookNow.
  ///
  /// In en, this message translates to:
  /// **'Book Now'**
  String get bookNow;

  /// No description provided for @dayStreakLabel.
  ///
  /// In en, this message translates to:
  /// **'day streak'**
  String get dayStreakLabel;

  /// No description provided for @writeYourEntryTitle.
  ///
  /// In en, this message translates to:
  /// **'Write Your Entry'**
  String get writeYourEntryTitle;

  /// No description provided for @todaysPromptLabel.
  ///
  /// In en, this message translates to:
  /// **'Today\'s prompt'**
  String get todaysPromptLabel;

  /// No description provided for @startWritingThoughtsHint.
  ///
  /// In en, this message translates to:
  /// **'Start writing your thoughts...'**
  String get startWritingThoughtsHint;

  /// No description provided for @emotionAnalysisHint.
  ///
  /// In en, this message translates to:
  /// **'Keep writing - emotion analysis activates after 20 characters'**
  String get emotionAnalysisHint;

  /// No description provided for @charactersLabel.
  ///
  /// In en, this message translates to:
  /// **'characters'**
  String get charactersLabel;

  /// No description provided for @analyzingLabel.
  ///
  /// In en, this message translates to:
  /// **'Analyzing...'**
  String get analyzingLabel;

  /// No description provided for @saveEntry.
  ///
  /// In en, this message translates to:
  /// **'Save Entry'**
  String get saveEntry;

  /// No description provided for @feelingLabel.
  ///
  /// In en, this message translates to:
  /// **'Feeling'**
  String get feelingLabel;

  /// No description provided for @entrySavedTitle.
  ///
  /// In en, this message translates to:
  /// **'Entry Saved!'**
  String get entrySavedTitle;

  /// No description provided for @writingInsightIntro.
  ///
  /// In en, this message translates to:
  /// **'Here\'s what your writing revealed:'**
  String get writingInsightIntro;

  /// No description provided for @sentimentLabel.
  ///
  /// In en, this message translates to:
  /// **'Sentiment'**
  String get sentimentLabel;

  /// No description provided for @detectedEmotionWordsLabel.
  ///
  /// In en, this message translates to:
  /// **'Detected emotion words:'**
  String get detectedEmotionWordsLabel;

  /// No description provided for @searchEntriesHint.
  ///
  /// In en, this message translates to:
  /// **'Search entries...'**
  String get searchEntriesHint;

  /// No description provided for @myJournalTitle.
  ///
  /// In en, this message translates to:
  /// **'My Journal'**
  String get myJournalTitle;

  /// No description provided for @filterByMood.
  ///
  /// In en, this message translates to:
  /// **'Filter by mood'**
  String get filterByMood;

  /// No description provided for @allMoodsLabel.
  ///
  /// In en, this message translates to:
  /// **'All moods'**
  String get allMoodsLabel;

  /// No description provided for @moodLabel.
  ///
  /// In en, this message translates to:
  /// **'Mood'**
  String get moodLabel;

  /// No description provided for @favouritesLabel.
  ///
  /// In en, this message translates to:
  /// **'Favourites'**
  String get favouritesLabel;

  /// No description provided for @newEntryLabel.
  ///
  /// In en, this message translates to:
  /// **'New Entry'**
  String get newEntryLabel;

  /// No description provided for @noEntriesFound.
  ///
  /// In en, this message translates to:
  /// **'No entries found'**
  String get noEntriesFound;

  /// No description provided for @startWritingJourneyPrompt.
  ///
  /// In en, this message translates to:
  /// **'Start writing to track your emotional journey.'**
  String get startWritingJourneyPrompt;

  /// No description provided for @untitledEntry.
  ///
  /// In en, this message translates to:
  /// **'Untitled Entry'**
  String get untitledEntry;

  /// No description provided for @moodOverall.
  ///
  /// In en, this message translates to:
  /// **'Overall'**
  String get moodOverall;

  /// No description provided for @moodOverallProgress.
  ///
  /// In en, this message translates to:
  /// **'Overall progress'**
  String get moodOverallProgress;

  /// No description provided for @entriesLabel.
  ///
  /// In en, this message translates to:
  /// **'Entries'**
  String get entriesLabel;

  /// No description provided for @noDataYet.
  ///
  /// In en, this message translates to:
  /// **'No data yet'**
  String get noDataYet;

  /// No description provided for @profileInfo.
  ///
  /// In en, this message translates to:
  /// **'Profile Info'**
  String get profileInfo;

  /// No description provided for @sessionsLabel.
  ///
  /// In en, this message translates to:
  /// **'Sessions'**
  String get sessionsLabel;

  /// No description provided for @journalStreakLabel.
  ///
  /// In en, this message translates to:
  /// **'Journal Streak'**
  String get journalStreakLabel;

  /// No description provided for @mySessions.
  ///
  /// In en, this message translates to:
  /// **'My Sessions'**
  String get mySessions;

  /// No description provided for @bookNew.
  ///
  /// In en, this message translates to:
  /// **'Book New'**
  String get bookNew;

  /// No description provided for @upcomingTab.
  ///
  /// In en, this message translates to:
  /// **'Upcoming'**
  String get upcomingTab;

  /// No description provided for @cancelledTab.
  ///
  /// In en, this message translates to:
  /// **'Cancelled'**
  String get cancelledTab;

  /// No description provided for @signInToViewSessions.
  ///
  /// In en, this message translates to:
  /// **'Sign in to view sessions'**
  String get signInToViewSessions;

  /// No description provided for @noUpcomingSessions.
  ///
  /// In en, this message translates to:
  /// **'No upcoming sessions'**
  String get noUpcomingSessions;

  /// No description provided for @noCompletedSessionsYet.
  ///
  /// In en, this message translates to:
  /// **'No completed sessions yet'**
  String get noCompletedSessionsYet;

  /// No description provided for @noCancelledSessions.
  ///
  /// In en, this message translates to:
  /// **'No cancelled sessions'**
  String get noCancelledSessions;

  /// No description provided for @bookCounselor.
  ///
  /// In en, this message translates to:
  /// **'Book a Counselor'**
  String get bookCounselor;

  /// No description provided for @sessionNotes.
  ///
  /// In en, this message translates to:
  /// **'Session Notes'**
  String get sessionNotes;

  /// No description provided for @noSessionNotesYet.
  ///
  /// In en, this message translates to:
  /// **'No notes available for this session yet.'**
  String get noSessionNotesYet;

  /// No description provided for @noNoteTextAvailable.
  ///
  /// In en, this message translates to:
  /// **'No note text available'**
  String get noNoteTextAvailable;

  /// No description provided for @couldNotLoadSessionNotes.
  ///
  /// In en, this message translates to:
  /// **'Could not load session notes right now.'**
  String get couldNotLoadSessionNotes;

  /// No description provided for @counselorPhoneUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Counselor phone number is not available yet.'**
  String get counselorPhoneUnavailable;

  /// No description provided for @cancelSessionQuestion.
  ///
  /// In en, this message translates to:
  /// **'Cancel Session?'**
  String get cancelSessionQuestion;

  /// No description provided for @cancelSessionConfirmMessage.
  ///
  /// In en, this message translates to:
  /// **'This will cancel your upcoming booking and free the slot.'**
  String get cancelSessionConfirmMessage;

  /// No description provided for @keepButton.
  ///
  /// In en, this message translates to:
  /// **'Keep'**
  String get keepButton;

  /// No description provided for @cancelSessionButton.
  ///
  /// In en, this message translates to:
  /// **'Cancel Session'**
  String get cancelSessionButton;

  /// No description provided for @sessionCancelled.
  ///
  /// In en, this message translates to:
  /// **'Session cancelled.'**
  String get sessionCancelled;

  /// No description provided for @counsellingProgress.
  ///
  /// In en, this message translates to:
  /// **'Counselling Progress'**
  String get counsellingProgress;

  /// No description provided for @fullReport.
  ///
  /// In en, this message translates to:
  /// **'Full Report'**
  String get fullReport;

  /// No description provided for @totalInvestedInWellbeing.
  ///
  /// In en, this message translates to:
  /// **'Total invested in wellbeing:'**
  String get totalInvestedInWellbeing;

  /// No description provided for @recentSessions.
  ///
  /// In en, this message translates to:
  /// **'Recent Sessions'**
  String get recentSessions;

  /// No description provided for @doneLabel.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get doneLabel;

  /// No description provided for @badgesAchievements.
  ///
  /// In en, this message translates to:
  /// **'Badges & Achievements'**
  String get badgesAchievements;

  /// No description provided for @deleteMyData.
  ///
  /// In en, this message translates to:
  /// **'Delete My Data'**
  String get deleteMyData;

  /// No description provided for @permanentlyRemovesAllData.
  ///
  /// In en, this message translates to:
  /// **'Permanently removes all your data'**
  String get permanentlyRemovesAllData;

  /// No description provided for @supportAndHelp.
  ///
  /// In en, this message translates to:
  /// **'Support & Help'**
  String get supportAndHelp;

  /// No description provided for @confirmLogoutMessage.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to logout?'**
  String get confirmLogoutMessage;

  /// No description provided for @viewNotes.
  ///
  /// In en, this message translates to:
  /// **'View Notes'**
  String get viewNotes;

  /// No description provided for @rateSession.
  ///
  /// In en, this message translates to:
  /// **'Rate Session'**
  String get rateSession;

  /// No description provided for @joinSessionNow.
  ///
  /// In en, this message translates to:
  /// **'Join Session Now'**
  String get joinSessionNow;

  /// No description provided for @joinOpensAt.
  ///
  /// In en, this message translates to:
  /// **'Join opens at'**
  String get joinOpensAt;

  /// No description provided for @navHome.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get navHome;

  /// No description provided for @navChatbot.
  ///
  /// In en, this message translates to:
  /// **'Chatbot'**
  String get navChatbot;

  /// No description provided for @navBooking.
  ///
  /// In en, this message translates to:
  /// **'Booking'**
  String get navBooking;

  /// No description provided for @navResources.
  ///
  /// In en, this message translates to:
  /// **'Resources'**
  String get navResources;

  /// No description provided for @navProfile.
  ///
  /// In en, this message translates to:
  /// **'Profile'**
  String get navProfile;

  /// No description provided for @chatbotHistoryTooltip.
  ///
  /// In en, this message translates to:
  /// **'Chat history'**
  String get chatbotHistoryTooltip;

  /// No description provided for @chatbotSelectToneTooltip.
  ///
  /// In en, this message translates to:
  /// **'Select tone'**
  String get chatbotSelectToneTooltip;

  /// No description provided for @chatbotNewChatTooltip.
  ///
  /// In en, this message translates to:
  /// **'New chat'**
  String get chatbotNewChatTooltip;

  /// No description provided for @chatbotToneFriendly.
  ///
  /// In en, this message translates to:
  /// **'Friendly'**
  String get chatbotToneFriendly;

  /// No description provided for @chatbotToneCounselor.
  ///
  /// In en, this message translates to:
  /// **'Counselor'**
  String get chatbotToneCounselor;

  /// No description provided for @chatbotToneMotivational.
  ///
  /// In en, this message translates to:
  /// **'Motivational'**
  String get chatbotToneMotivational;

  /// No description provided for @chatbotToneSwitchedPrefix.
  ///
  /// In en, this message translates to:
  /// **'Tone switched to'**
  String get chatbotToneSwitchedPrefix;

  /// No description provided for @chatbotHereForYou.
  ///
  /// In en, this message translates to:
  /// **'I\'m here for you — always.'**
  String get chatbotHereForYou;

  /// No description provided for @chatbotYouAreNotAlone.
  ///
  /// In en, this message translates to:
  /// **'You are not alone'**
  String get chatbotYouAreNotAlone;

  /// No description provided for @chatbotImmediateDanger.
  ///
  /// In en, this message translates to:
  /// **'If you are in immediate danger, please call emergency services.'**
  String get chatbotImmediateDanger;

  /// No description provided for @chatbotContactCounsellor.
  ///
  /// In en, this message translates to:
  /// **'Contact a Counsellor'**
  String get chatbotContactCounsellor;

  /// No description provided for @chatbotRecommendedForYou.
  ///
  /// In en, this message translates to:
  /// **'Recommended for you'**
  String get chatbotRecommendedForYou;

  /// No description provided for @chatbotPlay.
  ///
  /// In en, this message translates to:
  /// **'Play'**
  String get chatbotPlay;

  /// No description provided for @chatbotBookSession.
  ///
  /// In en, this message translates to:
  /// **'Book Session'**
  String get chatbotBookSession;

  /// No description provided for @chatbotHelpful.
  ///
  /// In en, this message translates to:
  /// **'Helpful?'**
  String get chatbotHelpful;

  /// No description provided for @chatbotConsentText.
  ///
  /// In en, this message translates to:
  /// **'By using this chatbot, you agree to our terms of service.'**
  String get chatbotConsentText;

  /// No description provided for @chatbotScopeText.
  ///
  /// In en, this message translates to:
  /// **'This AI is not a substitute for professional mental health support.'**
  String get chatbotScopeText;

  /// No description provided for @chatbotListeningHint.
  ///
  /// In en, this message translates to:
  /// **'Listening...'**
  String get chatbotListeningHint;

  /// No description provided for @chatbotInputHint.
  ///
  /// In en, this message translates to:
  /// **'Type a message...'**
  String get chatbotInputHint;

  /// No description provided for @chatbotMicrophoneUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Microphone unavailable'**
  String get chatbotMicrophoneUnavailable;

  /// No description provided for @chatbotConnectionError.
  ///
  /// In en, this message translates to:
  /// **'Connection error. Please try again.'**
  String get chatbotConnectionError;

  /// No description provided for @chatbotPastConversations.
  ///
  /// In en, this message translates to:
  /// **'Past Conversations'**
  String get chatbotPastConversations;

  /// No description provided for @chatbotNewChat.
  ///
  /// In en, this message translates to:
  /// **'New Chat'**
  String get chatbotNewChat;

  /// No description provided for @chatbotSearchHint.
  ///
  /// In en, this message translates to:
  /// **'Search conversations...'**
  String get chatbotSearchHint;

  /// No description provided for @chatbotNoPastConversations.
  ///
  /// In en, this message translates to:
  /// **'No past conversations'**
  String get chatbotNoPastConversations;

  /// No description provided for @chatbotDeleteTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete this chat?'**
  String get chatbotDeleteTitle;

  /// No description provided for @chatbotDeleteContent.
  ///
  /// In en, this message translates to:
  /// **'This conversation will be permanently deleted from your history.'**
  String get chatbotDeleteContent;

  /// No description provided for @chatbotDeleteButton.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get chatbotDeleteButton;

  /// No description provided for @chatHistoryTitle.
  ///
  /// In en, this message translates to:
  /// **'Chat History'**
  String get chatHistoryTitle;

  /// No description provided for @chatHistorySubtitle.
  ///
  /// In en, this message translates to:
  /// **'Your past AI conversations'**
  String get chatHistorySubtitle;

  /// No description provided for @chatHistoryNoConversations.
  ///
  /// In en, this message translates to:
  /// **'No conversations yet'**
  String get chatHistoryNoConversations;

  /// No description provided for @chatHistoryStartChatting.
  ///
  /// In en, this message translates to:
  /// **'Start chatting with your AI companion'**
  String get chatHistoryStartChatting;

  /// No description provided for @chatHistoryStartConversation.
  ///
  /// In en, this message translates to:
  /// **'Start a Conversation'**
  String get chatHistoryStartConversation;

  /// No description provided for @chatHistoryPastConversation.
  ///
  /// In en, this message translates to:
  /// **'Past Conversation'**
  String get chatHistoryPastConversation;

  /// No description provided for @chatHistoryMessages.
  ///
  /// In en, this message translates to:
  /// **'messages'**
  String get chatHistoryMessages;

  /// No description provided for @chatHistoryMsgs.
  ///
  /// In en, this message translates to:
  /// **'msgs'**
  String get chatHistoryMsgs;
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
      <String>['en', 'si', 'ta'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'si':
      return AppLocalizationsSi();
    case 'ta':
      return AppLocalizationsTa();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
