// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for French (`fr`).
class AppLocalizationsFr extends AppLocalizations {
  AppLocalizationsFr([String locale = 'fr']) : super(locale);

  @override
  String get appTitle => 'Chef Kit';

  @override
  String get discoverRecipes => 'Découvrir des recettes';

  @override
  String get findYourNextFavoriteMeal => 'Trouvez votre prochain repas préféré';

  @override
  String get searchRecipesOrChefs => 'Rechercher des recettes ou des chefs';

  @override
  String get chefs => 'Chefs';

  @override
  String get hotRecipes => 'Recettes populaires';

  @override
  String get seasonalDelights => 'Délices de saison';

  @override
  String get seeAll => 'Tout voir';

  @override
  String servings(String count) {
    return '$count portions';
  }

  @override
  String calories(String count) {
    return '$count Kcal';
  }

  @override
  String recipeDetailsFor(String name) {
    return 'Détails de la recette pour $name';
  }

  @override
  String minutes(String count) {
    return '$count min';
  }

  @override
  String error(String message) {
    return 'Erreur : $message';
  }

  @override
  String get allChefs => 'Tous les chefs';

  @override
  String get superHot => 'Super Tendance';

  @override
  String get total => 'Total';

  @override
  String get superHotChefs => 'Chefs Super Tendance';

  @override
  String get trendingChefsSubtitle => 'Les chefs les plus tendances du moment';

  @override
  String paginationInfo(int currentPage, int totalPages, int chefCount) {
    return 'Page $currentPage sur $totalPages • $chefCount chefs';
  }

  @override
  String get recipesStat => 'recettes';

  @override
  String get trendingStat => 'tendances';

  @override
  String get favoritesStat => 'favoris';

  @override
  String get filterAll => 'Tout';

  @override
  String get filterTrending => 'Tendances';

  @override
  String get filterTraditional => 'Traditionnel';

  @override
  String get filterSoup => 'Soupe';

  @override
  String get filterQuick => 'Rapide';

  @override
  String get hotBadge => 'CHAUD';

  @override
  String get seasonalDelightsTitle => 'Délices de saison';

  @override
  String get freshThisSeason => 'Frais cette saison';

  @override
  String get seasonalDescription =>
      'Découvrez des recettes parfaites pour la saison actuelle';

  @override
  String get seasonSpring => 'Printemps';

  @override
  String get seasonSummer => 'Été';

  @override
  String get seasonAutumn => 'Automne';

  @override
  String get seasonWinter => 'Hiver';

  @override
  String seasonalRecipesCount(int count, String season) {
    return '$count recettes $season';
  }

  @override
  String get notificationsTitle => 'Notifications';

  @override
  String get markAllRead => 'Tout marquer comme lu';

  @override
  String get noNotifications => 'Pas encore de notifications';

  @override
  String get notificationNewRecipeTitle => 'Nouvelle recette publiée !';

  @override
  String get notificationNewRecipeMessage =>
      'Chef Gordon a publié une nouvelle recette de Bœuf Wellington';

  @override
  String get notificationRecipeLikedTitle => 'Recette aimée';

  @override
  String get notificationRecipeLikedMessage =>
      'Sarah a aimé votre recette de Mahjouba';

  @override
  String get notificationNewFollowerTitle => 'Nouvel abonné';

  @override
  String get notificationNewFollowerMessage =>
      'Chef Jamie a commencé à vous suivre';

  @override
  String get notificationCommentTitle => 'Commentaire sur la recette';

  @override
  String get notificationCommentMessage =>
      'Mike a commenté votre recette de Couscous : \"Ça a l\'air délicieux !\"';

  @override
  String get notificationChallengeTitle => 'Défi hebdomadaire';

  @override
  String get notificationChallengeMessage =>
      'Le nouveau défi culinaire hebdomadaire est maintenant disponible !';

  @override
  String get notificationSavedTitle => 'Recette enregistrée';

  @override
  String get notificationSavedMessage =>
      'Votre recette de Tajine a été enregistrée par 15 personnes cette semaine';

  @override
  String get notificationTrendingTitle => 'Recette tendance';

  @override
  String get notificationTrendingMessage =>
      'Votre recette de Chorba est tendance ! 🔥';

  @override
  String get notificationAchievementTitle => 'Nouvelle réussite';

  @override
  String get notificationAchievementMessage =>
      'Félicitations ! Vous avez débloqué le badge \"Master Chef\"';

  @override
  String get notificationRecipeDayTitle => 'Recette du jour';

  @override
  String get notificationRecipeDayMessage =>
      'Votre Barkoukes a été présenté comme Recette du jour !';

  @override
  String get notificationIngredientTitle => 'Alerte ingrédient';

  @override
  String get notificationIngredientMessage =>
      'Le paprika est presque épuisé dans votre inventaire';

  @override
  String timeMinAgo(int count) {
    return 'il y a $count min';
  }

  @override
  String timeHourAgo(int count) {
    return 'il y a $count heure';
  }

  @override
  String timeHoursAgo(int count) {
    return 'il y a $count heures';
  }

  @override
  String timeDayAgo(int count) {
    return 'il y a $count jour';
  }

  @override
  String timeDaysAgo(int count) {
    return 'il y a $count jours';
  }

  @override
  String get inventoryTitle => 'Mon inventaire';

  @override
  String get inventorySubtitle => 'Gérez vos ingrédients';

  @override
  String get availableIngredientsTitle => 'Ingrédients disponibles';

  @override
  String get availableIngredientsSubtitle => 'Vos articles actuels';

  @override
  String availableCount(int count) {
    return '$count Disponibles';
  }

  @override
  String totalItemsCount(int count) {
    return '$count Articles au total';
  }

  @override
  String get showLess => 'Voir moins';

  @override
  String get showMore => 'Voir plus';

  @override
  String get browseIngredientsTitle => 'Parcourir tous les ingrédients';

  @override
  String get browseIngredientsSubtitle => 'Trouvez ce dont vous avez besoin ?';

  @override
  String get ingredientTypeAll => 'Tout';

  @override
  String get ingredientTypeProtein => 'Protéines';

  @override
  String get ingredientTypeVegetables => 'Légumes';

  @override
  String get ingredientTypeSpices => 'Épices';

  @override
  String get ingredientTypeFruits => 'Fruits';

  @override
  String get favouritesTitle => 'Favoris';

  @override
  String get favouritesSubtitle => 'Retrouvez vos recettes enregistrées';

  @override
  String get noFavouritesYet => 'Pas encore de favoris';

  @override
  String get noFavouritesMessage =>
      'Explorez l\'application et enregistrez vos recettes préférées !';

  @override
  String get noSavedItems => 'Aucun élément enregistré actuellement';

  @override
  String get noMatchingRecipes => 'Aucune recette correspondante';

  @override
  String get tryDifferentSearch => 'Essayez un autre terme de recherche';

  @override
  String get startSavingRecipes =>
      'Commencez à enregistrer des recettes pour les voir ici !';

  @override
  String get searchYourRecipes => 'Recherchez vos recettes...';

  @override
  String get categoriesTitle => 'Catégories';

  @override
  String get searchIngredient => 'Rechercher un ingrédient...';

  @override
  String get profileTitle => 'Profil';

  @override
  String get profileSubtitle => 'Gérez votre compte';

  @override
  String get notLoggedIn => 'Non connecté';

  @override
  String get goToLogin => 'Aller à la connexion';

  @override
  String get errorLoadingProfile => 'Erreur lors du chargement du profil';

  @override
  String get retry => 'Réessayer';

  @override
  String get noProfileData => 'Aucune donnée de profil';

  @override
  String get recipesCount => 'Recettes';

  @override
  String get followingCount => 'Abonnements';

  @override
  String get followersCount => 'Abonnés';

  @override
  String get chefsCorner => 'Coin du Chef';

  @override
  String get myRecipes => 'Mes Recettes';

  @override
  String get general => 'Général';

  @override
  String get personalInfo => 'Informations Personnelles';

  @override
  String get security => 'Sécurité';

  @override
  String get preferences => 'Préférences';

  @override
  String get credits => 'Crédits';

  @override
  String get creditsDrawings => 'Dessins';

  @override
  String get creditsDrawingsBody =>
      'Open Doodles de Pablo Stanley, domaine public (CC0). Recolorés pour ChefKit.';

  @override
  String get creditsPhotos => 'Photos des plats';

  @override
  String get creditsPhotosNote => 'Recadrées et redimensionnées pour ChefKit.';

  @override
  String get openSourceLicences => 'Licences open source';

  @override
  String get language => 'Langue';

  @override
  String get darkMode => 'Mode Sombre';

  @override
  String get logOut => 'Se Déconnecter';

  @override
  String get english => 'Anglais';

  @override
  String get french => 'Français';

  @override
  String get arabic => 'Arabe';

  @override
  String get securityTitle => 'Sécurité';

  @override
  String get accountSecurity => 'Sécurité du compte';

  @override
  String get accountSecuritySubtitle =>
      'Gérez votre connexion et protégez votre compte.';

  @override
  String get changeEmail => 'Changer d\'email';

  @override
  String get changeEmailSubtitle =>
      'Nous enverrons un code à six chiffres à votre nouvelle adresse pour confirmer le changement.';

  @override
  String get newEmailAddress => 'Nouvelle adresse email';

  @override
  String get enterOtp => 'Entrer le code OTP';

  @override
  String get sendCode => 'Envoyer le code';

  @override
  String get confirmChange => 'Confirmer le changement';

  @override
  String get editEmailInput => 'Modifier l\'email';

  @override
  String get updatePassword => 'Mettre à jour le mot de passe';

  @override
  String get updatePasswordSubtitle =>
      'Votre mot de passe doit contenir au moins huit caractères. Nous confirmerons avec un code envoyé dans votre boîte de réception.';

  @override
  String get currentPassword => 'Mot de passe actuel';

  @override
  String get newPassword => 'Nouveau mot de passe';

  @override
  String get passwordHelperText => 'Utilisez au moins 8 caractères';

  @override
  String get confirmNewPassword => 'Confirmer le nouveau mot de passe';

  @override
  String get editPasswordInputs => 'Modifier le mot de passe';

  @override
  String get noEmailOnFile => 'Aucun email enregistré';

  @override
  String get enterNewEmail => 'Veuillez entrer une nouvelle adresse email.';

  @override
  String get enterValidEmail => 'Entrez une adresse email valide.';

  @override
  String get emailMatchesCurrent =>
      'Le nouvel email correspond à votre email actuel.';

  @override
  String otpSentTo(String email) {
    return 'OTP envoyé à $email. Vérifiez votre boîte de réception pour continuer.';
  }

  @override
  String get enterOtpSent => 'Entrez le code OTP envoyé à votre nouvel email.';

  @override
  String get otpLengthError => 'Les codes OTP sont composés de 6 chiffres.';

  @override
  String get emailUpdatedSuccess => 'Email mis à jour avec succès.';

  @override
  String get completePasswordFields =>
      'Remplissez tous les champs de mot de passe.';

  @override
  String get passwordLengthError =>
      'Utilisez au moins 8 caractères pour votre nouveau mot de passe.';

  @override
  String get passwordsDoNotMatch =>
      'Le nouveau mot de passe et la confirmation ne correspondent pas.';

  @override
  String get passwordMustDiffer =>
      'Le nouveau mot de passe doit être différent du mot de passe actuel.';

  @override
  String get otpSentEmail =>
      'OTP envoyé à votre email. Entrez-le pour confirmer la mise à jour du mot de passe.';

  @override
  String get provideOtpAndPassword =>
      'Fournissez à la fois le code OTP et le nouveau mot de passe.';

  @override
  String get passwordUpdatedSuccess =>
      'Mot de passe mis à jour avec succès. Utilisez votre nouveau mot de passe lors de votre prochaine connexion.';

  @override
  String get somethingWentWrong => 'Une erreur s\'est produite.';

  @override
  String get navDiscovery => 'Découverte';

  @override
  String get navInventory => 'Inventaire';

  @override
  String get navFavorite => 'Favoris';

  @override
  String get navProfile => 'Profil';

  @override
  String get allSaved => 'Tous enregistrés';

  @override
  String get recipeSingular => 'recette';

  @override
  String get recipePlural => 'recettes';

  @override
  String get loadingAnalyzing => 'Analyse de vos ingrédients...';

  @override
  String get loadingSearching => 'Recherche de recettes...';

  @override
  String get loadingMatching => 'Correspondance...';

  @override
  String get loadingFinding => 'Recherche des recettes parfaites...';

  @override
  String get findingRecipes => 'Recherche de recettes';

  @override
  String get recipeResultsTitle => 'Résultats de recettes';

  @override
  String recipesFound(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count recettes trouvées',
      one: '1 recette trouvée',
      zero: 'Aucune recette trouvée',
    );
    return '$_temp0';
  }

  @override
  String get yourIngredients => 'Vos ingrédients :';

  @override
  String get yourSelectedIngredients => 'Vos ingrédients sélectionnés :';

  @override
  String get recipesYouCanMake => 'Recettes que vous pouvez faire';

  @override
  String get sortedByMatch => 'Trié par correspondance d\'ingrédients';

  @override
  String get caloriesLabel => 'Calories';

  @override
  String get servingsLabel => 'Portions';

  @override
  String get ingredients => 'Ingrédients';

  @override
  String itemsCount(int count) {
    return '$count articles';
  }

  @override
  String get instructions => 'Instructions';

  @override
  String stepsCount(int count) {
    return '$count étapes';
  }

  @override
  String get personalInfoTitle => 'Informations personnelles';

  @override
  String get fullNameLabel => 'Nom complet';

  @override
  String get bioLabel => 'Bio';

  @override
  String get storyLabel => 'Histoire';

  @override
  String get specialtiesLabel => 'Spécialités';

  @override
  String get addSpecialtyHint => 'Ajouter une spécialité';

  @override
  String get saveChanges => 'Enregistrer les modifications';

  @override
  String get fullNameEmptyError => 'Le nom complet ne peut pas être vide';

  @override
  String profileUpdateError(String error) {
    return 'Échec de la mise à jour du profil : $error';
  }

  @override
  String get profileUpdateSuccess => 'Informations personnelles mises à jour';

  @override
  String get noRecipesFound => 'Aucune recette trouvée';

  @override
  String get connectionIssue => 'Problème de connexion';

  @override
  String get connectionIssueMessage =>
      'Veuillez vérifier votre connexion et réessayer';

  @override
  String get generateRecipe => 'Générer une recette';

  @override
  String get cookingDuration => 'Temps de cuisson';

  @override
  String get availableIngredients => 'Ingrédients disponibles';

  @override
  String get cancel => 'Annuler';

  @override
  String get proceed => 'Continuer';

  @override
  String get loginRequiredTitle => 'Connexion requise';

  @override
  String get loginRequiredMessage =>
      'Inscrivez-vous ou connectez-vous pour utiliser cette fonctionnalité';

  @override
  String get signUp => 'S\'inscrire';

  @override
  String get loginRequiredFavorites =>
      'Inscrivez-vous pour enregistrer vos recettes préférées';

  @override
  String get loginRequiredFollow => 'Inscrivez-vous pour suivre les chefs';

  @override
  String get guestProfileMessage =>
      'Inscrivez-vous pour débloquer toutes les fonctionnalités';

  @override
  String get continueAsGuest => 'Continuer en tant qu\'invité';

  @override
  String get loginRequiredNotifications =>
      'Inscrivez-vous pour voir vos notifications';

  @override
  String get signIn => 'Se Connecter';

  @override
  String get welcomeBack => 'Bon Retour';

  @override
  String get signInSubtitle =>
      'Connectez-vous pour continuer votre aventure culinaire';

  @override
  String get emailAddress => 'Adresse Email';

  @override
  String get password => 'Mot de Passe';

  @override
  String get forgotPassword => 'Mot de passe oublié ?';

  @override
  String get dontHaveAccount => 'Vous n\'avez pas de compte ? ';

  @override
  String get createAccount => 'Créer un Compte';

  @override
  String get joinUsSubtitle => 'Rejoignez-nous pour commencer à cuisiner';

  @override
  String get fullName => 'Nom Complet';

  @override
  String get scannerModelTitle => 'Où analyser';

  @override
  String get scannerModelOnline => 'En ligne (Gemini)';

  @override
  String get scannerModelOnlineDetail =>
      'Plus précis. Nécessite votre clé et envoie la photo à Google.';

  @override
  String get scannerModelDevice => 'Sur ce téléphone';

  @override
  String get scannerModelDeviceDetail =>
      'Privé et hors ligne. Connaît 65 aliments et en manque beaucoup.';

  @override
  String get continueWithGoogle => 'Continuer avec Google';

  @override
  String get whatIsYourName => 'Comment vous appelez-vous ?';

  @override
  String get confirmPassword => 'Confirmer le Mot de Passe';

  @override
  String get alreadyHaveAccount => 'Vous avez déjà un compte ? ';

  @override
  String get addIngredient => 'Ajouter';

  @override
  String get deleteIngredient => 'Supprimer';

  @override
  String durationHours(int hours) {
    return '$hours h';
  }

  @override
  String durationHoursMinutes(int hours, int minutes) {
    return '$hours h $minutes min';
  }

  @override
  String get navCook => 'Cuisiner';

  @override
  String get clearSearch => 'Effacer la recherche';

  @override
  String get back => 'Retour';

  @override
  String get offlineRecipesTitle => 'Recettes enregistrées dans l\'application';

  @override
  String get offlineRecipesMessage =>
      'Le serveur ChefKit est injoignable : les chefs et les nouvelles recettes ne sont pas affichés.';

  @override
  String get quickRecipes => 'Recettes rapides';

  @override
  String get allRecipes => 'Toutes les recettes';

  @override
  String get recipesSection => 'Recettes';

  @override
  String saveRecipe(String name) {
    return 'Enregistrer $name';
  }

  @override
  String unsaveRecipe(String name) {
    return 'Retirer $name des favoris';
  }

  @override
  String get favoriteSyncFailed =>
      'Impossible de mettre à jour vos favoris. Vérifiez votre connexion et réessayez.';

  @override
  String ownedOfTotal(int owned, int total) {
    return 'Vous avez $owned sur $total';
  }

  @override
  String allIngredientsTab(int count) {
    return 'Tous ($count)';
  }

  @override
  String pantryTab(int count) {
    return 'Dans ma cuisine ($count)';
  }

  @override
  String get pantryEmptyTitle => 'Votre cuisine est vide';

  @override
  String get pantryEmptyMessage =>
      'Touchez les ingrédients que vous avez chez vous. ChefKit s\'en sert pour trouver des recettes.';

  @override
  String get chooseIngredients => 'Choisir des ingrédients';

  @override
  String ingredientRemoved(String name) {
    return '$name retiré';
  }

  @override
  String get undo => 'Annuler';

  @override
  String addIngredientNamed(String name) {
    return 'Ajouter $name';
  }

  @override
  String removeIngredientNamed(String name) {
    return 'Retirer $name';
  }

  @override
  String noResultsFor(String query) {
    return 'Aucun résultat pour « $query »';
  }

  @override
  String get ingredientNotFoundHint =>
      'Vérifiez l\'orthographe ou parcourez toutes les catégories.';

  @override
  String get showAll => 'Tout afficher';

  @override
  String get cookTitle => 'Que puis-je cuisiner ?';

  @override
  String get timeAvailable => 'Temps disponible';

  @override
  String get anyTime => 'Tous';

  @override
  String ingredientsToUse(int selected, int total) {
    return 'Ingrédients à utiliser ($selected sur $total)';
  }

  @override
  String get selectAll => 'Tout sélectionner';

  @override
  String get clearAll => 'Tout désélectionner';

  @override
  String get findRecipes => 'Trouver des recettes';

  @override
  String get selectIngredientHint => 'Sélectionnez au moins un ingrédient.';

  @override
  String comparingRecipes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Comparaison des recettes avec vos $count ingrédients',
      one: 'Comparaison des recettes avec votre ingrédient',
    );
    return '$_temp0';
  }

  @override
  String get stillSearching =>
      'Recherche en cours. Le serveur met du temps à répondre.';

  @override
  String get noMatchesTitle => 'Aucune recette ne convient';

  @override
  String get noMatchesMessage =>
      'Prévoyez plus de temps ou ajoutez des ingrédients.';

  @override
  String get changeSearch => 'Modifier ma recherche';

  @override
  String withinTime(String time) {
    return 'Jusqu\'à $time';
  }

  @override
  String get trySearching => 'Recherches populaires';

  @override
  String get cookingTimeFilter => 'Temps total';

  @override
  String get clearFilters => 'Effacer les filtres';

  @override
  String get prepTimeLabel => 'Préparation';

  @override
  String get cookTimeLabel => 'Cuisson';

  @override
  String get inYourKitchen => 'Dans votre cuisine';

  @override
  String get notInYourKitchen => 'Pas dans votre cuisine';

  @override
  String stepsDone(int done, int total) {
    return '$done sur $total terminées';
  }

  @override
  String get stepTapHint => 'Touchez une étape terminée pour garder le fil.';

  @override
  String stepNumber(int number) {
    return 'Étape $number';
  }

  @override
  String get skip => 'Passer';

  @override
  String get next => 'Suivant';

  @override
  String get getStarted => 'Commencer';

  @override
  String get onboardingPantryTitle => 'Partez de votre cuisine';

  @override
  String get onboardingPantryMessage =>
      'Cochez les ingrédients que vous avez déjà.';

  @override
  String get onboardingMatchTitle => 'Trouvez la recette adaptée';

  @override
  String get onboardingMatchMessage =>
      'Indiquez votre temps et voyez ce qu\'il vous manque.';

  @override
  String get onboardingCookTitle => 'Cuisinez étape par étape';

  @override
  String get onboardingCookMessage =>
      'Cochez chaque étape pour ne jamais perdre le fil.';

  @override
  String get signInFailed => 'Connexion impossible. Réessayez dans un instant.';

  @override
  String get favouritesLoadFailed => 'Impossible de charger vos favoris';

  @override
  String get otherCategory => 'Autres';

  @override
  String get scanFridge => 'Scanner';

  @override
  String get scannerTitle => 'Scanner de frigo';

  @override
  String get scannerPreparing => 'Démarrage de la caméra';

  @override
  String get scannerIntroTitle => 'Scannez votre frigo';

  @override
  String get scannerIntroMessage =>
      'Choisissez une photo de votre frigo. Nous repérons les aliments reconnus, et vous décidez quoi ajouter.';

  @override
  String get cameraAccessTitle => 'La caméra est désactivée';

  @override
  String get cameraAccessMessage =>
      'Autorisez la caméra pour photographier votre frigo, ou choisissez une photo existante.';

  @override
  String get allowCamera => 'Autoriser la caméra';

  @override
  String get openSettings => 'Ouvrir les réglages';

  @override
  String get choosePhoto => 'Choisir une photo';

  @override
  String get trySamplePhoto => 'Essayer une photo exemple';

  @override
  String get samplePhoto => 'Exemple';

  @override
  String get photos => 'Photos';

  @override
  String get takePhoto => 'Prendre une photo';

  @override
  String get scannerFrameHint => 'Cadrez une ou deux étagères';

  @override
  String get scannerAnalyzing => 'Recherche des ingrédients';

  @override
  String get scannerAnalyzingHint =>
      'Cela peut prendre jusqu\'à une demi-minute.';

  @override
  String get scannerReviewHint =>
      'Décochez ce qui est faux. Pincez la photo pour zoomer.';

  @override
  String get scannerSampleNotice =>
      'Photo exemple avec des étiquettes placées à la main. Aucune analyse n\'a été faite.';

  @override
  String get scannerSeen => 'Reconnu';

  @override
  String get scannerCheck => 'Incertain, à vérifier';

  @override
  String get scannerOwned => 'Déjà dans votre cuisine';

  @override
  String get scannerUnknown => 'Absent de notre liste. Touchez pour choisir';

  @override
  String get scannerAddedByYou => 'Ajouté par vous';

  @override
  String get scannerAddMissing => 'Ajouter un oubli';

  @override
  String get scannerRetake => 'Nouvelle photo';

  @override
  String get scannerNothingSelected => 'Rien de sélectionné';

  @override
  String get scannerEmptyTitle => 'Aucun ingrédient trouvé';

  @override
  String get scannerEmptyMessage =>
      'Essayez une étagère à la fois, avec plus de lumière.';

  @override
  String get scannerDoneMessage => 'Voir ce que vous pouvez cuisiner avec ?';

  @override
  String get backToKitchen => 'Retour à ma cuisine';

  @override
  String get scannerPickTitle => 'Quel est cet ingrédient ?';

  @override
  String get scannerFailedTitle => 'Le scan n\'a pas fonctionné';

  @override
  String get scannerErrorNetwork =>
      'Scanner injoignable. Vérifiez votre connexion.';

  @override
  String get scannerErrorTimeout =>
      'C\'était trop long. Réessayez, ou photographiez une seule étagère.';

  @override
  String get scannerErrorBusy =>
      'Le scanner est occupé. Attendez une minute et réessayez.';

  @override
  String get scannerErrorResponse =>
      'Le scanner n\'a pas pu lire cette photo. Essayez-en une autre.';

  @override
  String get scannerKeyTitle => 'Configurer le scanner';

  @override
  String get scannerKeyMessage =>
      'Le scan nécessite une clé API Gemini, gratuite sur aistudio.google.com. Elle reste sur ce téléphone.';

  @override
  String get scannerKeyRejected =>
      'Google n\'a pas accepté cette clé. Vérifiez-la et réessayez.';

  @override
  String get scannerKeyLabel => 'Clé API Gemini';

  @override
  String get save => 'Enregistrer';

  @override
  String get scannerConsentTitle => 'Votre photo quitte le téléphone';

  @override
  String get scannerConsentMessage =>
      'Pour reconnaître les aliments, la photo est envoyée à Google Gemini. Avec l\'offre gratuite, Google peut l\'utiliser pour améliorer ses produits : évitez d\'y montrer des personnes ou des documents.';

  @override
  String get agreeAndScan => 'Envoyer la photo';

  @override
  String scannerFound(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ingrédients trouvés',
      one: '1 ingrédient trouvé',
    );
    return '$_temp0';
  }

  @override
  String scannerAddCount(int count) {
    return 'Ajouter $count à ma cuisine';
  }

  @override
  String scannerDoneTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ingrédients ajoutés',
      one: '1 ingrédient ajouté',
    );
    return '$_temp0';
  }

  @override
  String scannerChange(String name) {
    return 'Modifier $name';
  }

  @override
  String get chefNotFound => 'Ce chef n\'est plus là';

  @override
  String get aboutTab => 'À propos';

  @override
  String get followChef => 'Suivre';

  @override
  String get followingChef => 'Suivi';

  @override
  String get yourProfile => 'C\'est vous';

  @override
  String get chefHasNoStory => 'Ce chef n\'a pas encore écrit de présentation.';

  @override
  String get chefHasNoRecipes => 'Aucune recette publiée';

  @override
  String get notificationsEmptyMessage =>
      'Vos nouveaux abonnés et les mentions « J\'aime » apparaîtront ici.';

  @override
  String get timeJustNow => 'À l\'instant';

  @override
  String get unreadNotification => 'Non lue';

  @override
  String get myRecipesSignIn =>
      'Connectez-vous pour publier et gérer vos recettes';

  @override
  String get addRecipe => 'Ajouter une recette';

  @override
  String get editRecipe => 'Modifier la recette';

  @override
  String get noOwnRecipesTitle => 'Vous n\'avez pas encore de recette';

  @override
  String get noOwnRecipesMessage =>
      'Vos recettes publiées apparaissent ici. Vous pourrez les modifier ou les supprimer.';

  @override
  String editRecipeNamed(String name) {
    return 'Modifier $name';
  }

  @override
  String deleteRecipeNamed(String name) {
    return 'Supprimer $name';
  }

  @override
  String deleteRecipeTitle(String name) {
    return 'Supprimer $name ?';
  }

  @override
  String get deleteRecipeMessage =>
      'Elle disparaîtra pour tout le monde. Cette action est définitive.';

  @override
  String get recipeActionFailed =>
      'L\'opération a échoué. Vérifiez votre connexion et réessayez.';

  @override
  String get recipeBasics => 'La recette';

  @override
  String get recipeName => 'Nom de la recette';

  @override
  String get recipeNameHint => 'Couscous au poulet';

  @override
  String get recipeNameRequired => 'Donnez un nom à la recette';

  @override
  String get recipeDescription => 'Description';

  @override
  String get recipeDescriptionHint => 'Qu\'est-ce qui la rend bonne ?';

  @override
  String get recipeDescriptionRequired => 'Décrivez la recette en une phrase';

  @override
  String get recipePhotoOptional => 'Photo (facultative)';

  @override
  String get uploadingPhoto => 'Envoi en cours';

  @override
  String get removePhoto => 'Retirer la photo';

  @override
  String get photoUploadFailed =>
      'Impossible d\'envoyer la photo. Vérifiez votre connexion et réessayez.';

  @override
  String get recipeTimeAndServings => 'Temps et portions';

  @override
  String get prepMinutes => 'Préparation (min)';

  @override
  String get cookMinutes => 'Cuisson (min)';

  @override
  String get wholeNumberRequired => 'Entrez un nombre';

  @override
  String get addIngredientRow => 'Ajouter un ingrédient';

  @override
  String get ingredientRowHint => '2 tasses de farine';

  @override
  String removeIngredientRow(int number) {
    return 'Retirer l\'ingrédient $number';
  }

  @override
  String get addStep => 'Ajouter une étape';

  @override
  String get stepHint => 'Que faire à cette étape';

  @override
  String removeStep(int number) {
    return 'Retirer l\'étape $number';
  }

  @override
  String get tagsOptional => 'Étiquettes (facultatif)';

  @override
  String get tagHint => 'Végétarien';

  @override
  String get addTag => 'Ajouter l\'étiquette';

  @override
  String get ingredientRequired => 'Ajoutez au moins un ingrédient';

  @override
  String get stepRequired => 'Ajoutez au moins une étape';

  @override
  String get publishRecipe => 'Publier la recette';

  @override
  String get recipePublished => 'Recette publiée';

  @override
  String get recipeUpdated => 'Modifications enregistrées';

  @override
  String get discardChangesTitle => 'Quitter sans enregistrer ?';

  @override
  String get discardChangesMessage => 'Votre saisie sera perdue.';

  @override
  String get keepEditing => 'Continuer';

  @override
  String get discard => 'Quitter';

  @override
  String get verifyEmailTitle => 'Vérifiez vos e-mails';

  @override
  String verifyEmailMessage(String email) {
    return 'Entrez le code envoyé à $email.';
  }

  @override
  String get verificationCode => 'Code de vérification';

  @override
  String get verifyAction => 'Vérifier';

  @override
  String get codeRequired => 'Entrez le code reçu par e-mail';

  @override
  String get codeRejected =>
      'Ce code n\'a pas fonctionné. Vérifiez-le ou demandez-en un autre.';

  @override
  String get emailVerified => 'E-mail vérifié. Vous pouvez vous connecter.';

  @override
  String get resendCode => 'Envoyer un nouveau code';

  @override
  String resendCodeIn(int seconds) {
    return 'Nouveau code dans $seconds s';
  }

  @override
  String get codeResent => 'Nouveau code envoyé';

  @override
  String get codeResendFailed =>
      'Impossible d\'envoyer un nouveau code. Réessayez dans un instant.';

  @override
  String get emailNotVerified =>
      'Votre e-mail n\'est pas encore vérifié. Nous avons envoyé un nouveau code.';

  @override
  String get changePhoto => 'Changer la photo';

  @override
  String get showPassword => 'Afficher le mot de passe';

  @override
  String get hidePassword => 'Masquer le mot de passe';

  @override
  String get previousPage => 'Page précédente';

  @override
  String get nextPage => 'Page suivante';

  @override
  String get startCooking => 'Cuisiner mains libres';

  @override
  String get muteSteps => 'Ne plus lire les étapes';

  @override
  String get readStepsAloud => 'Lire les étapes à voix haute';

  @override
  String get listeningHint => 'Dites suivant, retour, répète';

  @override
  String get listeningSoon => 'Lecture…';

  @override
  String get useVoice => 'Utiliser ma voix';

  @override
  String get previousStep => 'Retour';

  @override
  String get nextStep => 'Suivant';

  @override
  String get finishCooking => 'Terminer';

  @override
  String get microphoneUnavailable =>
      'Le micro n’est pas disponible. Autorisez-le dans les réglages du téléphone, ou utilisez les boutons.';

  @override
  String stepOf(int step, int total) {
    return 'Étape $step sur $total';
  }

  @override
  String get makeItYours => 'À votre goût';

  @override
  String get textSizeTitle => 'Taille du texte';

  @override
  String get textNormal => 'Normale';

  @override
  String get textLarge => 'Grande';

  @override
  String get textVeryLarge => 'Très grande';

  @override
  String get highContrast => 'Contraste élevé';

  @override
  String get highContrastDetail => 'Texte plus foncé et bordures nettes';

  @override
  String get lessMovement => 'Moins de mouvement';

  @override
  String get lessMovementDetail => 'Arrête les animations';

  @override
  String get timerFlash => 'Clignoter à la fin d’un minuteur';

  @override
  String get timerFlashDetail =>
      'Un clignotement lent, utile si vous n’entendez pas l’alerte';

  @override
  String startTimer(int minutes) {
    return 'Lancer $minutes min';
  }

  @override
  String timerRunning(String time) {
    return 'Encore $time. Touchez pour annuler';
  }

  @override
  String get timerDone => 'C’est prêt. Touchez pour arrêter';

  @override
  String orUse(String swap) {
    return 'Ou : $swap';
  }

  @override
  String addToShopping(int count) {
    return 'Ajouter $count à la liste de courses';
  }

  @override
  String get addedToShopping => 'Ajouté à votre liste de courses';

  @override
  String get viewList => 'Voir';

  @override
  String get shoppingList => 'Liste de courses';

  @override
  String get shoppingEmptyTitle => 'Rien à acheter';

  @override
  String get shoppingEmptyMessage =>
      'Les ingrédients manquants d’une recette peuvent être ajoutés ici.';

  @override
  String get addByVoice => 'Ajouter à la voix';

  @override
  String get stopListening => 'Arrêter l’écoute';

  @override
  String get sayIngredients =>
      'Dites ce que vous avez, par exemple œufs et lait';

  @override
  String ingredientAdded(String name) {
    return '$name ajouté';
  }

  @override
  String get levelEasy => 'Facile';

  @override
  String get levelMedium => 'Moyen';

  @override
  String get levelTakesCare => 'Exigeant';

  @override
  String get levelLabel => 'Niveau';

  @override
  String get avoidTitle => 'Aliments à éviter';

  @override
  String get avoidDetail =>
      'Les plats qui les citent sont masqués. Ce n’est pas un contrôle d’allergie : lisez les étiquettes.';

  @override
  String get avoidMeat => 'Viande';

  @override
  String get avoidPoultry => 'Volaille';

  @override
  String get avoidFish => 'Poisson et fruits de mer';

  @override
  String get avoidEggs => 'Œufs';

  @override
  String get avoidDairy => 'Produits laitiers';

  @override
  String get avoidNuts => 'Fruits à coque';

  @override
  String get avoidGluten => 'Gluten';

  @override
  String get useSoonTitle => 'Touchez ce qu’il faut utiliser vite';

  @override
  String get simpleLayout => 'Affichage simple';

  @override
  String get simpleLayoutDetail =>
      'Seulement l’essentiel, avec de plus grandes images';

  @override
  String get expertCook => 'Cuisinier confirmé';

  @override
  String get expertCookDetail => 'Masquer le sens des mots en cuisinant';

  @override
  String get waveControl => 'Commande à la main';

  @override
  String get waveControlDetail =>
      'En cuisine, passez la main devant la caméra frontale pour l’étape suivante';

  @override
  String get waveOn => 'Passez la main devant la caméra pour avancer';

  @override
  String get waveUnavailable =>
      'La caméra n’est pas disponible pour la commande à la main.';

  @override
  String get askChefKit => 'Demander à ChefKit';

  @override
  String get askHint => 'Une question sur ce plat';

  @override
  String get askSend => 'Envoyer';

  @override
  String get askPrivacy =>
      'Votre question et cette recette sont envoyées au serveur ChefKit, qui interroge le service d’IA Groq. Les réponses peuvent être fausses : vérifiez tout ce qui touche aux allergies ou à l’hygiène.';

  @override
  String get askFailed => 'Pas de réponse. Veuillez réessayer.';

  @override
  String get askOffline =>
      'Impossible de joindre ChefKit. Vérifiez votre connexion et réessayez.';

  @override
  String get askUnavailable =>
      'L’assistant de cuisine n’est pas disponible pour le moment.';

  @override
  String get askBusy =>
      'Trop de questions en ce moment. Patientez un instant, puis réessayez.';

  @override
  String get askRetry => 'Réessayer';

  @override
  String get askThinking => 'En attente de la réponse';

  @override
  String get askSpeak => 'Demander à voix haute';

  @override
  String get askStopListening => 'Arrêter l’écoute';

  @override
  String get askStopReading => 'Ne plus lire la réponse';

  @override
  String get askMicUnavailable =>
      'Le micro n’est pas disponible. Autorisez-le dans les réglages du téléphone, ou écrivez votre question.';

  @override
  String get heroTitle => 'Cuisinez comme un chef';

  @override
  String get heroText =>
      'Touchez ce que vous avez. ChefKit trouve le plat et le cuisine avec vous.';

  @override
  String get heroAction => 'Trouver mon plat';

  @override
  String get recommendedChefs => 'Chefs recommandés';

  @override
  String get searchChefs => 'Rechercher un chef';

  @override
  String get noChefsYet => 'Aucun chef pour le moment';

  @override
  String get moreRecipes => 'À découvrir aussi';

  @override
  String get endOfRecipes => 'Vous avez tout vu';

  @override
  String get categoryBreakfast => 'Petit-déjeuner';

  @override
  String get categoryChicken => 'Poulet';

  @override
  String get categoryVegetables => 'Légumes';

  @override
  String get categoryDesserts => 'Desserts';

  @override
  String get categoryBreads => 'Pains';

  @override
  String get categoryHealthy => 'Équilibré';

  @override
  String get categoryAlgerian => 'Plats algériens';

  @override
  String get categoryAsian => 'Plats asiatiques';

  @override
  String get todaysPick => 'Le choix du jour';

  @override
  String get tipOfTheDay => 'Astuce du jour';

  @override
  String get surpriseMe => 'Surprenez-moi';

  @override
  String get surpriseMeHint => 'Ouvrir une recette au hasard';

  @override
  String get tipSalt =>
      'Salez l\'eau des pâtes jusqu\'à ce qu\'elle ait le goût d\'un bouillon léger.';

  @override
  String get tipRest =>
      'Laissez reposer la viande quelques minutes avant de la couper pour qu\'elle reste juteuse.';

  @override
  String get tipHotPan =>
      'Chauffez la poêle avant d\'y mettre les aliments pour obtenir une croûte dorée.';

  @override
  String get tipRead => 'Lisez toute la recette avant de commencer à cuisiner.';

  @override
  String get tipHerbs =>
      'Ajoutez les herbes fraîches à la fin pour garder leur goût.';
}
