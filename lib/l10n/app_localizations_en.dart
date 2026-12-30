// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'Chef Kit';

  @override
  String get discoverRecipes => 'Discover Recipes';

  @override
  String get findYourNextFavoriteMeal => 'Find your next favorite meal';

  @override
  String get searchRecipesOrChefs => 'Search Recipes or Chefs';

  @override
  String get chefs => 'Chefs';

  @override
  String get hotRecipes => 'Hot Recipes';

  @override
  String get seasonalDelights => 'Seasonal Delights';

  @override
  String get seeAll => 'See all';

  @override
  String servings(String count) {
    return '$count servings';
  }

  @override
  String calories(String count) {
    return '$count Kcal';
  }

  @override
  String recipeDetailsFor(String name) {
    return 'Recipe details for $name';
  }

  @override
  String minutes(String count) {
    return '$count min';
  }

  @override
  String error(String message) {
    return 'Error: $message';
  }

  @override
  String get allChefs => 'All Chefs';

  @override
  String get superHot => 'Super Hot';

  @override
  String get total => 'Total';

  @override
  String get superHotChefs => 'Super Hot Chefs';

  @override
  String get trendingChefsSubtitle => 'The most trending chefs right now';

  @override
  String paginationInfo(int currentPage, int totalPages, int chefCount) {
    return 'Page $currentPage of $totalPages • $chefCount chefs';
  }

  @override
  String get recipesStat => 'recipes';

  @override
  String get trendingStat => 'trending';

  @override
  String get favoritesStat => 'favorites';

  @override
  String get filterAll => 'All';

  @override
  String get filterTrending => 'Trending';

  @override
  String get filterTraditional => 'Traditional';

  @override
  String get filterSoup => 'Soup';

  @override
  String get filterQuick => 'Quick';

  @override
  String get hotBadge => 'HOT';

  @override
  String get seasonalDelightsTitle => 'Seasonal Delights';

  @override
  String get freshThisSeason => 'Fresh This Season';

  @override
  String get seasonalDescription =>
      'Discover recipes perfect for the current season';

  @override
  String get seasonSpring => 'Spring';

  @override
  String get seasonSummer => 'Summer';

  @override
  String get seasonAutumn => 'Autumn';

  @override
  String get seasonWinter => 'Winter';

  @override
  String seasonalRecipesCount(int count, String season) {
    return '$count $season recipes';
  }

  @override
  String get notificationsTitle => 'Notifications';

  @override
  String get markAllRead => 'Mark all read';

  @override
  String get noNotifications => 'No notifications yet';

  @override
  String get notificationNewRecipeTitle => 'New Recipe Posted!';

  @override
  String get notificationNewRecipeMessage =>
      'Chef Gordon posted a new Beef Wellington recipe';

  @override
  String get notificationRecipeLikedTitle => 'Recipe Liked';

  @override
  String get notificationRecipeLikedMessage =>
      'Sarah liked your Mahjouba recipe';

  @override
  String get notificationNewFollowerTitle => 'New Follower';

  @override
  String get notificationNewFollowerMessage =>
      'Chef Jamie started following you';

  @override
  String get notificationCommentTitle => 'Comment on Recipe';

  @override
  String get notificationCommentMessage =>
      'Mike commented on your Couscous recipe: \"Looks delicious!\"';

  @override
  String get notificationChallengeTitle => 'Weekly Challenge';

  @override
  String get notificationChallengeMessage =>
      'New weekly cooking challenge is now available!';

  @override
  String get notificationSavedTitle => 'Recipe Saved';

  @override
  String get notificationSavedMessage =>
      'Your Tajine recipe was saved by 15 people this week';

  @override
  String get notificationTrendingTitle => 'Trending Recipe';

  @override
  String get notificationTrendingMessage =>
      'Your Chorba recipe is trending! 🔥';

  @override
  String get notificationAchievementTitle => 'New Achievement';

  @override
  String get notificationAchievementMessage =>
      'Congratulations! You unlocked \"Master Chef\" badge';

  @override
  String get notificationRecipeDayTitle => 'Recipe of the Day';

  @override
  String get notificationRecipeDayMessage =>
      'Your Barkoukes was featured as Recipe of the Day!';

  @override
  String get notificationIngredientTitle => 'Ingredient Alert';

  @override
  String get notificationIngredientMessage =>
      'Paprika is running low in your inventory';

  @override
  String timeMinAgo(int count) {
    return '$count min ago';
  }

  @override
  String timeHourAgo(int count) {
    return '$count hour ago';
  }

  @override
  String timeHoursAgo(int count) {
    return '$count hours ago';
  }

  @override
  String timeDayAgo(int count) {
    return '$count day ago';
  }

  @override
  String timeDaysAgo(int count) {
    return '$count days ago';
  }

  @override
  String get inventoryTitle => 'My Inventory';

  @override
  String get inventorySubtitle => 'Manage your ingredients';

  @override
  String get availableIngredientsTitle => 'Available Ingredients';

  @override
  String get availableIngredientsSubtitle => 'Your current pantry items';

  @override
  String availableCount(int count) {
    return '$count Available';
  }

  @override
  String totalItemsCount(int count) {
    return '$count Total Items';
  }

  @override
  String get showLess => 'Show less';

  @override
  String get showMore => 'Show more';

  @override
  String get browseIngredientsTitle => 'Browse all the ingredients';

  @override
  String get browseIngredientsSubtitle => 'Find what you need?';

  @override
  String get ingredientTypeAll => 'All';

  @override
  String get ingredientTypeProtein => 'Protein';

  @override
  String get ingredientTypeVegetables => 'Vegetables';

  @override
  String get ingredientTypeSpices => 'Spices';

  @override
  String get ingredientTypeFruits => 'Fruits';

  @override
  String get favouritesTitle => 'Favourites';

  @override
  String get favouritesSubtitle => 'Find Your Saved Recipes';

  @override
  String get noFavouritesYet => 'No Favourites Yet';

  @override
  String get noFavouritesMessage =>
      'Explore the app and save your favourite recipes!';

  @override
  String get noSavedItems => 'No saved items currently exist';

  @override
  String get noMatchingRecipes => 'No matching recipes';

  @override
  String get tryDifferentSearch => 'Try a different search term';

  @override
  String get startSavingRecipes => 'Start saving recipes to see them here!';

  @override
  String get searchYourRecipes => 'Search Your Recipes...';

  @override
  String get categoriesTitle => 'Categories';

  @override
  String get searchIngredient => 'Search ingredient...';

  @override
  String get profileTitle => 'Profile';

  @override
  String get profileSubtitle => 'Manage your account';

  @override
  String get notLoggedIn => 'Not logged in';

  @override
  String get goToLogin => 'Go to Login';

  @override
  String get errorLoadingProfile => 'Error loading profile';

  @override
  String get retry => 'Retry';

  @override
  String get noProfileData => 'No profile data';

  @override
  String get recipesCount => 'Recipes';

  @override
  String get followingCount => 'Following';

  @override
  String get followersCount => 'Followers';

  @override
  String get chefsCorner => 'Chef\'s Corner';

  @override
  String get myRecipes => 'My Recipes';

  @override
  String get general => 'General';

  @override
  String get personalInfo => 'Personal Info';

  @override
  String get security => 'Security';

  @override
  String get preferences => 'Preferences';

  @override
  String get credits => 'Credits';

  @override
  String get creditsDrawings => 'Drawings';

  @override
  String get creditsDrawingsBody =>
      'Open Doodles by Pablo Stanley, public domain (CC0). Recoloured for ChefKit.';

  @override
  String get creditsPhotos => 'Dish photos';

  @override
  String get creditsPhotosNote => 'Cropped and resized for ChefKit.';

  @override
  String get openSourceLicences => 'Open-source licences';

  @override
  String get language => 'Language';

  @override
  String get darkMode => 'Dark Mode';

  @override
  String get logOut => 'Log Out';

  @override
  String get english => 'English';

  @override
  String get french => 'French';

  @override
  String get arabic => 'Arabic';

  @override
  String get securityTitle => 'Security';

  @override
  String get accountSecurity => 'Account Security';

  @override
  String get accountSecuritySubtitle =>
      'Manage how you sign in and keep your account protected.';

  @override
  String get changeEmail => 'Change email';

  @override
  String get changeEmailSubtitle =>
      'We will send a six-digit code to your new address to confirm the switch.';

  @override
  String get newEmailAddress => 'New email address';

  @override
  String get enterOtp => 'Enter OTP';

  @override
  String get sendCode => 'Send code';

  @override
  String get confirmChange => 'Confirm change';

  @override
  String get editEmailInput => 'Edit email input';

  @override
  String get updatePassword => 'Update password';

  @override
  String get updatePasswordSubtitle =>
      'Your password must include at least eight characters. We will confirm with a code sent to your inbox.';

  @override
  String get currentPassword => 'Current password';

  @override
  String get newPassword => 'New password';

  @override
  String get passwordHelperText => 'Use at least 8 characters';

  @override
  String get confirmNewPassword => 'Confirm new password';

  @override
  String get editPasswordInputs => 'Edit password inputs';

  @override
  String get noEmailOnFile => 'No email on file';

  @override
  String get enterNewEmail => 'Please enter a new email address.';

  @override
  String get enterValidEmail => 'Enter a valid email address.';

  @override
  String get emailMatchesCurrent => 'New email matches your current email.';

  @override
  String otpSentTo(String email) {
    return 'OTP sent to $email. Check your inbox to continue.';
  }

  @override
  String get enterOtpSent => 'Enter the OTP code sent to your new email.';

  @override
  String get otpLengthError => 'OTP codes are 6 digits.';

  @override
  String get emailUpdatedSuccess => 'Email updated successfully.';

  @override
  String get completePasswordFields => 'Complete all password fields.';

  @override
  String get passwordLengthError =>
      'Use at least 8 characters for your new password.';

  @override
  String get passwordsDoNotMatch =>
      'New password and confirmation do not match.';

  @override
  String get passwordMustDiffer =>
      'New password must differ from the current password.';

  @override
  String get otpSentEmail =>
      'OTP sent to your email. Enter it to confirm the password update.';

  @override
  String get provideOtpAndPassword =>
      'Provide both the OTP code and new password.';

  @override
  String get passwordUpdatedSuccess =>
      'Password updated successfully. Use your new password next time you sign in.';

  @override
  String get somethingWentWrong => 'Something went wrong.';

  @override
  String get navDiscovery => 'Discovery';

  @override
  String get navInventory => 'Inventory';

  @override
  String get navFavorite => 'Favorite';

  @override
  String get navProfile => 'Profile';

  @override
  String get allSaved => 'All Saved';

  @override
  String get recipeSingular => 'recipe';

  @override
  String get recipePlural => 'recipes';

  @override
  String get loadingAnalyzing => 'Analyzing your ingredients...';

  @override
  String get loadingSearching => 'Searching recipes...';

  @override
  String get loadingMatching => 'Matching...';

  @override
  String get loadingFinding => 'Finding perfect recipes...';

  @override
  String get findingRecipes => 'Finding Recipes';

  @override
  String get recipeResultsTitle => 'Recipe Results';

  @override
  String recipesFound(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count recipes found',
      one: '1 recipe found',
      zero: 'No recipes found',
    );
    return '$_temp0';
  }

  @override
  String get yourIngredients => 'Your Ingredients:';

  @override
  String get yourSelectedIngredients => 'Your Selected Ingredients:';

  @override
  String get recipesYouCanMake => 'Recipes You Can Make';

  @override
  String get sortedByMatch => 'Sorted by ingredient match';

  @override
  String get caloriesLabel => 'Calories';

  @override
  String get servingsLabel => 'Servings';

  @override
  String get ingredients => 'Ingredients';

  @override
  String itemsCount(int count) {
    return '$count items';
  }

  @override
  String get instructions => 'Instructions';

  @override
  String stepsCount(int count) {
    return '$count steps';
  }

  @override
  String get personalInfoTitle => 'Personal Info';

  @override
  String get fullNameLabel => 'Full Name';

  @override
  String get bioLabel => 'Bio';

  @override
  String get storyLabel => 'Story';

  @override
  String get specialtiesLabel => 'Specialities';

  @override
  String get addSpecialtyHint => 'Add speciality';

  @override
  String get saveChanges => 'Save Changes';

  @override
  String get fullNameEmptyError => 'Full Name cannot be empty';

  @override
  String profileUpdateError(String error) {
    return 'Failed to update profile: $error';
  }

  @override
  String get profileUpdateSuccess => 'Personal info updated';

  @override
  String get noRecipesFound => 'No recipes found';

  @override
  String get connectionIssue => 'Connection issue';

  @override
  String get connectionIssueMessage =>
      'Please check your connection and try again';

  @override
  String get generateRecipe => 'Generate Recipe';

  @override
  String get cookingDuration => 'Cooking Duration';

  @override
  String get availableIngredients => 'Available Ingredients';

  @override
  String get cancel => 'Cancel';

  @override
  String get proceed => 'Proceed';

  @override
  String get loginRequiredTitle => 'Login Required';

  @override
  String get loginRequiredMessage => 'Sign up or log in to use this feature';

  @override
  String get signUp => 'Sign Up';

  @override
  String get loginRequiredFavorites => 'Sign up to save your favorite recipes';

  @override
  String get loginRequiredFollow => 'Sign up to follow chefs';

  @override
  String get guestProfileMessage => 'Sign up to unlock all features';

  @override
  String get continueAsGuest => 'Continue as Guest';

  @override
  String get loginRequiredNotifications => 'Sign up to see your notifications';

  @override
  String get signIn => 'Sign In';

  @override
  String get welcomeBack => 'Welcome Back';

  @override
  String get signInSubtitle => 'Sign in to continue your culinary journey';

  @override
  String get emailAddress => 'Email Address';

  @override
  String get password => 'Password';

  @override
  String get forgotPassword => 'Forgot Password?';

  @override
  String get dontHaveAccount => 'Don\'t have an account? ';

  @override
  String get createAccount => 'Create Account';

  @override
  String get joinUsSubtitle => 'Join us to start cooking';

  @override
  String get fullName => 'Full Name';

  @override
  String get scannerModelTitle => 'Where to scan';

  @override
  String get scannerModelOnline => 'Online (Gemini)';

  @override
  String get scannerModelOnlineDetail =>
      'More accurate. Needs your key and sends the photo to Google.';

  @override
  String get scannerModelDevice => 'On this phone';

  @override
  String get scannerModelDeviceDetail =>
      'Private and works offline. Knows 65 foods and misses many.';

  @override
  String get continueWithGoogle => 'Continue with Google';

  @override
  String get whatIsYourName => 'What\'s your name?';

  @override
  String get confirmPassword => 'Confirm Password';

  @override
  String get alreadyHaveAccount => 'Already have an account? ';

  @override
  String get addIngredient => 'Add';

  @override
  String get deleteIngredient => 'Delete';

  @override
  String durationHours(int hours) {
    return '$hours h';
  }

  @override
  String durationHoursMinutes(int hours, int minutes) {
    return '$hours h $minutes min';
  }

  @override
  String get navCook => 'Cook';

  @override
  String get clearSearch => 'Clear search';

  @override
  String get back => 'Back';

  @override
  String get offlineRecipesTitle => 'Showing recipes saved in the app';

  @override
  String get offlineRecipesMessage =>
      'The ChefKit server can\'t be reached, so chefs and new recipes are missing.';

  @override
  String get quickRecipes => 'Quick Recipes';

  @override
  String get allRecipes => 'All Recipes';

  @override
  String get recipesSection => 'Recipes';

  @override
  String saveRecipe(String name) {
    return 'Save $name';
  }

  @override
  String unsaveRecipe(String name) {
    return 'Remove $name from favourites';
  }

  @override
  String get favoriteSyncFailed =>
      'Couldn\'t update your favourites. Check your connection and try again.';

  @override
  String ownedOfTotal(int owned, int total) {
    return 'You have $owned of $total';
  }

  @override
  String allIngredientsTab(int count) {
    return 'All ($count)';
  }

  @override
  String pantryTab(int count) {
    return 'In my kitchen ($count)';
  }

  @override
  String get pantryEmptyTitle => 'Nothing in your kitchen yet';

  @override
  String get pantryEmptyMessage =>
      'Tap the ingredients you have at home. ChefKit uses them to find recipes.';

  @override
  String get chooseIngredients => 'Choose ingredients';

  @override
  String ingredientRemoved(String name) {
    return '$name removed';
  }

  @override
  String get undo => 'Undo';

  @override
  String addIngredientNamed(String name) {
    return 'Add $name';
  }

  @override
  String removeIngredientNamed(String name) {
    return 'Remove $name';
  }

  @override
  String noResultsFor(String query) {
    return 'No results for \"$query\"';
  }

  @override
  String get ingredientNotFoundHint =>
      'Check the spelling, or look through all categories.';

  @override
  String get showAll => 'Show all';

  @override
  String get cookTitle => 'What can I cook?';

  @override
  String get timeAvailable => 'Time you have';

  @override
  String get anyTime => 'Any';

  @override
  String ingredientsToUse(int selected, int total) {
    return 'Ingredients to use ($selected of $total)';
  }

  @override
  String get selectAll => 'Select all';

  @override
  String get clearAll => 'Clear all';

  @override
  String get findRecipes => 'Find recipes';

  @override
  String get selectIngredientHint => 'Select at least one ingredient.';

  @override
  String comparingRecipes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Comparing recipes with your $count ingredients',
      one: 'Comparing recipes with your ingredient',
    );
    return '$_temp0';
  }

  @override
  String get stillSearching => 'Still searching. The server is slow to answer.';

  @override
  String get noMatchesTitle => 'No recipe fits yet';

  @override
  String get noMatchesMessage => 'Allow more time, or add more ingredients.';

  @override
  String get changeSearch => 'Change my search';

  @override
  String withinTime(String time) {
    return 'Up to $time';
  }

  @override
  String get trySearching => 'Popular searches';

  @override
  String get cookingTimeFilter => 'Total time';

  @override
  String get clearFilters => 'Clear filters';

  @override
  String get prepTimeLabel => 'Prep';

  @override
  String get cookTimeLabel => 'Cook';

  @override
  String get inYourKitchen => 'In your kitchen';

  @override
  String get notInYourKitchen => 'Not in your kitchen';

  @override
  String stepsDone(int done, int total) {
    return '$done of $total done';
  }

  @override
  String get stepTapHint => 'Tap a step when it\'s done to keep your place.';

  @override
  String stepNumber(int number) {
    return 'Step $number';
  }

  @override
  String get skip => 'Skip';

  @override
  String get next => 'Next';

  @override
  String get getStarted => 'Get started';

  @override
  String get onboardingPantryTitle => 'Start with your kitchen';

  @override
  String get onboardingPantryMessage =>
      'Tick the ingredients you already have at home.';

  @override
  String get onboardingMatchTitle => 'Find a recipe that fits';

  @override
  String get onboardingMatchMessage =>
      'Set the time you have and see which ingredients are missing.';

  @override
  String get onboardingCookTitle => 'Cook step by step';

  @override
  String get onboardingCookMessage =>
      'Tick off each step so you never lose your place.';

  @override
  String get signInFailed => 'Couldn\'t sign you in. Try again in a moment.';

  @override
  String get favouritesLoadFailed => 'Couldn\'t load your favourites';

  @override
  String get otherCategory => 'Other';

  @override
  String get scanFridge => 'Scan';

  @override
  String get scannerTitle => 'Fridge scanner';

  @override
  String get scannerPreparing => 'Starting the camera';

  @override
  String get scannerIntroTitle => 'Scan your fridge';

  @override
  String get scannerIntroMessage =>
      'Choose a photo of your fridge. We\'ll label the food we recognise, and you decide what to add.';

  @override
  String get cameraAccessTitle => 'Camera access is off';

  @override
  String get cameraAccessMessage =>
      'Allow the camera to photograph your fridge, or choose a photo you already have.';

  @override
  String get allowCamera => 'Allow camera';

  @override
  String get openSettings => 'Open settings';

  @override
  String get choosePhoto => 'Choose a photo';

  @override
  String get trySamplePhoto => 'Try a sample photo';

  @override
  String get samplePhoto => 'Sample';

  @override
  String get photos => 'Photos';

  @override
  String get takePhoto => 'Take photo';

  @override
  String get scannerFrameHint => 'Fit one or two shelves in the frame';

  @override
  String get scannerAnalyzing => 'Looking for ingredients';

  @override
  String get scannerAnalyzingHint => 'This can take up to half a minute.';

  @override
  String get scannerReviewHint =>
      'Untick anything that is wrong. Pinch the photo to zoom.';

  @override
  String get scannerSampleNotice =>
      'Sample photo with labels we placed by hand. No scan was run.';

  @override
  String get scannerSeen => 'Recognised';

  @override
  String get scannerCheck => 'Not sure, please check';

  @override
  String get scannerOwned => 'Already in your kitchen';

  @override
  String get scannerUnknown => 'Not in our list. Tap to choose';

  @override
  String get scannerAddedByYou => 'Added by you';

  @override
  String get scannerAddMissing => 'Add something we missed';

  @override
  String get scannerRetake => 'New photo';

  @override
  String get scannerNothingSelected => 'Nothing selected';

  @override
  String get scannerEmptyTitle => 'No ingredients found';

  @override
  String get scannerEmptyMessage => 'Try one shelf at a time, with more light.';

  @override
  String get scannerDoneMessage => 'Want to see what you can cook with them?';

  @override
  String get backToKitchen => 'Back to my kitchen';

  @override
  String get scannerPickTitle => 'Which ingredient is it?';

  @override
  String get scannerFailedTitle => 'The scan didn\'t work';

  @override
  String get scannerErrorNetwork =>
      'Couldn\'t reach the scanner. Check your connection.';

  @override
  String get scannerErrorTimeout =>
      'It took too long. Try again, or use a photo of a single shelf.';

  @override
  String get scannerErrorBusy =>
      'The scanner is busy. Wait a minute and try again.';

  @override
  String get scannerErrorResponse =>
      'The scanner couldn\'t read this photo. Try another one.';

  @override
  String get scannerKeyTitle => 'Set up the scanner';

  @override
  String get scannerKeyMessage =>
      'Scanning needs a Gemini API key, free from aistudio.google.com. It stays on this phone.';

  @override
  String get scannerKeyRejected =>
      'Google did not accept this key. Check it and try again.';

  @override
  String get scannerKeyLabel => 'Gemini API key';

  @override
  String get save => 'Save';

  @override
  String get scannerConsentTitle => 'Your photo leaves the phone';

  @override
  String get scannerConsentMessage =>
      'To recognise food, the photo is sent to Google Gemini. On its free plan Google may use it to improve its products, so keep people and documents out of the picture.';

  @override
  String get agreeAndScan => 'Send photo';

  @override
  String scannerFound(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ingredients found',
      one: '1 ingredient found',
    );
    return '$_temp0';
  }

  @override
  String scannerAddCount(int count) {
    return 'Add $count to my kitchen';
  }

  @override
  String scannerDoneTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ingredients added',
      one: '1 ingredient added',
    );
    return '$_temp0';
  }

  @override
  String scannerChange(String name) {
    return 'Change $name';
  }

  @override
  String get chefNotFound => 'This chef is no longer here';

  @override
  String get aboutTab => 'About';

  @override
  String get followChef => 'Follow';

  @override
  String get followingChef => 'Following';

  @override
  String get yourProfile => 'This is you';

  @override
  String get chefHasNoStory =>
      'This chef hasn\'t written about themselves yet.';

  @override
  String get chefHasNoRecipes => 'No recipes published yet';

  @override
  String get notificationsEmptyMessage =>
      'New followers and likes on your recipes will show up here.';

  @override
  String get timeJustNow => 'Just now';

  @override
  String get unreadNotification => 'Unread';

  @override
  String get myRecipesSignIn => 'Sign in to publish and manage your recipes';

  @override
  String get addRecipe => 'Add a recipe';

  @override
  String get editRecipe => 'Edit recipe';

  @override
  String get noOwnRecipesTitle => 'You haven\'t added a recipe';

  @override
  String get noOwnRecipesMessage =>
      'Recipes you publish appear here, where you can edit or delete them.';

  @override
  String editRecipeNamed(String name) {
    return 'Edit $name';
  }

  @override
  String deleteRecipeNamed(String name) {
    return 'Delete $name';
  }

  @override
  String deleteRecipeTitle(String name) {
    return 'Delete $name?';
  }

  @override
  String get deleteRecipeMessage =>
      'It will disappear for everyone. This can\'t be undone.';

  @override
  String get recipeActionFailed =>
      'That didn\'t work. Check your connection and try again.';

  @override
  String get recipeBasics => 'About the recipe';

  @override
  String get recipeName => 'Recipe name';

  @override
  String get recipeNameHint => 'Chicken couscous';

  @override
  String get recipeNameRequired => 'Give the recipe a name';

  @override
  String get recipeDescription => 'Description';

  @override
  String get recipeDescriptionHint => 'What makes it good?';

  @override
  String get recipeDescriptionRequired => 'Describe the recipe in a sentence';

  @override
  String get recipePhotoOptional => 'Photo (optional)';

  @override
  String get uploadingPhoto => 'Uploading';

  @override
  String get removePhoto => 'Remove photo';

  @override
  String get photoUploadFailed =>
      'Couldn\'t upload the photo. Check your connection and try again.';

  @override
  String get recipeTimeAndServings => 'Time and servings';

  @override
  String get prepMinutes => 'Prep (min)';

  @override
  String get cookMinutes => 'Cooking (min)';

  @override
  String get wholeNumberRequired => 'Enter a number';

  @override
  String get addIngredientRow => 'Add ingredient';

  @override
  String get ingredientRowHint => '2 cups flour';

  @override
  String removeIngredientRow(int number) {
    return 'Remove ingredient $number';
  }

  @override
  String get addStep => 'Add step';

  @override
  String get stepHint => 'What to do in this step';

  @override
  String removeStep(int number) {
    return 'Remove step $number';
  }

  @override
  String get tagsOptional => 'Tags (optional)';

  @override
  String get tagHint => 'Vegetarian';

  @override
  String get addTag => 'Add tag';

  @override
  String get ingredientRequired => 'Add at least one ingredient';

  @override
  String get stepRequired => 'Add at least one step';

  @override
  String get publishRecipe => 'Publish recipe';

  @override
  String get recipePublished => 'Recipe published';

  @override
  String get recipeUpdated => 'Changes saved';

  @override
  String get discardChangesTitle => 'Leave without saving?';

  @override
  String get discardChangesMessage => 'What you typed will be lost.';

  @override
  String get keepEditing => 'Keep editing';

  @override
  String get discard => 'Leave';

  @override
  String get verifyEmailTitle => 'Check your email';

  @override
  String verifyEmailMessage(String email) {
    return 'Enter the code we sent to $email.';
  }

  @override
  String get verificationCode => 'Verification code';

  @override
  String get verifyAction => 'Verify';

  @override
  String get codeRequired => 'Enter the code from the email';

  @override
  String get codeRejected =>
      'That code didn\'t work. Check it, or ask for a new one.';

  @override
  String get emailVerified => 'Email verified. You can sign in now.';

  @override
  String get resendCode => 'Send a new code';

  @override
  String resendCodeIn(int seconds) {
    return 'New code in $seconds s';
  }

  @override
  String get codeResent => 'New code sent';

  @override
  String get codeResendFailed =>
      'Couldn\'t send a new code. Try again in a moment.';

  @override
  String get emailNotVerified =>
      'Your email isn\'t verified yet. We sent a new code.';

  @override
  String get changePhoto => 'Change photo';

  @override
  String get showPassword => 'Show password';

  @override
  String get hidePassword => 'Hide password';

  @override
  String get previousPage => 'Previous page';

  @override
  String get nextPage => 'Next page';

  @override
  String get startCooking => 'Cook hands-free';

  @override
  String get muteSteps => 'Stop reading steps aloud';

  @override
  String get readStepsAloud => 'Read steps aloud';

  @override
  String get listeningHint => 'Say next, back or repeat';

  @override
  String get listeningSoon => 'Reading…';

  @override
  String get useVoice => 'Use my voice';

  @override
  String get previousStep => 'Back';

  @override
  String get nextStep => 'Next';

  @override
  String get finishCooking => 'Finish';

  @override
  String get microphoneUnavailable =>
      'The microphone is not available. Allow it in the phone settings, or use the buttons.';

  @override
  String stepOf(int step, int total) {
    return 'Step $step of $total';
  }

  @override
  String get makeItYours => 'Make it yours';

  @override
  String get textSizeTitle => 'Text size';

  @override
  String get textNormal => 'Normal';

  @override
  String get textLarge => 'Large';

  @override
  String get textVeryLarge => 'Very large';

  @override
  String get highContrast => 'High contrast';

  @override
  String get highContrastDetail => 'Darker text and clearer borders';

  @override
  String get lessMovement => 'Less movement';

  @override
  String get lessMovementDetail => 'Stops screen animations';

  @override
  String get timerFlash => 'Flash when a timer ends';

  @override
  String get timerFlashDetail =>
      'A slow flash, useful if you cannot hear the alert';

  @override
  String startTimer(int minutes) {
    return 'Start $minutes min timer';
  }

  @override
  String timerRunning(String time) {
    return '$time left. Tap to cancel';
  }

  @override
  String get timerDone => 'Time is up. Tap to stop';

  @override
  String orUse(String swap) {
    return 'Or use: $swap';
  }

  @override
  String addToShopping(int count) {
    return 'Add $count to shopping list';
  }

  @override
  String get addedToShopping => 'Added to your shopping list';

  @override
  String get viewList => 'View';

  @override
  String get shoppingList => 'Shopping list';

  @override
  String get shoppingEmptyTitle => 'Nothing to buy';

  @override
  String get shoppingEmptyMessage =>
      'Missing ingredients from a recipe can be added here.';

  @override
  String get addByVoice => 'Add by voice';

  @override
  String get stopListening => 'Stop listening';

  @override
  String get sayIngredients => 'Say what you have, such as eggs and milk';

  @override
  String ingredientAdded(String name) {
    return '$name added';
  }

  @override
  String get levelEasy => 'Easy';

  @override
  String get levelMedium => 'Medium';

  @override
  String get levelTakesCare => 'Takes care';

  @override
  String get levelLabel => 'Level';

  @override
  String get avoidTitle => 'Foods to avoid';

  @override
  String get avoidDetail =>
      'Dishes that name these are hidden. Not an allergy check: read your labels.';

  @override
  String get avoidMeat => 'Meat';

  @override
  String get avoidPoultry => 'Poultry';

  @override
  String get avoidFish => 'Fish and seafood';

  @override
  String get avoidEggs => 'Eggs';

  @override
  String get avoidDairy => 'Dairy';

  @override
  String get avoidNuts => 'Nuts';

  @override
  String get avoidGluten => 'Gluten';

  @override
  String get useSoonTitle => 'Tap what you need to use soon';

  @override
  String get simpleLayout => 'Simple layout';

  @override
  String get simpleLayoutDetail => 'Only what you need, with bigger pictures';

  @override
  String get expertCook => 'Expert cook';

  @override
  String get expertCookDetail => 'Hide the word meanings while cooking';

  @override
  String get waveControl => 'Wave to control';

  @override
  String get waveControlDetail =>
      'While cooking, pass a hand over the front camera for the next step';

  @override
  String get waveOn => 'Pass your hand over the camera for the next step';

  @override
  String get waveUnavailable => 'The camera is not available for hand control.';

  @override
  String get askChefKit => 'Ask ChefKit';

  @override
  String get askHint => 'Ask about this dish';

  @override
  String get askSend => 'Send';

  @override
  String get askPrivacy =>
      'Your question and this recipe are sent to the ChefKit server, which asks the AI service Groq. Answers can be wrong, so check anything about allergies or food safety.';

  @override
  String get askFailed => 'No answer came back. Please try again.';

  @override
  String get askOffline =>
      'No connection to ChefKit. Check your internet and try again.';

  @override
  String get askUnavailable =>
      'The cooking assistant is not available right now.';

  @override
  String get askBusy =>
      'Too many questions right now. Wait a moment, then try again.';

  @override
  String get askRetry => 'Try again';

  @override
  String get askThinking => 'Waiting for the answer';

  @override
  String get askSpeak => 'Ask by voice';

  @override
  String get askStopListening => 'Stop listening';

  @override
  String get askStopReading => 'Stop reading the answer';

  @override
  String get askMicUnavailable =>
      'The microphone is not available. Allow it in the phone settings, or type your question.';

  @override
  String get heroTitle => 'Cook like a master chef';

  @override
  String get heroText =>
      'Tap what you have. ChefKit finds the dish, then cooks it with you.';

  @override
  String get heroAction => 'Find my dish';

  @override
  String get recommendedChefs => 'Recommended Chefs';

  @override
  String get searchChefs => 'Search chefs';

  @override
  String get noChefsYet => 'No chefs yet';

  @override
  String get moreRecipes => 'More to Explore';

  @override
  String get endOfRecipes => 'You have seen them all';

  @override
  String get categoryBreakfast => 'Breakfast';

  @override
  String get categoryChicken => 'Chicken';

  @override
  String get categoryVegetables => 'Vegetables';

  @override
  String get categoryDesserts => 'Desserts';

  @override
  String get categoryBreads => 'Breads';

  @override
  String get categoryHealthy => 'Healthy';

  @override
  String get categoryAlgerian => 'Algerian Dishes';

  @override
  String get categoryAsian => 'Asian Dishes';

  @override
  String get todaysPick => 'Today\'s pick';

  @override
  String get tipOfTheDay => 'Tip of the day';

  @override
  String get surpriseMe => 'Surprise me';

  @override
  String get surpriseMeHint => 'Open a recipe picked at random';

  @override
  String get tipSalt => 'Salt pasta water until it tastes like a light soup.';

  @override
  String get tipRest =>
      'Let meat rest a few minutes before cutting, so it stays juicy.';

  @override
  String get tipHotPan =>
      'Heat the pan before adding food to get a golden crust.';

  @override
  String get tipRead => 'Read the whole recipe once before you start cooking.';

  @override
  String get tipHerbs => 'Add soft herbs at the end so they keep their taste.';
}
