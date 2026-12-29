import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_ar.dart';
import 'app_localizations_en.dart';
import 'app_localizations_fr.dart';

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
    Locale('fr'),
  ];

  /// The title of the application
  ///
  /// In en, this message translates to:
  /// **'Chef Kit'**
  String get appTitle;

  /// No description provided for @discoverRecipes.
  ///
  /// In en, this message translates to:
  /// **'Discover Recipes'**
  String get discoverRecipes;

  /// No description provided for @findYourNextFavoriteMeal.
  ///
  /// In en, this message translates to:
  /// **'Find your next favorite meal'**
  String get findYourNextFavoriteMeal;

  /// No description provided for @searchRecipesOrChefs.
  ///
  /// In en, this message translates to:
  /// **'Search Recipes or Chefs'**
  String get searchRecipesOrChefs;

  /// No description provided for @chefs.
  ///
  /// In en, this message translates to:
  /// **'Chefs'**
  String get chefs;

  /// No description provided for @hotRecipes.
  ///
  /// In en, this message translates to:
  /// **'Hot Recipes'**
  String get hotRecipes;

  /// No description provided for @seasonalDelights.
  ///
  /// In en, this message translates to:
  /// **'Seasonal Delights'**
  String get seasonalDelights;

  /// No description provided for @seeAll.
  ///
  /// In en, this message translates to:
  /// **'See all'**
  String get seeAll;

  /// No description provided for @servings.
  ///
  /// In en, this message translates to:
  /// **'{count} servings'**
  String servings(String count);

  /// No description provided for @calories.
  ///
  /// In en, this message translates to:
  /// **'{count} Kcal'**
  String calories(String count);

  /// No description provided for @recipeDetailsFor.
  ///
  /// In en, this message translates to:
  /// **'Recipe details for {name}'**
  String recipeDetailsFor(String name);

  /// No description provided for @minutes.
  ///
  /// In en, this message translates to:
  /// **'{count} min'**
  String minutes(String count);

  /// No description provided for @error.
  ///
  /// In en, this message translates to:
  /// **'Error: {message}'**
  String error(String message);

  /// No description provided for @allChefs.
  ///
  /// In en, this message translates to:
  /// **'All Chefs'**
  String get allChefs;

  /// No description provided for @superHot.
  ///
  /// In en, this message translates to:
  /// **'Super Hot'**
  String get superHot;

  /// No description provided for @total.
  ///
  /// In en, this message translates to:
  /// **'Total'**
  String get total;

  /// No description provided for @superHotChefs.
  ///
  /// In en, this message translates to:
  /// **'Super Hot Chefs'**
  String get superHotChefs;

  /// No description provided for @trendingChefsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'The most trending chefs right now'**
  String get trendingChefsSubtitle;

  /// No description provided for @paginationInfo.
  ///
  /// In en, this message translates to:
  /// **'Page {currentPage} of {totalPages} • {chefCount} chefs'**
  String paginationInfo(int currentPage, int totalPages, int chefCount);

  /// No description provided for @recipesStat.
  ///
  /// In en, this message translates to:
  /// **'recipes'**
  String get recipesStat;

  /// No description provided for @trendingStat.
  ///
  /// In en, this message translates to:
  /// **'trending'**
  String get trendingStat;

  /// No description provided for @favoritesStat.
  ///
  /// In en, this message translates to:
  /// **'favorites'**
  String get favoritesStat;

  /// No description provided for @filterAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get filterAll;

  /// No description provided for @filterTrending.
  ///
  /// In en, this message translates to:
  /// **'Trending'**
  String get filterTrending;

  /// No description provided for @filterTraditional.
  ///
  /// In en, this message translates to:
  /// **'Traditional'**
  String get filterTraditional;

  /// No description provided for @filterSoup.
  ///
  /// In en, this message translates to:
  /// **'Soup'**
  String get filterSoup;

  /// No description provided for @filterQuick.
  ///
  /// In en, this message translates to:
  /// **'Quick'**
  String get filterQuick;

  /// No description provided for @hotBadge.
  ///
  /// In en, this message translates to:
  /// **'HOT'**
  String get hotBadge;

  /// No description provided for @seasonalDelightsTitle.
  ///
  /// In en, this message translates to:
  /// **'Seasonal Delights'**
  String get seasonalDelightsTitle;

  /// No description provided for @freshThisSeason.
  ///
  /// In en, this message translates to:
  /// **'Fresh This Season'**
  String get freshThisSeason;

  /// No description provided for @seasonalDescription.
  ///
  /// In en, this message translates to:
  /// **'Discover recipes perfect for the current season'**
  String get seasonalDescription;

  /// No description provided for @seasonSpring.
  ///
  /// In en, this message translates to:
  /// **'Spring'**
  String get seasonSpring;

  /// No description provided for @seasonSummer.
  ///
  /// In en, this message translates to:
  /// **'Summer'**
  String get seasonSummer;

  /// No description provided for @seasonAutumn.
  ///
  /// In en, this message translates to:
  /// **'Autumn'**
  String get seasonAutumn;

  /// No description provided for @seasonWinter.
  ///
  /// In en, this message translates to:
  /// **'Winter'**
  String get seasonWinter;

  /// No description provided for @seasonalRecipesCount.
  ///
  /// In en, this message translates to:
  /// **'{count} {season} recipes'**
  String seasonalRecipesCount(int count, String season);

  /// No description provided for @notificationsTitle.
  ///
  /// In en, this message translates to:
  /// **'Notifications'**
  String get notificationsTitle;

  /// No description provided for @markAllRead.
  ///
  /// In en, this message translates to:
  /// **'Mark all read'**
  String get markAllRead;

  /// No description provided for @noNotifications.
  ///
  /// In en, this message translates to:
  /// **'No notifications yet'**
  String get noNotifications;

  /// No description provided for @notificationNewRecipeTitle.
  ///
  /// In en, this message translates to:
  /// **'New Recipe Posted!'**
  String get notificationNewRecipeTitle;

  /// No description provided for @notificationNewRecipeMessage.
  ///
  /// In en, this message translates to:
  /// **'Chef Gordon posted a new Beef Wellington recipe'**
  String get notificationNewRecipeMessage;

  /// No description provided for @notificationRecipeLikedTitle.
  ///
  /// In en, this message translates to:
  /// **'Recipe Liked'**
  String get notificationRecipeLikedTitle;

  /// No description provided for @notificationRecipeLikedMessage.
  ///
  /// In en, this message translates to:
  /// **'Sarah liked your Mahjouba recipe'**
  String get notificationRecipeLikedMessage;

  /// No description provided for @notificationNewFollowerTitle.
  ///
  /// In en, this message translates to:
  /// **'New Follower'**
  String get notificationNewFollowerTitle;

  /// No description provided for @notificationNewFollowerMessage.
  ///
  /// In en, this message translates to:
  /// **'Chef Jamie started following you'**
  String get notificationNewFollowerMessage;

  /// No description provided for @notificationCommentTitle.
  ///
  /// In en, this message translates to:
  /// **'Comment on Recipe'**
  String get notificationCommentTitle;

  /// No description provided for @notificationCommentMessage.
  ///
  /// In en, this message translates to:
  /// **'Mike commented on your Couscous recipe: \"Looks delicious!\"'**
  String get notificationCommentMessage;

  /// No description provided for @notificationChallengeTitle.
  ///
  /// In en, this message translates to:
  /// **'Weekly Challenge'**
  String get notificationChallengeTitle;

  /// No description provided for @notificationChallengeMessage.
  ///
  /// In en, this message translates to:
  /// **'New weekly cooking challenge is now available!'**
  String get notificationChallengeMessage;

  /// No description provided for @notificationSavedTitle.
  ///
  /// In en, this message translates to:
  /// **'Recipe Saved'**
  String get notificationSavedTitle;

  /// No description provided for @notificationSavedMessage.
  ///
  /// In en, this message translates to:
  /// **'Your Tajine recipe was saved by 15 people this week'**
  String get notificationSavedMessage;

  /// No description provided for @notificationTrendingTitle.
  ///
  /// In en, this message translates to:
  /// **'Trending Recipe'**
  String get notificationTrendingTitle;

  /// No description provided for @notificationTrendingMessage.
  ///
  /// In en, this message translates to:
  /// **'Your Chorba recipe is trending! 🔥'**
  String get notificationTrendingMessage;

  /// No description provided for @notificationAchievementTitle.
  ///
  /// In en, this message translates to:
  /// **'New Achievement'**
  String get notificationAchievementTitle;

  /// No description provided for @notificationAchievementMessage.
  ///
  /// In en, this message translates to:
  /// **'Congratulations! You unlocked \"Master Chef\" badge'**
  String get notificationAchievementMessage;

  /// No description provided for @notificationRecipeDayTitle.
  ///
  /// In en, this message translates to:
  /// **'Recipe of the Day'**
  String get notificationRecipeDayTitle;

  /// No description provided for @notificationRecipeDayMessage.
  ///
  /// In en, this message translates to:
  /// **'Your Barkoukes was featured as Recipe of the Day!'**
  String get notificationRecipeDayMessage;

  /// No description provided for @notificationIngredientTitle.
  ///
  /// In en, this message translates to:
  /// **'Ingredient Alert'**
  String get notificationIngredientTitle;

  /// No description provided for @notificationIngredientMessage.
  ///
  /// In en, this message translates to:
  /// **'Paprika is running low in your inventory'**
  String get notificationIngredientMessage;

  /// No description provided for @timeMinAgo.
  ///
  /// In en, this message translates to:
  /// **'{count} min ago'**
  String timeMinAgo(int count);

  /// No description provided for @timeHourAgo.
  ///
  /// In en, this message translates to:
  /// **'{count} hour ago'**
  String timeHourAgo(int count);

  /// No description provided for @timeHoursAgo.
  ///
  /// In en, this message translates to:
  /// **'{count} hours ago'**
  String timeHoursAgo(int count);

  /// No description provided for @timeDayAgo.
  ///
  /// In en, this message translates to:
  /// **'{count} day ago'**
  String timeDayAgo(int count);

  /// No description provided for @timeDaysAgo.
  ///
  /// In en, this message translates to:
  /// **'{count} days ago'**
  String timeDaysAgo(int count);

  /// No description provided for @inventoryTitle.
  ///
  /// In en, this message translates to:
  /// **'My Inventory'**
  String get inventoryTitle;

  /// No description provided for @inventorySubtitle.
  ///
  /// In en, this message translates to:
  /// **'Manage your ingredients'**
  String get inventorySubtitle;

  /// No description provided for @availableIngredientsTitle.
  ///
  /// In en, this message translates to:
  /// **'Available Ingredients'**
  String get availableIngredientsTitle;

  /// No description provided for @availableIngredientsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Your current pantry items'**
  String get availableIngredientsSubtitle;

  /// No description provided for @availableCount.
  ///
  /// In en, this message translates to:
  /// **'{count} Available'**
  String availableCount(int count);

  /// No description provided for @totalItemsCount.
  ///
  /// In en, this message translates to:
  /// **'{count} Total Items'**
  String totalItemsCount(int count);

  /// No description provided for @showLess.
  ///
  /// In en, this message translates to:
  /// **'Show less'**
  String get showLess;

  /// No description provided for @showMore.
  ///
  /// In en, this message translates to:
  /// **'Show more'**
  String get showMore;

  /// No description provided for @browseIngredientsTitle.
  ///
  /// In en, this message translates to:
  /// **'Browse all the ingredients'**
  String get browseIngredientsTitle;

  /// No description provided for @browseIngredientsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Find what you need?'**
  String get browseIngredientsSubtitle;

  /// No description provided for @ingredientTypeAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get ingredientTypeAll;

  /// No description provided for @ingredientTypeProtein.
  ///
  /// In en, this message translates to:
  /// **'Protein'**
  String get ingredientTypeProtein;

  /// No description provided for @ingredientTypeVegetables.
  ///
  /// In en, this message translates to:
  /// **'Vegetables'**
  String get ingredientTypeVegetables;

  /// No description provided for @ingredientTypeSpices.
  ///
  /// In en, this message translates to:
  /// **'Spices'**
  String get ingredientTypeSpices;

  /// No description provided for @ingredientTypeFruits.
  ///
  /// In en, this message translates to:
  /// **'Fruits'**
  String get ingredientTypeFruits;

  /// No description provided for @favouritesTitle.
  ///
  /// In en, this message translates to:
  /// **'Favourites'**
  String get favouritesTitle;

  /// No description provided for @favouritesSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Find Your Saved Recipes'**
  String get favouritesSubtitle;

  /// No description provided for @noFavouritesYet.
  ///
  /// In en, this message translates to:
  /// **'No Favourites Yet'**
  String get noFavouritesYet;

  /// No description provided for @noFavouritesMessage.
  ///
  /// In en, this message translates to:
  /// **'Explore the app and save your favourite recipes!'**
  String get noFavouritesMessage;

  /// No description provided for @noSavedItems.
  ///
  /// In en, this message translates to:
  /// **'No saved items currently exist'**
  String get noSavedItems;

  /// No description provided for @noMatchingRecipes.
  ///
  /// In en, this message translates to:
  /// **'No matching recipes'**
  String get noMatchingRecipes;

  /// No description provided for @tryDifferentSearch.
  ///
  /// In en, this message translates to:
  /// **'Try a different search term'**
  String get tryDifferentSearch;

  /// No description provided for @startSavingRecipes.
  ///
  /// In en, this message translates to:
  /// **'Start saving recipes to see them here!'**
  String get startSavingRecipes;

  /// No description provided for @searchYourRecipes.
  ///
  /// In en, this message translates to:
  /// **'Search Your Recipes...'**
  String get searchYourRecipes;

  /// No description provided for @categoriesTitle.
  ///
  /// In en, this message translates to:
  /// **'Categories'**
  String get categoriesTitle;

  /// No description provided for @searchIngredient.
  ///
  /// In en, this message translates to:
  /// **'Search ingredient...'**
  String get searchIngredient;

  /// No description provided for @profileTitle.
  ///
  /// In en, this message translates to:
  /// **'Profile'**
  String get profileTitle;

  /// No description provided for @profileSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Manage your account'**
  String get profileSubtitle;

  /// No description provided for @notLoggedIn.
  ///
  /// In en, this message translates to:
  /// **'Not logged in'**
  String get notLoggedIn;

  /// No description provided for @goToLogin.
  ///
  /// In en, this message translates to:
  /// **'Go to Login'**
  String get goToLogin;

  /// No description provided for @errorLoadingProfile.
  ///
  /// In en, this message translates to:
  /// **'Error loading profile'**
  String get errorLoadingProfile;

  /// No description provided for @retry.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get retry;

  /// No description provided for @noProfileData.
  ///
  /// In en, this message translates to:
  /// **'No profile data'**
  String get noProfileData;

  /// No description provided for @recipesCount.
  ///
  /// In en, this message translates to:
  /// **'Recipes'**
  String get recipesCount;

  /// No description provided for @followingCount.
  ///
  /// In en, this message translates to:
  /// **'Following'**
  String get followingCount;

  /// No description provided for @followersCount.
  ///
  /// In en, this message translates to:
  /// **'Followers'**
  String get followersCount;

  /// No description provided for @chefsCorner.
  ///
  /// In en, this message translates to:
  /// **'Chef\'s Corner'**
  String get chefsCorner;

  /// No description provided for @myRecipes.
  ///
  /// In en, this message translates to:
  /// **'My Recipes'**
  String get myRecipes;

  /// No description provided for @general.
  ///
  /// In en, this message translates to:
  /// **'General'**
  String get general;

  /// No description provided for @personalInfo.
  ///
  /// In en, this message translates to:
  /// **'Personal Info'**
  String get personalInfo;

  /// No description provided for @security.
  ///
  /// In en, this message translates to:
  /// **'Security'**
  String get security;

  /// No description provided for @preferences.
  ///
  /// In en, this message translates to:
  /// **'Preferences'**
  String get preferences;

  /// No description provided for @credits.
  ///
  /// In en, this message translates to:
  /// **'Credits'**
  String get credits;

  /// No description provided for @creditsDrawings.
  ///
  /// In en, this message translates to:
  /// **'Drawings'**
  String get creditsDrawings;

  /// No description provided for @creditsDrawingsBody.
  ///
  /// In en, this message translates to:
  /// **'Open Doodles by Pablo Stanley, public domain (CC0). Recoloured for ChefKit.'**
  String get creditsDrawingsBody;

  /// No description provided for @creditsPhotos.
  ///
  /// In en, this message translates to:
  /// **'Dish photos'**
  String get creditsPhotos;

  /// No description provided for @creditsPhotosNote.
  ///
  /// In en, this message translates to:
  /// **'Cropped and resized for ChefKit.'**
  String get creditsPhotosNote;

  /// No description provided for @openSourceLicences.
  ///
  /// In en, this message translates to:
  /// **'Open-source licences'**
  String get openSourceLicences;

  /// No description provided for @language.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get language;

  /// No description provided for @darkMode.
  ///
  /// In en, this message translates to:
  /// **'Dark Mode'**
  String get darkMode;

  /// No description provided for @logOut.
  ///
  /// In en, this message translates to:
  /// **'Log Out'**
  String get logOut;

  /// No description provided for @english.
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get english;

  /// No description provided for @french.
  ///
  /// In en, this message translates to:
  /// **'French'**
  String get french;

  /// No description provided for @arabic.
  ///
  /// In en, this message translates to:
  /// **'Arabic'**
  String get arabic;

  /// No description provided for @securityTitle.
  ///
  /// In en, this message translates to:
  /// **'Security'**
  String get securityTitle;

  /// No description provided for @accountSecurity.
  ///
  /// In en, this message translates to:
  /// **'Account Security'**
  String get accountSecurity;

  /// No description provided for @accountSecuritySubtitle.
  ///
  /// In en, this message translates to:
  /// **'Manage how you sign in and keep your account protected.'**
  String get accountSecuritySubtitle;

  /// No description provided for @changeEmail.
  ///
  /// In en, this message translates to:
  /// **'Change email'**
  String get changeEmail;

  /// No description provided for @changeEmailSubtitle.
  ///
  /// In en, this message translates to:
  /// **'We will send a six-digit code to your new address to confirm the switch.'**
  String get changeEmailSubtitle;

  /// No description provided for @newEmailAddress.
  ///
  /// In en, this message translates to:
  /// **'New email address'**
  String get newEmailAddress;

  /// No description provided for @enterOtp.
  ///
  /// In en, this message translates to:
  /// **'Enter OTP'**
  String get enterOtp;

  /// No description provided for @sendCode.
  ///
  /// In en, this message translates to:
  /// **'Send code'**
  String get sendCode;

  /// No description provided for @confirmChange.
  ///
  /// In en, this message translates to:
  /// **'Confirm change'**
  String get confirmChange;

  /// No description provided for @editEmailInput.
  ///
  /// In en, this message translates to:
  /// **'Edit email input'**
  String get editEmailInput;

  /// No description provided for @updatePassword.
  ///
  /// In en, this message translates to:
  /// **'Update password'**
  String get updatePassword;

  /// No description provided for @updatePasswordSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Your password must include at least eight characters. We will confirm with a code sent to your inbox.'**
  String get updatePasswordSubtitle;

  /// No description provided for @currentPassword.
  ///
  /// In en, this message translates to:
  /// **'Current password'**
  String get currentPassword;

  /// No description provided for @newPassword.
  ///
  /// In en, this message translates to:
  /// **'New password'**
  String get newPassword;

  /// No description provided for @passwordHelperText.
  ///
  /// In en, this message translates to:
  /// **'Use at least 8 characters'**
  String get passwordHelperText;

  /// No description provided for @confirmNewPassword.
  ///
  /// In en, this message translates to:
  /// **'Confirm new password'**
  String get confirmNewPassword;

  /// No description provided for @editPasswordInputs.
  ///
  /// In en, this message translates to:
  /// **'Edit password inputs'**
  String get editPasswordInputs;

  /// No description provided for @noEmailOnFile.
  ///
  /// In en, this message translates to:
  /// **'No email on file'**
  String get noEmailOnFile;

  /// No description provided for @enterNewEmail.
  ///
  /// In en, this message translates to:
  /// **'Please enter a new email address.'**
  String get enterNewEmail;

  /// No description provided for @enterValidEmail.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid email address.'**
  String get enterValidEmail;

  /// No description provided for @emailMatchesCurrent.
  ///
  /// In en, this message translates to:
  /// **'New email matches your current email.'**
  String get emailMatchesCurrent;

  /// No description provided for @otpSentTo.
  ///
  /// In en, this message translates to:
  /// **'OTP sent to {email}. Check your inbox to continue.'**
  String otpSentTo(String email);

  /// No description provided for @enterOtpSent.
  ///
  /// In en, this message translates to:
  /// **'Enter the OTP code sent to your new email.'**
  String get enterOtpSent;

  /// No description provided for @otpLengthError.
  ///
  /// In en, this message translates to:
  /// **'OTP codes are 6 digits.'**
  String get otpLengthError;

  /// No description provided for @emailUpdatedSuccess.
  ///
  /// In en, this message translates to:
  /// **'Email updated successfully.'**
  String get emailUpdatedSuccess;

  /// No description provided for @completePasswordFields.
  ///
  /// In en, this message translates to:
  /// **'Complete all password fields.'**
  String get completePasswordFields;

  /// No description provided for @passwordLengthError.
  ///
  /// In en, this message translates to:
  /// **'Use at least 8 characters for your new password.'**
  String get passwordLengthError;

  /// No description provided for @passwordsDoNotMatch.
  ///
  /// In en, this message translates to:
  /// **'New password and confirmation do not match.'**
  String get passwordsDoNotMatch;

  /// No description provided for @passwordMustDiffer.
  ///
  /// In en, this message translates to:
  /// **'New password must differ from the current password.'**
  String get passwordMustDiffer;

  /// No description provided for @otpSentEmail.
  ///
  /// In en, this message translates to:
  /// **'OTP sent to your email. Enter it to confirm the password update.'**
  String get otpSentEmail;

  /// No description provided for @provideOtpAndPassword.
  ///
  /// In en, this message translates to:
  /// **'Provide both the OTP code and new password.'**
  String get provideOtpAndPassword;

  /// No description provided for @passwordUpdatedSuccess.
  ///
  /// In en, this message translates to:
  /// **'Password updated successfully. Use your new password next time you sign in.'**
  String get passwordUpdatedSuccess;

  /// No description provided for @somethingWentWrong.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong.'**
  String get somethingWentWrong;

  /// No description provided for @navDiscovery.
  ///
  /// In en, this message translates to:
  /// **'Discovery'**
  String get navDiscovery;

  /// No description provided for @navInventory.
  ///
  /// In en, this message translates to:
  /// **'Inventory'**
  String get navInventory;

  /// No description provided for @navFavorite.
  ///
  /// In en, this message translates to:
  /// **'Favorite'**
  String get navFavorite;

  /// No description provided for @navProfile.
  ///
  /// In en, this message translates to:
  /// **'Profile'**
  String get navProfile;

  /// No description provided for @allSaved.
  ///
  /// In en, this message translates to:
  /// **'All Saved'**
  String get allSaved;

  /// No description provided for @recipeSingular.
  ///
  /// In en, this message translates to:
  /// **'recipe'**
  String get recipeSingular;

  /// No description provided for @recipePlural.
  ///
  /// In en, this message translates to:
  /// **'recipes'**
  String get recipePlural;

  /// No description provided for @loadingAnalyzing.
  ///
  /// In en, this message translates to:
  /// **'Analyzing your ingredients...'**
  String get loadingAnalyzing;

  /// No description provided for @loadingSearching.
  ///
  /// In en, this message translates to:
  /// **'Searching recipes...'**
  String get loadingSearching;

  /// No description provided for @loadingMatching.
  ///
  /// In en, this message translates to:
  /// **'Matching...'**
  String get loadingMatching;

  /// No description provided for @loadingFinding.
  ///
  /// In en, this message translates to:
  /// **'Finding perfect recipes...'**
  String get loadingFinding;

  /// No description provided for @findingRecipes.
  ///
  /// In en, this message translates to:
  /// **'Finding Recipes'**
  String get findingRecipes;

  /// No description provided for @recipeResultsTitle.
  ///
  /// In en, this message translates to:
  /// **'Recipe Results'**
  String get recipeResultsTitle;

  /// No description provided for @recipesFound.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{No recipes found} =1{1 recipe found} other{{count} recipes found}}'**
  String recipesFound(int count);

  /// No description provided for @yourIngredients.
  ///
  /// In en, this message translates to:
  /// **'Your Ingredients:'**
  String get yourIngredients;

  /// No description provided for @yourSelectedIngredients.
  ///
  /// In en, this message translates to:
  /// **'Your Selected Ingredients:'**
  String get yourSelectedIngredients;

  /// No description provided for @recipesYouCanMake.
  ///
  /// In en, this message translates to:
  /// **'Recipes You Can Make'**
  String get recipesYouCanMake;

  /// No description provided for @sortedByMatch.
  ///
  /// In en, this message translates to:
  /// **'Sorted by ingredient match'**
  String get sortedByMatch;

  /// No description provided for @caloriesLabel.
  ///
  /// In en, this message translates to:
  /// **'Calories'**
  String get caloriesLabel;

  /// No description provided for @servingsLabel.
  ///
  /// In en, this message translates to:
  /// **'Servings'**
  String get servingsLabel;

  /// No description provided for @ingredients.
  ///
  /// In en, this message translates to:
  /// **'Ingredients'**
  String get ingredients;

  /// No description provided for @itemsCount.
  ///
  /// In en, this message translates to:
  /// **'{count} items'**
  String itemsCount(int count);

  /// No description provided for @instructions.
  ///
  /// In en, this message translates to:
  /// **'Instructions'**
  String get instructions;

  /// No description provided for @stepsCount.
  ///
  /// In en, this message translates to:
  /// **'{count} steps'**
  String stepsCount(int count);

  /// No description provided for @personalInfoTitle.
  ///
  /// In en, this message translates to:
  /// **'Personal Info'**
  String get personalInfoTitle;

  /// No description provided for @fullNameLabel.
  ///
  /// In en, this message translates to:
  /// **'Full Name'**
  String get fullNameLabel;

  /// No description provided for @bioLabel.
  ///
  /// In en, this message translates to:
  /// **'Bio'**
  String get bioLabel;

  /// No description provided for @storyLabel.
  ///
  /// In en, this message translates to:
  /// **'Story'**
  String get storyLabel;

  /// No description provided for @specialtiesLabel.
  ///
  /// In en, this message translates to:
  /// **'Specialities'**
  String get specialtiesLabel;

  /// No description provided for @addSpecialtyHint.
  ///
  /// In en, this message translates to:
  /// **'Add speciality'**
  String get addSpecialtyHint;

  /// No description provided for @saveChanges.
  ///
  /// In en, this message translates to:
  /// **'Save Changes'**
  String get saveChanges;

  /// No description provided for @fullNameEmptyError.
  ///
  /// In en, this message translates to:
  /// **'Full Name cannot be empty'**
  String get fullNameEmptyError;

  /// No description provided for @profileUpdateError.
  ///
  /// In en, this message translates to:
  /// **'Failed to update profile: {error}'**
  String profileUpdateError(String error);

  /// No description provided for @profileUpdateSuccess.
  ///
  /// In en, this message translates to:
  /// **'Personal info updated'**
  String get profileUpdateSuccess;

  /// No description provided for @noRecipesFound.
  ///
  /// In en, this message translates to:
  /// **'No recipes found'**
  String get noRecipesFound;

  /// No description provided for @connectionIssue.
  ///
  /// In en, this message translates to:
  /// **'Connection issue'**
  String get connectionIssue;

  /// No description provided for @connectionIssueMessage.
  ///
  /// In en, this message translates to:
  /// **'Please check your connection and try again'**
  String get connectionIssueMessage;

  /// No description provided for @generateRecipe.
  ///
  /// In en, this message translates to:
  /// **'Generate Recipe'**
  String get generateRecipe;

  /// No description provided for @cookingDuration.
  ///
  /// In en, this message translates to:
  /// **'Cooking Duration'**
  String get cookingDuration;

  /// No description provided for @availableIngredients.
  ///
  /// In en, this message translates to:
  /// **'Available Ingredients'**
  String get availableIngredients;

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @proceed.
  ///
  /// In en, this message translates to:
  /// **'Proceed'**
  String get proceed;

  /// No description provided for @loginRequiredTitle.
  ///
  /// In en, this message translates to:
  /// **'Login Required'**
  String get loginRequiredTitle;

  /// No description provided for @loginRequiredMessage.
  ///
  /// In en, this message translates to:
  /// **'Sign up or log in to use this feature'**
  String get loginRequiredMessage;

  /// No description provided for @signUp.
  ///
  /// In en, this message translates to:
  /// **'Sign Up'**
  String get signUp;

  /// No description provided for @loginRequiredFavorites.
  ///
  /// In en, this message translates to:
  /// **'Sign up to save your favorite recipes'**
  String get loginRequiredFavorites;

  /// No description provided for @loginRequiredFollow.
  ///
  /// In en, this message translates to:
  /// **'Sign up to follow chefs'**
  String get loginRequiredFollow;

  /// No description provided for @guestProfileMessage.
  ///
  /// In en, this message translates to:
  /// **'Sign up to unlock all features'**
  String get guestProfileMessage;

  /// No description provided for @continueAsGuest.
  ///
  /// In en, this message translates to:
  /// **'Continue as Guest'**
  String get continueAsGuest;

  /// No description provided for @loginRequiredNotifications.
  ///
  /// In en, this message translates to:
  /// **'Sign up to see your notifications'**
  String get loginRequiredNotifications;

  /// No description provided for @signIn.
  ///
  /// In en, this message translates to:
  /// **'Sign In'**
  String get signIn;

  /// No description provided for @welcomeBack.
  ///
  /// In en, this message translates to:
  /// **'Welcome Back'**
  String get welcomeBack;

  /// No description provided for @signInSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Sign in to continue your culinary journey'**
  String get signInSubtitle;

  /// No description provided for @emailAddress.
  ///
  /// In en, this message translates to:
  /// **'Email Address'**
  String get emailAddress;

  /// No description provided for @password.
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get password;

  /// No description provided for @forgotPassword.
  ///
  /// In en, this message translates to:
  /// **'Forgot Password?'**
  String get forgotPassword;

  /// No description provided for @dontHaveAccount.
  ///
  /// In en, this message translates to:
  /// **'Don\'t have an account? '**
  String get dontHaveAccount;

  /// No description provided for @createAccount.
  ///
  /// In en, this message translates to:
  /// **'Create Account'**
  String get createAccount;

  /// No description provided for @joinUsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Join us to start cooking'**
  String get joinUsSubtitle;

  /// No description provided for @fullName.
  ///
  /// In en, this message translates to:
  /// **'Full Name'**
  String get fullName;

  /// No description provided for @scannerModelTitle.
  ///
  /// In en, this message translates to:
  /// **'Where to scan'**
  String get scannerModelTitle;

  /// No description provided for @scannerModelOnline.
  ///
  /// In en, this message translates to:
  /// **'Online (Gemini)'**
  String get scannerModelOnline;

  /// No description provided for @scannerModelOnlineDetail.
  ///
  /// In en, this message translates to:
  /// **'More accurate. Needs your key and sends the photo to Google.'**
  String get scannerModelOnlineDetail;

  /// No description provided for @scannerModelDevice.
  ///
  /// In en, this message translates to:
  /// **'On this phone'**
  String get scannerModelDevice;

  /// No description provided for @scannerModelDeviceDetail.
  ///
  /// In en, this message translates to:
  /// **'Private and works offline. Knows 65 foods and misses many.'**
  String get scannerModelDeviceDetail;

  /// No description provided for @continueWithGoogle.
  ///
  /// In en, this message translates to:
  /// **'Continue with Google'**
  String get continueWithGoogle;

  /// No description provided for @whatIsYourName.
  ///
  /// In en, this message translates to:
  /// **'What\'s your name?'**
  String get whatIsYourName;

  /// No description provided for @confirmPassword.
  ///
  /// In en, this message translates to:
  /// **'Confirm Password'**
  String get confirmPassword;

  /// No description provided for @alreadyHaveAccount.
  ///
  /// In en, this message translates to:
  /// **'Already have an account? '**
  String get alreadyHaveAccount;

  /// No description provided for @addIngredient.
  ///
  /// In en, this message translates to:
  /// **'Add'**
  String get addIngredient;

  /// No description provided for @deleteIngredient.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get deleteIngredient;

  /// No description provided for @durationHours.
  ///
  /// In en, this message translates to:
  /// **'{hours} h'**
  String durationHours(int hours);

  /// No description provided for @durationHoursMinutes.
  ///
  /// In en, this message translates to:
  /// **'{hours} h {minutes} min'**
  String durationHoursMinutes(int hours, int minutes);

  /// No description provided for @navCook.
  ///
  /// In en, this message translates to:
  /// **'Cook'**
  String get navCook;

  /// No description provided for @clearSearch.
  ///
  /// In en, this message translates to:
  /// **'Clear search'**
  String get clearSearch;

  /// No description provided for @back.
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get back;

  /// No description provided for @offlineRecipesTitle.
  ///
  /// In en, this message translates to:
  /// **'Showing recipes saved in the app'**
  String get offlineRecipesTitle;

  /// No description provided for @offlineRecipesMessage.
  ///
  /// In en, this message translates to:
  /// **'The ChefKit server can\'t be reached, so chefs and new recipes are missing.'**
  String get offlineRecipesMessage;

  /// No description provided for @quickRecipes.
  ///
  /// In en, this message translates to:
  /// **'Quick Recipes'**
  String get quickRecipes;

  /// No description provided for @allRecipes.
  ///
  /// In en, this message translates to:
  /// **'All Recipes'**
  String get allRecipes;

  /// No description provided for @recipesSection.
  ///
  /// In en, this message translates to:
  /// **'Recipes'**
  String get recipesSection;

  /// No description provided for @saveRecipe.
  ///
  /// In en, this message translates to:
  /// **'Save {name}'**
  String saveRecipe(String name);

  /// No description provided for @unsaveRecipe.
  ///
  /// In en, this message translates to:
  /// **'Remove {name} from favourites'**
  String unsaveRecipe(String name);

  /// No description provided for @favoriteSyncFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t update your favourites. Check your connection and try again.'**
  String get favoriteSyncFailed;

  /// No description provided for @ownedOfTotal.
  ///
  /// In en, this message translates to:
  /// **'You have {owned} of {total}'**
  String ownedOfTotal(int owned, int total);

  /// No description provided for @allIngredientsTab.
  ///
  /// In en, this message translates to:
  /// **'All ({count})'**
  String allIngredientsTab(int count);

  /// No description provided for @pantryTab.
  ///
  /// In en, this message translates to:
  /// **'In my kitchen ({count})'**
  String pantryTab(int count);

  /// No description provided for @pantryEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'Nothing in your kitchen yet'**
  String get pantryEmptyTitle;

  /// No description provided for @pantryEmptyMessage.
  ///
  /// In en, this message translates to:
  /// **'Tap the ingredients you have at home. ChefKit uses them to find recipes.'**
  String get pantryEmptyMessage;

  /// No description provided for @chooseIngredients.
  ///
  /// In en, this message translates to:
  /// **'Choose ingredients'**
  String get chooseIngredients;

  /// No description provided for @ingredientRemoved.
  ///
  /// In en, this message translates to:
  /// **'{name} removed'**
  String ingredientRemoved(String name);

  /// No description provided for @undo.
  ///
  /// In en, this message translates to:
  /// **'Undo'**
  String get undo;

  /// No description provided for @addIngredientNamed.
  ///
  /// In en, this message translates to:
  /// **'Add {name}'**
  String addIngredientNamed(String name);

  /// No description provided for @removeIngredientNamed.
  ///
  /// In en, this message translates to:
  /// **'Remove {name}'**
  String removeIngredientNamed(String name);

  /// No description provided for @noResultsFor.
  ///
  /// In en, this message translates to:
  /// **'No results for \"{query}\"'**
  String noResultsFor(String query);

  /// No description provided for @ingredientNotFoundHint.
  ///
  /// In en, this message translates to:
  /// **'Check the spelling, or look through all categories.'**
  String get ingredientNotFoundHint;

  /// No description provided for @showAll.
  ///
  /// In en, this message translates to:
  /// **'Show all'**
  String get showAll;

  /// No description provided for @cookTitle.
  ///
  /// In en, this message translates to:
  /// **'What can I cook?'**
  String get cookTitle;

  /// No description provided for @timeAvailable.
  ///
  /// In en, this message translates to:
  /// **'Time you have'**
  String get timeAvailable;

  /// No description provided for @anyTime.
  ///
  /// In en, this message translates to:
  /// **'Any'**
  String get anyTime;

  /// No description provided for @ingredientsToUse.
  ///
  /// In en, this message translates to:
  /// **'Ingredients to use ({selected} of {total})'**
  String ingredientsToUse(int selected, int total);

  /// No description provided for @selectAll.
  ///
  /// In en, this message translates to:
  /// **'Select all'**
  String get selectAll;

  /// No description provided for @clearAll.
  ///
  /// In en, this message translates to:
  /// **'Clear all'**
  String get clearAll;

  /// No description provided for @findRecipes.
  ///
  /// In en, this message translates to:
  /// **'Find recipes'**
  String get findRecipes;

  /// No description provided for @selectIngredientHint.
  ///
  /// In en, this message translates to:
  /// **'Select at least one ingredient.'**
  String get selectIngredientHint;

  /// No description provided for @comparingRecipes.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Comparing recipes with your ingredient} other{Comparing recipes with your {count} ingredients}}'**
  String comparingRecipes(int count);

  /// No description provided for @stillSearching.
  ///
  /// In en, this message translates to:
  /// **'Still searching. The server is slow to answer.'**
  String get stillSearching;

  /// No description provided for @noMatchesTitle.
  ///
  /// In en, this message translates to:
  /// **'No recipe fits yet'**
  String get noMatchesTitle;

  /// No description provided for @noMatchesMessage.
  ///
  /// In en, this message translates to:
  /// **'Allow more time, or add more ingredients.'**
  String get noMatchesMessage;

  /// No description provided for @changeSearch.
  ///
  /// In en, this message translates to:
  /// **'Change my search'**
  String get changeSearch;

  /// No description provided for @withinTime.
  ///
  /// In en, this message translates to:
  /// **'Up to {time}'**
  String withinTime(String time);

  /// No description provided for @trySearching.
  ///
  /// In en, this message translates to:
  /// **'Popular searches'**
  String get trySearching;

  /// No description provided for @cookingTimeFilter.
  ///
  /// In en, this message translates to:
  /// **'Total time'**
  String get cookingTimeFilter;

  /// No description provided for @clearFilters.
  ///
  /// In en, this message translates to:
  /// **'Clear filters'**
  String get clearFilters;

  /// No description provided for @prepTimeLabel.
  ///
  /// In en, this message translates to:
  /// **'Prep'**
  String get prepTimeLabel;

  /// No description provided for @cookTimeLabel.
  ///
  /// In en, this message translates to:
  /// **'Cook'**
  String get cookTimeLabel;

  /// No description provided for @inYourKitchen.
  ///
  /// In en, this message translates to:
  /// **'In your kitchen'**
  String get inYourKitchen;

  /// No description provided for @notInYourKitchen.
  ///
  /// In en, this message translates to:
  /// **'Not in your kitchen'**
  String get notInYourKitchen;

  /// No description provided for @stepsDone.
  ///
  /// In en, this message translates to:
  /// **'{done} of {total} done'**
  String stepsDone(int done, int total);

  /// No description provided for @stepTapHint.
  ///
  /// In en, this message translates to:
  /// **'Tap a step when it\'s done to keep your place.'**
  String get stepTapHint;

  /// No description provided for @stepNumber.
  ///
  /// In en, this message translates to:
  /// **'Step {number}'**
  String stepNumber(int number);

  /// No description provided for @skip.
  ///
  /// In en, this message translates to:
  /// **'Skip'**
  String get skip;

  /// No description provided for @next.
  ///
  /// In en, this message translates to:
  /// **'Next'**
  String get next;

  /// No description provided for @getStarted.
  ///
  /// In en, this message translates to:
  /// **'Get started'**
  String get getStarted;

  /// No description provided for @onboardingPantryTitle.
  ///
  /// In en, this message translates to:
  /// **'Start with your kitchen'**
  String get onboardingPantryTitle;

  /// No description provided for @onboardingPantryMessage.
  ///
  /// In en, this message translates to:
  /// **'Tick the ingredients you already have at home.'**
  String get onboardingPantryMessage;

  /// No description provided for @onboardingMatchTitle.
  ///
  /// In en, this message translates to:
  /// **'Find a recipe that fits'**
  String get onboardingMatchTitle;

  /// No description provided for @onboardingMatchMessage.
  ///
  /// In en, this message translates to:
  /// **'Set the time you have and see which ingredients are missing.'**
  String get onboardingMatchMessage;

  /// No description provided for @onboardingCookTitle.
  ///
  /// In en, this message translates to:
  /// **'Cook step by step'**
  String get onboardingCookTitle;

  /// No description provided for @onboardingCookMessage.
  ///
  /// In en, this message translates to:
  /// **'Tick off each step so you never lose your place.'**
  String get onboardingCookMessage;

  /// No description provided for @signInFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t sign you in. Try again in a moment.'**
  String get signInFailed;

  /// No description provided for @favouritesLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load your favourites'**
  String get favouritesLoadFailed;

  /// No description provided for @otherCategory.
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get otherCategory;

  /// No description provided for @scanFridge.
  ///
  /// In en, this message translates to:
  /// **'Scan'**
  String get scanFridge;

  /// No description provided for @scannerTitle.
  ///
  /// In en, this message translates to:
  /// **'Fridge scanner'**
  String get scannerTitle;

  /// No description provided for @scannerPreparing.
  ///
  /// In en, this message translates to:
  /// **'Starting the camera'**
  String get scannerPreparing;

  /// No description provided for @scannerIntroTitle.
  ///
  /// In en, this message translates to:
  /// **'Scan your fridge'**
  String get scannerIntroTitle;

  /// No description provided for @scannerIntroMessage.
  ///
  /// In en, this message translates to:
  /// **'Choose a photo of your fridge. We\'ll label the food we recognise, and you decide what to add.'**
  String get scannerIntroMessage;

  /// No description provided for @cameraAccessTitle.
  ///
  /// In en, this message translates to:
  /// **'Camera access is off'**
  String get cameraAccessTitle;

  /// No description provided for @cameraAccessMessage.
  ///
  /// In en, this message translates to:
  /// **'Allow the camera to photograph your fridge, or choose a photo you already have.'**
  String get cameraAccessMessage;

  /// No description provided for @allowCamera.
  ///
  /// In en, this message translates to:
  /// **'Allow camera'**
  String get allowCamera;

  /// No description provided for @openSettings.
  ///
  /// In en, this message translates to:
  /// **'Open settings'**
  String get openSettings;

  /// No description provided for @choosePhoto.
  ///
  /// In en, this message translates to:
  /// **'Choose a photo'**
  String get choosePhoto;

  /// No description provided for @trySamplePhoto.
  ///
  /// In en, this message translates to:
  /// **'Try a sample photo'**
  String get trySamplePhoto;

  /// No description provided for @samplePhoto.
  ///
  /// In en, this message translates to:
  /// **'Sample'**
  String get samplePhoto;

  /// No description provided for @photos.
  ///
  /// In en, this message translates to:
  /// **'Photos'**
  String get photos;

  /// No description provided for @takePhoto.
  ///
  /// In en, this message translates to:
  /// **'Take photo'**
  String get takePhoto;

  /// No description provided for @scannerFrameHint.
  ///
  /// In en, this message translates to:
  /// **'Fit one or two shelves in the frame'**
  String get scannerFrameHint;

  /// No description provided for @scannerAnalyzing.
  ///
  /// In en, this message translates to:
  /// **'Looking for ingredients'**
  String get scannerAnalyzing;

  /// No description provided for @scannerAnalyzingHint.
  ///
  /// In en, this message translates to:
  /// **'This can take up to half a minute.'**
  String get scannerAnalyzingHint;

  /// No description provided for @scannerReviewHint.
  ///
  /// In en, this message translates to:
  /// **'Untick anything that is wrong. Pinch the photo to zoom.'**
  String get scannerReviewHint;

  /// No description provided for @scannerSampleNotice.
  ///
  /// In en, this message translates to:
  /// **'Sample photo with labels we placed by hand. No scan was run.'**
  String get scannerSampleNotice;

  /// No description provided for @scannerSeen.
  ///
  /// In en, this message translates to:
  /// **'Recognised'**
  String get scannerSeen;

  /// No description provided for @scannerCheck.
  ///
  /// In en, this message translates to:
  /// **'Not sure, please check'**
  String get scannerCheck;

  /// No description provided for @scannerOwned.
  ///
  /// In en, this message translates to:
  /// **'Already in your kitchen'**
  String get scannerOwned;

  /// No description provided for @scannerUnknown.
  ///
  /// In en, this message translates to:
  /// **'Not in our list. Tap to choose'**
  String get scannerUnknown;

  /// No description provided for @scannerAddedByYou.
  ///
  /// In en, this message translates to:
  /// **'Added by you'**
  String get scannerAddedByYou;

  /// No description provided for @scannerAddMissing.
  ///
  /// In en, this message translates to:
  /// **'Add something we missed'**
  String get scannerAddMissing;

  /// No description provided for @scannerRetake.
  ///
  /// In en, this message translates to:
  /// **'New photo'**
  String get scannerRetake;

  /// No description provided for @scannerNothingSelected.
  ///
  /// In en, this message translates to:
  /// **'Nothing selected'**
  String get scannerNothingSelected;

  /// No description provided for @scannerEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No ingredients found'**
  String get scannerEmptyTitle;

  /// No description provided for @scannerEmptyMessage.
  ///
  /// In en, this message translates to:
  /// **'Try one shelf at a time, with more light.'**
  String get scannerEmptyMessage;

  /// No description provided for @scannerDoneMessage.
  ///
  /// In en, this message translates to:
  /// **'Want to see what you can cook with them?'**
  String get scannerDoneMessage;

  /// No description provided for @backToKitchen.
  ///
  /// In en, this message translates to:
  /// **'Back to my kitchen'**
  String get backToKitchen;

  /// No description provided for @scannerPickTitle.
  ///
  /// In en, this message translates to:
  /// **'Which ingredient is it?'**
  String get scannerPickTitle;

  /// No description provided for @scannerFailedTitle.
  ///
  /// In en, this message translates to:
  /// **'The scan didn\'t work'**
  String get scannerFailedTitle;

  /// No description provided for @scannerErrorNetwork.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t reach the scanner. Check your connection.'**
  String get scannerErrorNetwork;

  /// No description provided for @scannerErrorTimeout.
  ///
  /// In en, this message translates to:
  /// **'It took too long. Try again, or use a photo of a single shelf.'**
  String get scannerErrorTimeout;

  /// No description provided for @scannerErrorBusy.
  ///
  /// In en, this message translates to:
  /// **'The scanner is busy. Wait a minute and try again.'**
  String get scannerErrorBusy;

  /// No description provided for @scannerErrorResponse.
  ///
  /// In en, this message translates to:
  /// **'The scanner couldn\'t read this photo. Try another one.'**
  String get scannerErrorResponse;

  /// No description provided for @scannerKeyTitle.
  ///
  /// In en, this message translates to:
  /// **'Set up the scanner'**
  String get scannerKeyTitle;

  /// No description provided for @scannerKeyMessage.
  ///
  /// In en, this message translates to:
  /// **'Scanning needs a Gemini API key, free from aistudio.google.com. It stays on this phone.'**
  String get scannerKeyMessage;

  /// No description provided for @scannerKeyRejected.
  ///
  /// In en, this message translates to:
  /// **'Google did not accept this key. Check it and try again.'**
  String get scannerKeyRejected;

  /// No description provided for @scannerKeyLabel.
  ///
  /// In en, this message translates to:
  /// **'Gemini API key'**
  String get scannerKeyLabel;

  /// No description provided for @save.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get save;

  /// No description provided for @scannerConsentTitle.
  ///
  /// In en, this message translates to:
  /// **'Your photo leaves the phone'**
  String get scannerConsentTitle;

  /// No description provided for @scannerConsentMessage.
  ///
  /// In en, this message translates to:
  /// **'To recognise food, the photo is sent to Google Gemini. On its free plan Google may use it to improve its products, so keep people and documents out of the picture.'**
  String get scannerConsentMessage;

  /// No description provided for @agreeAndScan.
  ///
  /// In en, this message translates to:
  /// **'Send photo'**
  String get agreeAndScan;

  /// No description provided for @scannerFound.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 ingredient found} other{{count} ingredients found}}'**
  String scannerFound(int count);

  /// No description provided for @scannerAddCount.
  ///
  /// In en, this message translates to:
  /// **'Add {count} to my kitchen'**
  String scannerAddCount(int count);

  /// No description provided for @scannerDoneTitle.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 ingredient added} other{{count} ingredients added}}'**
  String scannerDoneTitle(int count);

  /// No description provided for @scannerChange.
  ///
  /// In en, this message translates to:
  /// **'Change {name}'**
  String scannerChange(String name);

  /// No description provided for @chefNotFound.
  ///
  /// In en, this message translates to:
  /// **'This chef is no longer here'**
  String get chefNotFound;

  /// No description provided for @aboutTab.
  ///
  /// In en, this message translates to:
  /// **'About'**
  String get aboutTab;

  /// No description provided for @followChef.
  ///
  /// In en, this message translates to:
  /// **'Follow'**
  String get followChef;

  /// No description provided for @followingChef.
  ///
  /// In en, this message translates to:
  /// **'Following'**
  String get followingChef;

  /// No description provided for @yourProfile.
  ///
  /// In en, this message translates to:
  /// **'This is you'**
  String get yourProfile;

  /// No description provided for @chefHasNoStory.
  ///
  /// In en, this message translates to:
  /// **'This chef hasn\'t written about themselves yet.'**
  String get chefHasNoStory;

  /// No description provided for @chefHasNoRecipes.
  ///
  /// In en, this message translates to:
  /// **'No recipes published yet'**
  String get chefHasNoRecipes;

  /// No description provided for @notificationsEmptyMessage.
  ///
  /// In en, this message translates to:
  /// **'New followers and likes on your recipes will show up here.'**
  String get notificationsEmptyMessage;

  /// No description provided for @timeJustNow.
  ///
  /// In en, this message translates to:
  /// **'Just now'**
  String get timeJustNow;

  /// No description provided for @unreadNotification.
  ///
  /// In en, this message translates to:
  /// **'Unread'**
  String get unreadNotification;

  /// No description provided for @myRecipesSignIn.
  ///
  /// In en, this message translates to:
  /// **'Sign in to publish and manage your recipes'**
  String get myRecipesSignIn;

  /// No description provided for @addRecipe.
  ///
  /// In en, this message translates to:
  /// **'Add a recipe'**
  String get addRecipe;

  /// No description provided for @editRecipe.
  ///
  /// In en, this message translates to:
  /// **'Edit recipe'**
  String get editRecipe;

  /// No description provided for @noOwnRecipesTitle.
  ///
  /// In en, this message translates to:
  /// **'You haven\'t added a recipe'**
  String get noOwnRecipesTitle;

  /// No description provided for @noOwnRecipesMessage.
  ///
  /// In en, this message translates to:
  /// **'Recipes you publish appear here, where you can edit or delete them.'**
  String get noOwnRecipesMessage;

  /// No description provided for @editRecipeNamed.
  ///
  /// In en, this message translates to:
  /// **'Edit {name}'**
  String editRecipeNamed(String name);

  /// No description provided for @deleteRecipeNamed.
  ///
  /// In en, this message translates to:
  /// **'Delete {name}'**
  String deleteRecipeNamed(String name);

  /// No description provided for @deleteRecipeTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete {name}?'**
  String deleteRecipeTitle(String name);

  /// No description provided for @deleteRecipeMessage.
  ///
  /// In en, this message translates to:
  /// **'It will disappear for everyone. This can\'t be undone.'**
  String get deleteRecipeMessage;

  /// No description provided for @recipeActionFailed.
  ///
  /// In en, this message translates to:
  /// **'That didn\'t work. Check your connection and try again.'**
  String get recipeActionFailed;

  /// No description provided for @recipeBasics.
  ///
  /// In en, this message translates to:
  /// **'About the recipe'**
  String get recipeBasics;

  /// No description provided for @recipeName.
  ///
  /// In en, this message translates to:
  /// **'Recipe name'**
  String get recipeName;

  /// No description provided for @recipeNameHint.
  ///
  /// In en, this message translates to:
  /// **'Chicken couscous'**
  String get recipeNameHint;

  /// No description provided for @recipeNameRequired.
  ///
  /// In en, this message translates to:
  /// **'Give the recipe a name'**
  String get recipeNameRequired;

  /// No description provided for @recipeDescription.
  ///
  /// In en, this message translates to:
  /// **'Description'**
  String get recipeDescription;

  /// No description provided for @recipeDescriptionHint.
  ///
  /// In en, this message translates to:
  /// **'What makes it good?'**
  String get recipeDescriptionHint;

  /// No description provided for @recipeDescriptionRequired.
  ///
  /// In en, this message translates to:
  /// **'Describe the recipe in a sentence'**
  String get recipeDescriptionRequired;

  /// No description provided for @recipePhotoOptional.
  ///
  /// In en, this message translates to:
  /// **'Photo (optional)'**
  String get recipePhotoOptional;

  /// No description provided for @uploadingPhoto.
  ///
  /// In en, this message translates to:
  /// **'Uploading'**
  String get uploadingPhoto;

  /// No description provided for @removePhoto.
  ///
  /// In en, this message translates to:
  /// **'Remove photo'**
  String get removePhoto;

  /// No description provided for @photoUploadFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t upload the photo. Check your connection and try again.'**
  String get photoUploadFailed;

  /// No description provided for @recipeTimeAndServings.
  ///
  /// In en, this message translates to:
  /// **'Time and servings'**
  String get recipeTimeAndServings;

  /// No description provided for @prepMinutes.
  ///
  /// In en, this message translates to:
  /// **'Prep (min)'**
  String get prepMinutes;

  /// No description provided for @cookMinutes.
  ///
  /// In en, this message translates to:
  /// **'Cooking (min)'**
  String get cookMinutes;

  /// No description provided for @wholeNumberRequired.
  ///
  /// In en, this message translates to:
  /// **'Enter a number'**
  String get wholeNumberRequired;

  /// No description provided for @addIngredientRow.
  ///
  /// In en, this message translates to:
  /// **'Add ingredient'**
  String get addIngredientRow;

  /// No description provided for @ingredientRowHint.
  ///
  /// In en, this message translates to:
  /// **'2 cups flour'**
  String get ingredientRowHint;

  /// No description provided for @removeIngredientRow.
  ///
  /// In en, this message translates to:
  /// **'Remove ingredient {number}'**
  String removeIngredientRow(int number);

  /// No description provided for @addStep.
  ///
  /// In en, this message translates to:
  /// **'Add step'**
  String get addStep;

  /// No description provided for @stepHint.
  ///
  /// In en, this message translates to:
  /// **'What to do in this step'**
  String get stepHint;

  /// No description provided for @removeStep.
  ///
  /// In en, this message translates to:
  /// **'Remove step {number}'**
  String removeStep(int number);

  /// No description provided for @tagsOptional.
  ///
  /// In en, this message translates to:
  /// **'Tags (optional)'**
  String get tagsOptional;

  /// No description provided for @tagHint.
  ///
  /// In en, this message translates to:
  /// **'Vegetarian'**
  String get tagHint;

  /// No description provided for @addTag.
  ///
  /// In en, this message translates to:
  /// **'Add tag'**
  String get addTag;

  /// No description provided for @ingredientRequired.
  ///
  /// In en, this message translates to:
  /// **'Add at least one ingredient'**
  String get ingredientRequired;

  /// No description provided for @stepRequired.
  ///
  /// In en, this message translates to:
  /// **'Add at least one step'**
  String get stepRequired;

  /// No description provided for @publishRecipe.
  ///
  /// In en, this message translates to:
  /// **'Publish recipe'**
  String get publishRecipe;

  /// No description provided for @recipePublished.
  ///
  /// In en, this message translates to:
  /// **'Recipe published'**
  String get recipePublished;

  /// No description provided for @recipeUpdated.
  ///
  /// In en, this message translates to:
  /// **'Changes saved'**
  String get recipeUpdated;

  /// No description provided for @discardChangesTitle.
  ///
  /// In en, this message translates to:
  /// **'Leave without saving?'**
  String get discardChangesTitle;

  /// No description provided for @discardChangesMessage.
  ///
  /// In en, this message translates to:
  /// **'What you typed will be lost.'**
  String get discardChangesMessage;

  /// No description provided for @keepEditing.
  ///
  /// In en, this message translates to:
  /// **'Keep editing'**
  String get keepEditing;

  /// No description provided for @discard.
  ///
  /// In en, this message translates to:
  /// **'Leave'**
  String get discard;

  /// No description provided for @verifyEmailTitle.
  ///
  /// In en, this message translates to:
  /// **'Check your email'**
  String get verifyEmailTitle;

  /// No description provided for @verifyEmailMessage.
  ///
  /// In en, this message translates to:
  /// **'Enter the code we sent to {email}.'**
  String verifyEmailMessage(String email);

  /// No description provided for @verificationCode.
  ///
  /// In en, this message translates to:
  /// **'Verification code'**
  String get verificationCode;

  /// No description provided for @verifyAction.
  ///
  /// In en, this message translates to:
  /// **'Verify'**
  String get verifyAction;

  /// No description provided for @codeRequired.
  ///
  /// In en, this message translates to:
  /// **'Enter the code from the email'**
  String get codeRequired;

  /// No description provided for @codeRejected.
  ///
  /// In en, this message translates to:
  /// **'That code didn\'t work. Check it, or ask for a new one.'**
  String get codeRejected;

  /// No description provided for @emailVerified.
  ///
  /// In en, this message translates to:
  /// **'Email verified. You can sign in now.'**
  String get emailVerified;

  /// No description provided for @resendCode.
  ///
  /// In en, this message translates to:
  /// **'Send a new code'**
  String get resendCode;

  /// No description provided for @resendCodeIn.
  ///
  /// In en, this message translates to:
  /// **'New code in {seconds} s'**
  String resendCodeIn(int seconds);

  /// No description provided for @codeResent.
  ///
  /// In en, this message translates to:
  /// **'New code sent'**
  String get codeResent;

  /// No description provided for @codeResendFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t send a new code. Try again in a moment.'**
  String get codeResendFailed;

  /// No description provided for @emailNotVerified.
  ///
  /// In en, this message translates to:
  /// **'Your email isn\'t verified yet. We sent a new code.'**
  String get emailNotVerified;

  /// No description provided for @changePhoto.
  ///
  /// In en, this message translates to:
  /// **'Change photo'**
  String get changePhoto;

  /// No description provided for @showPassword.
  ///
  /// In en, this message translates to:
  /// **'Show password'**
  String get showPassword;

  /// No description provided for @hidePassword.
  ///
  /// In en, this message translates to:
  /// **'Hide password'**
  String get hidePassword;

  /// No description provided for @previousPage.
  ///
  /// In en, this message translates to:
  /// **'Previous page'**
  String get previousPage;

  /// No description provided for @nextPage.
  ///
  /// In en, this message translates to:
  /// **'Next page'**
  String get nextPage;

  /// No description provided for @startCooking.
  ///
  /// In en, this message translates to:
  /// **'Cook hands-free'**
  String get startCooking;

  /// No description provided for @muteSteps.
  ///
  /// In en, this message translates to:
  /// **'Stop reading steps aloud'**
  String get muteSteps;

  /// No description provided for @readStepsAloud.
  ///
  /// In en, this message translates to:
  /// **'Read steps aloud'**
  String get readStepsAloud;

  /// No description provided for @listeningHint.
  ///
  /// In en, this message translates to:
  /// **'Say next, back or repeat'**
  String get listeningHint;

  /// No description provided for @listeningSoon.
  ///
  /// In en, this message translates to:
  /// **'Reading…'**
  String get listeningSoon;

  /// No description provided for @useVoice.
  ///
  /// In en, this message translates to:
  /// **'Use my voice'**
  String get useVoice;

  /// No description provided for @previousStep.
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get previousStep;

  /// No description provided for @nextStep.
  ///
  /// In en, this message translates to:
  /// **'Next'**
  String get nextStep;

  /// No description provided for @finishCooking.
  ///
  /// In en, this message translates to:
  /// **'Finish'**
  String get finishCooking;

  /// No description provided for @microphoneUnavailable.
  ///
  /// In en, this message translates to:
  /// **'The microphone is not available. Allow it in the phone settings, or use the buttons.'**
  String get microphoneUnavailable;

  /// No description provided for @stepOf.
  ///
  /// In en, this message translates to:
  /// **'Step {step} of {total}'**
  String stepOf(int step, int total);

  /// No description provided for @makeItYours.
  ///
  /// In en, this message translates to:
  /// **'Make it yours'**
  String get makeItYours;

  /// No description provided for @textSizeTitle.
  ///
  /// In en, this message translates to:
  /// **'Text size'**
  String get textSizeTitle;

  /// No description provided for @textNormal.
  ///
  /// In en, this message translates to:
  /// **'Normal'**
  String get textNormal;

  /// No description provided for @textLarge.
  ///
  /// In en, this message translates to:
  /// **'Large'**
  String get textLarge;

  /// No description provided for @textVeryLarge.
  ///
  /// In en, this message translates to:
  /// **'Very large'**
  String get textVeryLarge;

  /// No description provided for @highContrast.
  ///
  /// In en, this message translates to:
  /// **'High contrast'**
  String get highContrast;

  /// No description provided for @highContrastDetail.
  ///
  /// In en, this message translates to:
  /// **'Darker text and clearer borders'**
  String get highContrastDetail;

  /// No description provided for @lessMovement.
  ///
  /// In en, this message translates to:
  /// **'Less movement'**
  String get lessMovement;

  /// No description provided for @lessMovementDetail.
  ///
  /// In en, this message translates to:
  /// **'Stops screen animations'**
  String get lessMovementDetail;

  /// No description provided for @timerFlash.
  ///
  /// In en, this message translates to:
  /// **'Flash when a timer ends'**
  String get timerFlash;

  /// No description provided for @timerFlashDetail.
  ///
  /// In en, this message translates to:
  /// **'A slow flash, useful if you cannot hear the alert'**
  String get timerFlashDetail;

  /// No description provided for @startTimer.
  ///
  /// In en, this message translates to:
  /// **'Start {minutes} min timer'**
  String startTimer(int minutes);

  /// No description provided for @timerRunning.
  ///
  /// In en, this message translates to:
  /// **'{time} left. Tap to cancel'**
  String timerRunning(String time);

  /// No description provided for @timerDone.
  ///
  /// In en, this message translates to:
  /// **'Time is up. Tap to stop'**
  String get timerDone;

  /// No description provided for @orUse.
  ///
  /// In en, this message translates to:
  /// **'Or use: {swap}'**
  String orUse(String swap);

  /// No description provided for @addToShopping.
  ///
  /// In en, this message translates to:
  /// **'Add {count} to shopping list'**
  String addToShopping(int count);

  /// No description provided for @addedToShopping.
  ///
  /// In en, this message translates to:
  /// **'Added to your shopping list'**
  String get addedToShopping;

  /// No description provided for @viewList.
  ///
  /// In en, this message translates to:
  /// **'View'**
  String get viewList;

  /// No description provided for @shoppingList.
  ///
  /// In en, this message translates to:
  /// **'Shopping list'**
  String get shoppingList;

  /// No description provided for @shoppingEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'Nothing to buy'**
  String get shoppingEmptyTitle;

  /// No description provided for @shoppingEmptyMessage.
  ///
  /// In en, this message translates to:
  /// **'Missing ingredients from a recipe can be added here.'**
  String get shoppingEmptyMessage;

  /// No description provided for @addByVoice.
  ///
  /// In en, this message translates to:
  /// **'Add by voice'**
  String get addByVoice;

  /// No description provided for @stopListening.
  ///
  /// In en, this message translates to:
  /// **'Stop listening'**
  String get stopListening;

  /// No description provided for @sayIngredients.
  ///
  /// In en, this message translates to:
  /// **'Say what you have, such as eggs and milk'**
  String get sayIngredients;

  /// No description provided for @ingredientAdded.
  ///
  /// In en, this message translates to:
  /// **'{name} added'**
  String ingredientAdded(String name);

  /// No description provided for @levelEasy.
  ///
  /// In en, this message translates to:
  /// **'Easy'**
  String get levelEasy;

  /// No description provided for @levelMedium.
  ///
  /// In en, this message translates to:
  /// **'Medium'**
  String get levelMedium;

  /// No description provided for @levelTakesCare.
  ///
  /// In en, this message translates to:
  /// **'Takes care'**
  String get levelTakesCare;

  /// No description provided for @levelLabel.
  ///
  /// In en, this message translates to:
  /// **'Level'**
  String get levelLabel;

  /// No description provided for @avoidTitle.
  ///
  /// In en, this message translates to:
  /// **'Foods to avoid'**
  String get avoidTitle;

  /// No description provided for @avoidDetail.
  ///
  /// In en, this message translates to:
  /// **'Dishes that name these are hidden. Not an allergy check: read your labels.'**
  String get avoidDetail;

  /// No description provided for @avoidMeat.
  ///
  /// In en, this message translates to:
  /// **'Meat'**
  String get avoidMeat;

  /// No description provided for @avoidPoultry.
  ///
  /// In en, this message translates to:
  /// **'Poultry'**
  String get avoidPoultry;

  /// No description provided for @avoidFish.
  ///
  /// In en, this message translates to:
  /// **'Fish and seafood'**
  String get avoidFish;

  /// No description provided for @avoidEggs.
  ///
  /// In en, this message translates to:
  /// **'Eggs'**
  String get avoidEggs;

  /// No description provided for @avoidDairy.
  ///
  /// In en, this message translates to:
  /// **'Dairy'**
  String get avoidDairy;

  /// No description provided for @avoidNuts.
  ///
  /// In en, this message translates to:
  /// **'Nuts'**
  String get avoidNuts;

  /// No description provided for @avoidGluten.
  ///
  /// In en, this message translates to:
  /// **'Gluten'**
  String get avoidGluten;

  /// No description provided for @useSoonTitle.
  ///
  /// In en, this message translates to:
  /// **'Tap what you need to use soon'**
  String get useSoonTitle;

  /// No description provided for @simpleLayout.
  ///
  /// In en, this message translates to:
  /// **'Simple layout'**
  String get simpleLayout;

  /// No description provided for @simpleLayoutDetail.
  ///
  /// In en, this message translates to:
  /// **'Only what you need, with bigger pictures'**
  String get simpleLayoutDetail;

  /// No description provided for @expertCook.
  ///
  /// In en, this message translates to:
  /// **'Expert cook'**
  String get expertCook;

  /// No description provided for @expertCookDetail.
  ///
  /// In en, this message translates to:
  /// **'Hide the word meanings while cooking'**
  String get expertCookDetail;

  /// No description provided for @waveControl.
  ///
  /// In en, this message translates to:
  /// **'Wave to control'**
  String get waveControl;

  /// No description provided for @waveControlDetail.
  ///
  /// In en, this message translates to:
  /// **'While cooking, pass a hand over the front camera for the next step'**
  String get waveControlDetail;

  /// No description provided for @waveOn.
  ///
  /// In en, this message translates to:
  /// **'Pass your hand over the camera for the next step'**
  String get waveOn;

  /// No description provided for @waveUnavailable.
  ///
  /// In en, this message translates to:
  /// **'The camera is not available for hand control.'**
  String get waveUnavailable;

  /// No description provided for @askChefKit.
  ///
  /// In en, this message translates to:
  /// **'Ask ChefKit'**
  String get askChefKit;

  /// No description provided for @askHint.
  ///
  /// In en, this message translates to:
  /// **'Ask about this dish'**
  String get askHint;

  /// No description provided for @askSend.
  ///
  /// In en, this message translates to:
  /// **'Send'**
  String get askSend;

  /// No description provided for @askPrivacy.
  ///
  /// In en, this message translates to:
  /// **'Your question and this recipe are sent to the ChefKit server, which asks the AI service Groq. Answers can be wrong, so check anything about allergies or food safety.'**
  String get askPrivacy;

  /// No description provided for @askFailed.
  ///
  /// In en, this message translates to:
  /// **'No answer came back. Please try again.'**
  String get askFailed;

  /// No description provided for @askOffline.
  ///
  /// In en, this message translates to:
  /// **'No connection to ChefKit. Check your internet and try again.'**
  String get askOffline;

  /// No description provided for @askUnavailable.
  ///
  /// In en, this message translates to:
  /// **'The cooking assistant is not available right now.'**
  String get askUnavailable;

  /// No description provided for @askBusy.
  ///
  /// In en, this message translates to:
  /// **'Too many questions right now. Wait a moment, then try again.'**
  String get askBusy;

  /// No description provided for @askRetry.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get askRetry;

  /// No description provided for @askThinking.
  ///
  /// In en, this message translates to:
  /// **'Waiting for the answer'**
  String get askThinking;

  /// No description provided for @askSpeak.
  ///
  /// In en, this message translates to:
  /// **'Ask by voice'**
  String get askSpeak;

  /// No description provided for @askStopListening.
  ///
  /// In en, this message translates to:
  /// **'Stop listening'**
  String get askStopListening;

  /// No description provided for @askStopReading.
  ///
  /// In en, this message translates to:
  /// **'Stop reading the answer'**
  String get askStopReading;

  /// No description provided for @askMicUnavailable.
  ///
  /// In en, this message translates to:
  /// **'The microphone is not available. Allow it in the phone settings, or type your question.'**
  String get askMicUnavailable;

  /// No description provided for @heroTitle.
  ///
  /// In en, this message translates to:
  /// **'Cook like a master chef'**
  String get heroTitle;

  /// No description provided for @heroText.
  ///
  /// In en, this message translates to:
  /// **'Tap what you have. ChefKit finds the dish, then cooks it with you.'**
  String get heroText;

  /// No description provided for @heroAction.
  ///
  /// In en, this message translates to:
  /// **'Find my dish'**
  String get heroAction;

  /// No description provided for @recommendedChefs.
  ///
  /// In en, this message translates to:
  /// **'Recommended Chefs'**
  String get recommendedChefs;

  /// No description provided for @searchChefs.
  ///
  /// In en, this message translates to:
  /// **'Search chefs'**
  String get searchChefs;

  /// No description provided for @noChefsYet.
  ///
  /// In en, this message translates to:
  /// **'No chefs yet'**
  String get noChefsYet;

  /// No description provided for @moreRecipes.
  ///
  /// In en, this message translates to:
  /// **'More to Explore'**
  String get moreRecipes;

  /// No description provided for @endOfRecipes.
  ///
  /// In en, this message translates to:
  /// **'You have seen them all'**
  String get endOfRecipes;

  /// No description provided for @categoryBreakfast.
  ///
  /// In en, this message translates to:
  /// **'Breakfast'**
  String get categoryBreakfast;

  /// No description provided for @categoryChicken.
  ///
  /// In en, this message translates to:
  /// **'Chicken'**
  String get categoryChicken;

  /// No description provided for @categoryVegetables.
  ///
  /// In en, this message translates to:
  /// **'Vegetables'**
  String get categoryVegetables;

  /// No description provided for @categoryDesserts.
  ///
  /// In en, this message translates to:
  /// **'Desserts'**
  String get categoryDesserts;

  /// No description provided for @categoryBreads.
  ///
  /// In en, this message translates to:
  /// **'Breads'**
  String get categoryBreads;

  /// No description provided for @categoryHealthy.
  ///
  /// In en, this message translates to:
  /// **'Healthy'**
  String get categoryHealthy;

  /// No description provided for @categoryAlgerian.
  ///
  /// In en, this message translates to:
  /// **'Algerian Dishes'**
  String get categoryAlgerian;

  /// No description provided for @categoryAsian.
  ///
  /// In en, this message translates to:
  /// **'Asian Dishes'**
  String get categoryAsian;

  /// No description provided for @todaysPick.
  ///
  /// In en, this message translates to:
  /// **'Today\'s pick'**
  String get todaysPick;

  /// No description provided for @tipOfTheDay.
  ///
  /// In en, this message translates to:
  /// **'Tip of the day'**
  String get tipOfTheDay;

  /// No description provided for @surpriseMe.
  ///
  /// In en, this message translates to:
  /// **'Surprise me'**
  String get surpriseMe;

  /// No description provided for @surpriseMeHint.
  ///
  /// In en, this message translates to:
  /// **'Open a recipe picked at random'**
  String get surpriseMeHint;

  /// No description provided for @tipSalt.
  ///
  /// In en, this message translates to:
  /// **'Salt pasta water until it tastes like a light soup.'**
  String get tipSalt;

  /// No description provided for @tipRest.
  ///
  /// In en, this message translates to:
  /// **'Let meat rest a few minutes before cutting, so it stays juicy.'**
  String get tipRest;

  /// No description provided for @tipHotPan.
  ///
  /// In en, this message translates to:
  /// **'Heat the pan before adding food to get a golden crust.'**
  String get tipHotPan;

  /// No description provided for @tipRead.
  ///
  /// In en, this message translates to:
  /// **'Read the whole recipe once before you start cooking.'**
  String get tipRead;

  /// No description provided for @tipHerbs.
  ///
  /// In en, this message translates to:
  /// **'Add soft herbs at the end so they keep their taste.'**
  String get tipHerbs;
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
      <String>['ar', 'en', 'fr'].contains(locale.languageCode);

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
    case 'fr':
      return AppLocalizationsFr();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
