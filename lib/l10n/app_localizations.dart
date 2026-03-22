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
