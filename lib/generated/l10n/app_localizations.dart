import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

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
  static const List<Locale> supportedLocales = <Locale>[Locale('fr')];

  /// No description provided for @welcomeBack.
  ///
  /// In fr, this message translates to:
  /// **'Welcome'**
  String get welcomeBack;

  /// No description provided for @signInToAccessAccount.
  ///
  /// In fr, this message translates to:
  /// **'Connectez-vous pour accéder à votre compte'**
  String get signInToAccessAccount;

  /// No description provided for @email.
  ///
  /// In fr, this message translates to:
  /// **'E-mail'**
  String get email;

  /// No description provided for @password.
  ///
  /// In fr, this message translates to:
  /// **'Mot de passe'**
  String get password;

  /// No description provided for @rememberMe.
  ///
  /// In fr, this message translates to:
  /// **'Se souvenir de moi'**
  String get rememberMe;

  /// No description provided for @forgotPassword.
  ///
  /// In fr, this message translates to:
  /// **'Mot de passe oublié?'**
  String get forgotPassword;

  /// No description provided for @signIn.
  ///
  /// In fr, this message translates to:
  /// **'Se connecter'**
  String get signIn;

  /// No description provided for @dontHaveAnAccount.
  ///
  /// In fr, this message translates to:
  /// **'Vous n\'avez pas de compte? '**
  String get dontHaveAnAccount;

  /// No description provided for @signUp.
  ///
  /// In fr, this message translates to:
  /// **'S\'inscrire'**
  String get signUp;

  /// No description provided for @createAccount.
  ///
  /// In fr, this message translates to:
  /// **'Créer un compte'**
  String get createAccount;

  /// No description provided for @joinCommunity.
  ///
  /// In fr, this message translates to:
  /// **'Rejoignez la communauté des récompenses de la pharmacie'**
  String get joinCommunity;

  /// No description provided for @uploadProfilePicture.
  ///
  /// In fr, this message translates to:
  /// **'Télécharger une photo de profil'**
  String get uploadProfilePicture;

  /// No description provided for @allFieldsRequired.
  ///
  /// In fr, this message translates to:
  /// **'* Tous les champs sont obligatoires'**
  String get allFieldsRequired;

  /// No description provided for @firstName.
  ///
  /// In fr, this message translates to:
  /// **'Prénom'**
  String get firstName;

  /// No description provided for @lastName.
  ///
  /// In fr, this message translates to:
  /// **'Nom de famille'**
  String get lastName;

  /// No description provided for @emailAddress.
  ///
  /// In fr, this message translates to:
  /// **'Adresse e-mail'**
  String get emailAddress;

  /// No description provided for @phoneNumber.
  ///
  /// In fr, this message translates to:
  /// **'Numéro de téléphone'**
  String get phoneNumber;

  /// No description provided for @dateOfBirth.
  ///
  /// In fr, this message translates to:
  /// **'Date de naissance'**
  String get dateOfBirth;

  /// No description provided for @yourPharmacy.
  ///
  /// In fr, this message translates to:
  /// **'Votre pharmacie'**
  String get yourPharmacy;

  /// No description provided for @pointOfSale.
  ///
  /// In fr, this message translates to:
  /// **'Point de vente'**
  String get pointOfSale;

  /// No description provided for @confirmPassword.
  ///
  /// In fr, this message translates to:
  /// **'Confirmez le mot de passe'**
  String get confirmPassword;

  /// No description provided for @agreeToTerms.
  ///
  /// In fr, this message translates to:
  /// **'J\'accepte les conditions d\'utilisation et la politique de confidentialité'**
  String get agreeToTerms;

  /// No description provided for @iAccept.
  ///
  /// In fr, this message translates to:
  /// **'J\'accepte '**
  String get iAccept;

  /// No description provided for @byContinuingYouAgree.
  ///
  /// In fr, this message translates to:
  /// **'En continuant, vous acceptez '**
  String get byContinuingYouAgree;

  /// No description provided for @termsAndPrivacy.
  ///
  /// In fr, this message translates to:
  /// **'les conditions d\'utilisation et la politique de confidentialité'**
  String get termsAndPrivacy;

  /// No description provided for @alreadyHaveAccount.
  ///
  /// In fr, this message translates to:
  /// **'Vous avez déjà un compte? '**
  String get alreadyHaveAccount;

  /// No description provided for @selectYourPharmacy.
  ///
  /// In fr, this message translates to:
  /// **'Sélectionnez votre pharmacie'**
  String get selectYourPharmacy;

  /// No description provided for @selectYourCity.
  ///
  /// In fr, this message translates to:
  /// **'Sélectionnez votre ville'**
  String get selectYourCity;

  /// No description provided for @pleaseSelectPharmacy.
  ///
  /// In fr, this message translates to:
  /// **'Veuillez sélectionner une pharmacie'**
  String get pleaseSelectPharmacy;

  /// No description provided for @resetPassword.
  ///
  /// In fr, this message translates to:
  /// **'Réinitialiser le mot de passe'**
  String get resetPassword;

  /// No description provided for @resetPasswordInstructions.
  ///
  /// In fr, this message translates to:
  /// **'Entrez votre adresse e-mail et nous vous enverrons un lien pour réinitialiser votre mot de passe.'**
  String get resetPasswordInstructions;

  /// No description provided for @sendResetLink.
  ///
  /// In fr, this message translates to:
  /// **'Envoyer le lien de réinitialisation'**
  String get sendResetLink;

  /// No description provided for @checkYourEmail.
  ///
  /// In fr, this message translates to:
  /// **'Vérifiez votre e-mail'**
  String get checkYourEmail;

  /// No description provided for @passwordResetLinkSent.
  ///
  /// In fr, this message translates to:
  /// **'Nous avons envoyé un lien de réinitialisation de mot de passe à :'**
  String get passwordResetLinkSent;

  /// No description provided for @passwordResetExpiration.
  ///
  /// In fr, this message translates to:
  /// **'Vérifiez votre e-mail et cliquez sur le lien pour réinitialiser votre mot de passe. Le lien expirera dans 24 heures.'**
  String get passwordResetExpiration;

  /// No description provided for @sendAgain.
  ///
  /// In fr, this message translates to:
  /// **'Renvoyer'**
  String get sendAgain;

  /// No description provided for @backToSignIn.
  ///
  /// In fr, this message translates to:
  /// **'Retour à la connexion'**
  String get backToSignIn;

  /// No description provided for @accountPendingApproval.
  ///
  /// In fr, this message translates to:
  /// **'Compte en attente d\'approbation'**
  String get accountPendingApproval;

  /// No description provided for @accountPendingApprovalMessage.
  ///
  /// In fr, this message translates to:
  /// **'Votre compte a été créé avec succès et est en attente d\'approbation par un administrateur. Veuillez revenir plus tard.'**
  String get accountPendingApprovalMessage;

  /// No description provided for @logOut.
  ///
  /// In fr, this message translates to:
  /// **'Se déconnecter'**
  String get logOut;

  /// No description provided for @welcome.
  ///
  /// In fr, this message translates to:
  /// **'Bienvenue'**
  String get welcome;

  /// No description provided for @totalPoints.
  ///
  /// In fr, this message translates to:
  /// **'POINTS TOTAUX'**
  String get totalPoints;

  /// No description provided for @currentBalance.
  ///
  /// In fr, this message translates to:
  /// **'solde actuel'**
  String get currentBalance;

  /// No description provided for @points.
  ///
  /// In fr, this message translates to:
  /// **'Points'**
  String get points;

  /// No description provided for @usablePoints.
  ///
  /// In fr, this message translates to:
  /// **'Points utilisables'**
  String get usablePoints;

  /// No description provided for @rank.
  ///
  /// In fr, this message translates to:
  /// **'RANG'**
  String get rank;

  /// No description provided for @badges.
  ///
  /// In fr, this message translates to:
  /// **'BADGES'**
  String get badges;

  /// No description provided for @challenges.
  ///
  /// In fr, this message translates to:
  /// **'DÉFIS'**
  String get challenges;

  /// No description provided for @goals.
  ///
  /// In fr, this message translates to:
  /// **'Objectifs'**
  String get goals;

  /// No description provided for @weeklyQuiz.
  ///
  /// In fr, this message translates to:
  /// **'Quiz de la semaine'**
  String get weeklyQuiz;

  /// No description provided for @testYourKnowledge.
  ///
  /// In fr, this message translates to:
  /// **'Testez vos connaissances pharmaceutiques'**
  String get testYourKnowledge;

  /// No description provided for @takeQuiz.
  ///
  /// In fr, this message translates to:
  /// **'Faire le quiz'**
  String get takeQuiz;

  /// No description provided for @activeGoals.
  ///
  /// In fr, this message translates to:
  /// **'Objectifs actifs'**
  String get activeGoals;

  /// No description provided for @noActiveGoals.
  ///
  /// In fr, this message translates to:
  /// **'Aucun objectif actif.'**
  String get noActiveGoals;

  /// No description provided for @checkBackSoon.
  ///
  /// In fr, this message translates to:
  /// **'Revenez bientôt pour de nouveaux objectifs !'**
  String get checkBackSoon;

  /// No description provided for @complete.
  ///
  /// In fr, this message translates to:
  /// **'Terminé'**
  String get complete;

  /// No description provided for @progressDetails.
  ///
  /// In fr, this message translates to:
  /// **'Détails de la progression'**
  String get progressDetails;

  /// No description provided for @viewRules.
  ///
  /// In fr, this message translates to:
  /// **'Voir les règles'**
  String get viewRules;

  /// No description provided for @trackProgress.
  ///
  /// In fr, this message translates to:
  /// **'Suivre la progression'**
  String get trackProgress;

  /// No description provided for @leaderboard.
  ///
  /// In fr, this message translates to:
  /// **'Classement'**
  String get leaderboard;

  /// No description provided for @daily.
  ///
  /// In fr, this message translates to:
  /// **'Quotidien'**
  String get daily;

  /// No description provided for @weekly.
  ///
  /// In fr, this message translates to:
  /// **'Hebdo'**
  String get weekly;

  /// No description provided for @monthly.
  ///
  /// In fr, this message translates to:
  /// **'Mensuel'**
  String get monthly;

  /// No description provided for @yearly.
  ///
  /// In fr, this message translates to:
  /// **'Annuel'**
  String get yearly;

  /// No description provided for @yourRank.
  ///
  /// In fr, this message translates to:
  /// **'VOTRE RANG'**
  String get yourRank;

  /// No description provided for @outOfEmployees.
  ///
  /// In fr, this message translates to:
  /// **'sur {count} employés'**
  String outOfEmployees(Object count);

  /// No description provided for @topPerformers.
  ///
  /// In fr, this message translates to:
  /// **'MEILLEURS PERFORMANTS'**
  String get topPerformers;

  /// No description provided for @allEmployees.
  ///
  /// In fr, this message translates to:
  /// **'TOUS LES EMPLOYÉS'**
  String get allEmployees;

  /// No description provided for @myPersonalDetails.
  ///
  /// In fr, this message translates to:
  /// **'Mes informations personnelles'**
  String get myPersonalDetails;

  /// No description provided for @fullName.
  ///
  /// In fr, this message translates to:
  /// **'Nom complet'**
  String get fullName;

  /// No description provided for @phone.
  ///
  /// In fr, this message translates to:
  /// **'Téléphone'**
  String get phone;

  /// No description provided for @updateProfile.
  ///
  /// In fr, this message translates to:
  /// **'Mettre à jour le profil'**
  String get updateProfile;

  /// No description provided for @disconnect.
  ///
  /// In fr, this message translates to:
  /// **'Se déconnecter'**
  String get disconnect;

  /// No description provided for @rewardsAndRedeem.
  ///
  /// In fr, this message translates to:
  /// **'Récompenses & échanges de points'**
  String get rewardsAndRedeem;

  /// No description provided for @allTimeRewardPoints.
  ///
  /// In fr, this message translates to:
  /// **'Total des points de récompense gagnés : {points}'**
  String allTimeRewardPoints(Object points);

  /// No description provided for @viewRewardPointsHistory.
  ///
  /// In fr, this message translates to:
  /// **'Voir l\'historique des points de récompense'**
  String get viewRewardPointsHistory;

  /// No description provided for @redeemYourPoints.
  ///
  /// In fr, this message translates to:
  /// **'Échanger mes points'**
  String get redeemYourPoints;

  /// No description provided for @noRewardsAvailable.
  ///
  /// In fr, this message translates to:
  /// **'Aucune récompense disponible'**
  String get noRewardsAvailable;

  /// No description provided for @cancel.
  ///
  /// In fr, this message translates to:
  /// **'Annuler'**
  String get cancel;

  /// No description provided for @redeem.
  ///
  /// In fr, this message translates to:
  /// **'Échanger'**
  String get redeem;

  /// No description provided for @confirmDeletion.
  ///
  /// In fr, this message translates to:
  /// **'Confirmer la suppression'**
  String get confirmDeletion;

  /// No description provided for @confirmDeletionMessage.
  ///
  /// In fr, this message translates to:
  /// **'Êtes-vous sûr de vouloir supprimer cette vente ? Cette action est irréversible.'**
  String get confirmDeletionMessage;

  /// No description provided for @delete.
  ///
  /// In fr, this message translates to:
  /// **'Supprimer'**
  String get delete;

  /// No description provided for @yourPosition.
  ///
  /// In fr, this message translates to:
  /// **'Votre position'**
  String get yourPosition;

  /// No description provided for @selectPosition.
  ///
  /// In fr, this message translates to:
  /// **'Sélectionnez votre position'**
  String get selectPosition;

  /// No description provided for @pleaseSelectPosition.
  ///
  /// In fr, this message translates to:
  /// **'Veuillez sélectionner votre position'**
  String get pleaseSelectPosition;

  /// No description provided for @city.
  ///
  /// In fr, this message translates to:
  /// **'Votre ville'**
  String get city;

  /// No description provided for @pharmacienTitulaire.
  ///
  /// In fr, this message translates to:
  /// **'Pharmacien titulaire'**
  String get pharmacienTitulaire;

  /// No description provided for @pharmacienAssistant.
  ///
  /// In fr, this message translates to:
  /// **'Pharmacien assistant'**
  String get pharmacienAssistant;

  /// No description provided for @preparateur.
  ///
  /// In fr, this message translates to:
  /// **'Préparateur'**
  String get preparateur;

  /// No description provided for @responsableParapharmacie.
  ///
  /// In fr, this message translates to:
  /// **'Responsable parapharmacie'**
  String get responsableParapharmacie;

  /// No description provided for @preparateurOfficine.
  ///
  /// In fr, this message translates to:
  /// **'Préparateur·rice'**
  String get preparateurOfficine;

  /// No description provided for @scanBarcodeHere.
  ///
  /// In fr, this message translates to:
  /// **'Scannez le code-barres ici'**
  String get scanBarcodeHere;

  /// No description provided for @scannedProduct.
  ///
  /// In fr, this message translates to:
  /// **'Produit'**
  String get scannedProduct;

  /// No description provided for @productDetailsAppearHere.
  ///
  /// In fr, this message translates to:
  /// **'Les détails du produit apparaîtront ici.'**
  String get productDetailsAppearHere;

  /// No description provided for @saleDetails.
  ///
  /// In fr, this message translates to:
  /// **'Détails de la vente'**
  String get saleDetails;

  /// No description provided for @availableStock.
  ///
  /// In fr, this message translates to:
  /// **'Stock disponible'**
  String get availableStock;

  /// No description provided for @quantity.
  ///
  /// In fr, this message translates to:
  /// **'Quantité'**
  String get quantity;

  /// No description provided for @recommendedPrice.
  ///
  /// In fr, this message translates to:
  /// **'Prix recommandé'**
  String get recommendedPrice;

  /// No description provided for @usageTips.
  ///
  /// In fr, this message translates to:
  /// **'Conseil d\'utilisation'**
  String get usageTips;

  /// No description provided for @protocol.
  ///
  /// In fr, this message translates to:
  /// **'Produits à proposer avec'**
  String get protocol;

  /// No description provided for @activeCampaigns.
  ///
  /// In fr, this message translates to:
  /// **'Campagnes actives'**
  String get activeCampaigns;

  /// No description provided for @relatedGoals.
  ///
  /// In fr, this message translates to:
  /// **'Objectifs associés'**
  String get relatedGoals;

  /// No description provided for @recommendedWith.
  ///
  /// In fr, this message translates to:
  /// **'Produits à proposer avec'**
  String get recommendedWith;

  /// No description provided for @confirmSale.
  ///
  /// In fr, this message translates to:
  /// **'Confirmer la vente'**
  String get confirmSale;

  /// No description provided for @updateSale.
  ///
  /// In fr, this message translates to:
  /// **'Mettre à jour la vente'**
  String get updateSale;

  /// No description provided for @outOfStock.
  ///
  /// In fr, this message translates to:
  /// **'En rupture de stock'**
  String get outOfStock;

  /// No description provided for @description.
  ///
  /// In fr, this message translates to:
  /// **'Description'**
  String get description;

  /// No description provided for @composition.
  ///
  /// In fr, this message translates to:
  /// **'Composition'**
  String get composition;

  /// No description provided for @salesHistory.
  ///
  /// In fr, this message translates to:
  /// **'Historique des ventes'**
  String get salesHistory;

  /// No description provided for @noSalesRecorded.
  ///
  /// In fr, this message translates to:
  /// **'Aucune vente enregistrée pour cette période.'**
  String get noSalesRecorded;

  /// No description provided for @start.
  ///
  /// In fr, this message translates to:
  /// **'Début :'**
  String get start;

  /// No description provided for @end.
  ///
  /// In fr, this message translates to:
  /// **'Fin :'**
  String get end;

  /// No description provided for @select.
  ///
  /// In fr, this message translates to:
  /// **'Sélectionner'**
  String get select;

  /// No description provided for @clear.
  ///
  /// In fr, this message translates to:
  /// **'Effacer'**
  String get clear;

  /// No description provided for @filter.
  ///
  /// In fr, this message translates to:
  /// **'Filtrer'**
  String get filter;

  /// No description provided for @dateFilter.
  ///
  /// In fr, this message translates to:
  /// **'Filtre par date'**
  String get dateFilter;

  /// No description provided for @navHome.
  ///
  /// In fr, this message translates to:
  /// **'Accueil'**
  String get navHome;

  /// No description provided for @navChallenges.
  ///
  /// In fr, this message translates to:
  /// **'Formations'**
  String get navChallenges;

  /// No description provided for @navLeaderboard.
  ///
  /// In fr, this message translates to:
  /// **'Actualités'**
  String get navLeaderboard;

  /// No description provided for @navHistory.
  ///
  /// In fr, this message translates to:
  /// **'Historique'**
  String get navHistory;

  /// No description provided for @welcomeMessage.
  ///
  /// In fr, this message translates to:
  /// **'Bienvenue !'**
  String get welcomeMessage;

  /// No description provided for @welcomeUser.
  ///
  /// In fr, this message translates to:
  /// **'Bienvenue, {name} !'**
  String welcomeUser(Object name);

  /// No description provided for @today.
  ///
  /// In fr, this message translates to:
  /// **'Auj.'**
  String get today;

  /// No description provided for @mon.
  ///
  /// In fr, this message translates to:
  /// **'Lun'**
  String get mon;

  /// No description provided for @tue.
  ///
  /// In fr, this message translates to:
  /// **'Mar'**
  String get tue;

  /// No description provided for @wed.
  ///
  /// In fr, this message translates to:
  /// **'Mer'**
  String get wed;

  /// No description provided for @thu.
  ///
  /// In fr, this message translates to:
  /// **'Jeu'**
  String get thu;

  /// No description provided for @fri.
  ///
  /// In fr, this message translates to:
  /// **'Ven'**
  String get fri;

  /// No description provided for @sat.
  ///
  /// In fr, this message translates to:
  /// **'Sam'**
  String get sat;

  /// No description provided for @sun.
  ///
  /// In fr, this message translates to:
  /// **'Dim'**
  String get sun;

  /// No description provided for @availableQuizzes.
  ///
  /// In fr, this message translates to:
  /// **'Quiz disponibles'**
  String get availableQuizzes;

  /// No description provided for @noQuizzesAvailable.
  ///
  /// In fr, this message translates to:
  /// **'Aucun quiz disponible'**
  String get noQuizzesAvailable;

  /// No description provided for @questions.
  ///
  /// In fr, this message translates to:
  /// **'Questions'**
  String get questions;

  /// No description provided for @startQuiz.
  ///
  /// In fr, this message translates to:
  /// **'Commencer le quiz'**
  String get startQuiz;

  /// No description provided for @quizzes.
  ///
  /// In fr, this message translates to:
  /// **'Quiz'**
  String get quizzes;

  /// No description provided for @viewAll.
  ///
  /// In fr, this message translates to:
  /// **'Voir tout'**
  String get viewAll;

  /// No description provided for @goalDetails.
  ///
  /// In fr, this message translates to:
  /// **'Détails de l\'objectif'**
  String get goalDetails;

  /// No description provided for @eligibilityCriteria.
  ///
  /// In fr, this message translates to:
  /// **'Critères d\'éligibilité'**
  String get eligibilityCriteria;

  /// No description provided for @eligibleProducts.
  ///
  /// In fr, this message translates to:
  /// **'Produits éligibles'**
  String get eligibleProducts;

  /// No description provided for @eligibleBrands.
  ///
  /// In fr, this message translates to:
  /// **'Marques éligibles'**
  String get eligibleBrands;

  /// No description provided for @eligibleCategories.
  ///
  /// In fr, this message translates to:
  /// **'Catégories éligibles'**
  String get eligibleCategories;

  /// No description provided for @eligibleZones.
  ///
  /// In fr, this message translates to:
  /// **'Zones éligibles'**
  String get eligibleZones;

  /// No description provided for @eligibleClientCategories.
  ///
  /// In fr, this message translates to:
  /// **'Catégories de clients éligibles'**
  String get eligibleClientCategories;

  /// No description provided for @eligiblePharmacies.
  ///
  /// In fr, this message translates to:
  /// **'Pharmacies éligibles'**
  String get eligiblePharmacies;

  /// No description provided for @noSpecificCriteria.
  ///
  /// In fr, this message translates to:
  /// **'Cet objectif s\'applique à toutes les ventes.'**
  String get noSpecificCriteria;

  /// Le nombre d'objectifs actifs affiché dans l'en-tête
  ///
  /// In fr, this message translates to:
  /// **'Vous avez {count} objectifs actifs'**
  String activeGoalsCount(int count);

  /// No description provided for @endsInDays.
  ///
  /// In fr, this message translates to:
  /// **'Termine dans {count}j'**
  String endsInDays(int count);

  /// No description provided for @endsInHours.
  ///
  /// In fr, this message translates to:
  /// **'Termine dans {count}h'**
  String endsInHours(int count);

  /// No description provided for @endsInMinutes.
  ///
  /// In fr, this message translates to:
  /// **'Termine dans {count}m'**
  String endsInMinutes(int count);

  /// No description provided for @endingSoon.
  ///
  /// In fr, this message translates to:
  /// **'Se termine bientôt'**
  String get endingSoon;

  /// La quantité de stock disponible
  ///
  /// In fr, this message translates to:
  /// **'{count,plural, =1{{count} pièce} other{{count} pièces}}'**
  String stockAmount(int count);

  /// No description provided for @allTime.
  ///
  /// In fr, this message translates to:
  /// **'Depuis toujours'**
  String get allTime;

  /// No description provided for @yearlyRank.
  ///
  /// In fr, this message translates to:
  /// **'Rang Annuel'**
  String get yearlyRank;

  /// No description provided for @activeGoal.
  ///
  /// In fr, this message translates to:
  /// **'Objectif Actif'**
  String get activeGoal;

  /// No description provided for @latestBadge.
  ///
  /// In fr, this message translates to:
  /// **'Dernier Badge'**
  String get latestBadge;

  /// No description provided for @noBadgesEarned.
  ///
  /// In fr, this message translates to:
  /// **'Aucun badge gagné.'**
  String get noBadgesEarned;

  /// Points disponibles après déductions en attente
  ///
  /// In fr, this message translates to:
  /// **'Disponible: {points} pts'**
  String availablePoints(int points);

  /// Points en attente d'approbation
  ///
  /// In fr, this message translates to:
  /// **'{points} pts en attente d\'approbation'**
  String pendingPoints(int points);

  /// No description provided for @pluxeeCredits.
  ///
  /// In fr, this message translates to:
  /// **'Récompenses & échanges de points'**
  String get pluxeeCredits;

  /// No description provided for @redeemPluxeeCredits.
  ///
  /// In fr, this message translates to:
  /// **'Échanger des crédits Pluxee'**
  String get redeemPluxeeCredits;

  /// No description provided for @howItWorks.
  ///
  /// In fr, this message translates to:
  /// **'Échanger mes points – Comment ça marche ?'**
  String get howItWorks;

  /// No description provided for @choosePointsToConvert.
  ///
  /// In fr, this message translates to:
  /// **'Choisissez le nombre de points que vous souhaitez convertir'**
  String get choosePointsToConvert;

  /// No description provided for @submitForReview.
  ///
  /// In fr, this message translates to:
  /// **'Validez votre demande en un clic'**
  String get submitForReview;

  /// No description provided for @onceApproved.
  ///
  /// In fr, this message translates to:
  /// **'Votre demande sera prise en charge et une réponse vous sera communiquée sous 72 heures ouvrées.'**
  String get onceApproved;

  /// No description provided for @conversionRate.
  ///
  /// In fr, this message translates to:
  /// **'{points} points = 1 crédit Pluxee'**
  String conversionRate(int points);

  /// No description provided for @redeemPointsNow.
  ///
  /// In fr, this message translates to:
  /// **'Échanger vos points'**
  String get redeemPointsNow;

  /// No description provided for @pendingRequests.
  ///
  /// In fr, this message translates to:
  /// **'Demandes en attente'**
  String get pendingRequests;

  /// No description provided for @redemptionHistory.
  ///
  /// In fr, this message translates to:
  /// **'Historique des échanges'**
  String get redemptionHistory;

  /// No description provided for @viewRedemptionHistory.
  ///
  /// In fr, this message translates to:
  /// **'Voir l\'historique des échanges'**
  String get viewRedemptionHistory;

  /// No description provided for @noRedemptionHistory.
  ///
  /// In fr, this message translates to:
  /// **'Aucun historique d\'échange'**
  String get noRedemptionHistory;

  /// No description provided for @noRedemptionHistoryMessage.
  ///
  /// In fr, this message translates to:
  /// **'Vous n\'avez pas encore fait de demande d\'échange.'**
  String get noRedemptionHistoryMessage;

  /// No description provided for @pointsToRedeem.
  ///
  /// In fr, this message translates to:
  /// **'Points à échanger'**
  String get pointsToRedeem;

  /// No description provided for @enterAmount.
  ///
  /// In fr, this message translates to:
  /// **'Entrez le montant'**
  String get enterAmount;

  /// No description provided for @youWillReceive.
  ///
  /// In fr, this message translates to:
  /// **'Vous recevrez:'**
  String get youWillReceive;

  /// No description provided for @pluxeeCreditsAmount.
  ///
  /// In fr, this message translates to:
  /// **'{amount} crédits Pluxee'**
  String pluxeeCreditsAmount(String amount);

  /// No description provided for @minimumRedemptionAmount.
  ///
  /// In fr, this message translates to:
  /// **'Montant minimum d\'échange: {amount} pts'**
  String minimumRedemptionAmount(Object amount);

  /// No description provided for @submitRequest.
  ///
  /// In fr, this message translates to:
  /// **'Soumettre'**
  String get submitRequest;

  /// No description provided for @requestSubmittedSuccess.
  ///
  /// In fr, this message translates to:
  /// **'Demande soumise avec succès ! Elle sera examinée par un administrateur.'**
  String get requestSubmittedSuccess;

  /// No description provided for @requestedDate.
  ///
  /// In fr, this message translates to:
  /// **'Demandé'**
  String get requestedDate;

  /// No description provided for @processedDate.
  ///
  /// In fr, this message translates to:
  /// **'Traité'**
  String get processedDate;

  /// No description provided for @statusPending.
  ///
  /// In fr, this message translates to:
  /// **'En attente'**
  String get statusPending;

  /// No description provided for @statusApproved.
  ///
  /// In fr, this message translates to:
  /// **'Approuvé'**
  String get statusApproved;

  /// No description provided for @statusRejected.
  ///
  /// In fr, this message translates to:
  /// **'Rejeté'**
  String get statusRejected;

  /// No description provided for @tapToViewReason.
  ///
  /// In fr, this message translates to:
  /// **'Appuyez pour voir la raison du rejet'**
  String get tapToViewReason;

  /// No description provided for @rejectionReason.
  ///
  /// In fr, this message translates to:
  /// **'Raison du rejet'**
  String get rejectionReason;

  /// No description provided for @noReasonProvided.
  ///
  /// In fr, this message translates to:
  /// **'Aucune raison fournie'**
  String get noReasonProvided;

  /// No description provided for @close.
  ///
  /// In fr, this message translates to:
  /// **'Fermer'**
  String get close;

  /// No description provided for @pointsPendingApproval.
  ///
  /// In fr, this message translates to:
  /// **'{points} points en attente d\'approbation'**
  String pointsPendingApproval(double points);

  /// No description provided for @productNotAvailable.
  ///
  /// In fr, this message translates to:
  /// **'Produit non disponible'**
  String get productNotAvailable;

  /// No description provided for @productNotAvailableMessage.
  ///
  /// In fr, this message translates to:
  /// **'Ce produit n\'est pas disponible pour le moment. Veuillez réessayer plus tard.'**
  String get productNotAvailableMessage;

  /// No description provided for @goBack.
  ///
  /// In fr, this message translates to:
  /// **'Retour'**
  String get goBack;

  /// No description provided for @pointsAccumulatedToDate.
  ///
  /// In fr, this message translates to:
  /// **'Points cumulés\nà ce jour'**
  String get pointsAccumulatedToDate;

  /// No description provided for @currentPointsBalance.
  ///
  /// In fr, this message translates to:
  /// **'Solde de points\nutilisables'**
  String get currentPointsBalance;

  /// No description provided for @rankingOn.
  ///
  /// In fr, this message translates to:
  /// **'Classement sur xx inscrits'**
  String get rankingOn;

  /// No description provided for @outOf.
  ///
  /// In fr, this message translates to:
  /// **'sur {count} inscrits'**
  String outOf(int count);

  /// No description provided for @performanceTracking.
  ///
  /// In fr, this message translates to:
  /// **'Suivi des\nperformances'**
  String get performanceTracking;

  /// No description provided for @objectives.
  ///
  /// In fr, this message translates to:
  /// **'Objectifs'**
  String get objectives;

  /// No description provided for @lastBadge.
  ///
  /// In fr, this message translates to:
  /// **'Dernier badge'**
  String get lastBadge;

  /// No description provided for @nationalRanking.
  ///
  /// In fr, this message translates to:
  /// **'Classement national'**
  String get nationalRanking;

  /// No description provided for @rankOnMychallenge.
  ///
  /// In fr, this message translates to:
  /// **'{rank}e sur {total} inscrits sur mychallenge'**
  String rankOnMychallenge(String rank, int total);

  /// No description provided for @nationalPodium.
  ///
  /// In fr, this message translates to:
  /// **'Le podium national'**
  String get nationalPodium;

  /// No description provided for @myNationalPosition.
  ///
  /// In fr, this message translates to:
  /// **'Ma position sur le classement national'**
  String get myNationalPosition;

  /// No description provided for @badgeEarned.
  ///
  /// In fr, this message translates to:
  /// **'Badge gagné !'**
  String get badgeEarned;

  /// No description provided for @awardedOn.
  ///
  /// In fr, this message translates to:
  /// **'Attribué le {date}'**
  String awardedOn(String date);

  /// No description provided for @progress.
  ///
  /// In fr, this message translates to:
  /// **'Progression'**
  String get progress;

  /// No description provided for @badgesLeft.
  ///
  /// In fr, this message translates to:
  /// **'Badge(s) restant(s)'**
  String get badgesLeft;

  /// No description provided for @target.
  ///
  /// In fr, this message translates to:
  /// **'Cible'**
  String get target;

  /// No description provided for @eventPeriod.
  ///
  /// In fr, this message translates to:
  /// **'Période de l\'événement'**
  String get eventPeriod;

  /// No description provided for @to.
  ///
  /// In fr, this message translates to:
  /// **'à'**
  String get to;

  /// No description provided for @metric.
  ///
  /// In fr, this message translates to:
  /// **'Métrique'**
  String get metric;

  /// No description provided for @scope.
  ///
  /// In fr, this message translates to:
  /// **'Portée'**
  String get scope;

  /// No description provided for @brands.
  ///
  /// In fr, this message translates to:
  /// **'Marques'**
  String get brands;

  /// No description provided for @categories.
  ///
  /// In fr, this message translates to:
  /// **'Catégories'**
  String get categories;

  /// No description provided for @products.
  ///
  /// In fr, this message translates to:
  /// **'Produits'**
  String get products;

  /// No description provided for @specificProducts.
  ///
  /// In fr, this message translates to:
  /// **'{count} produits spécifiques'**
  String specificProducts(int count);

  /// No description provided for @loyaltyPoints.
  ///
  /// In fr, this message translates to:
  /// **'Points cumulés'**
  String get loyaltyPoints;

  /// No description provided for @totalRevenue.
  ///
  /// In fr, this message translates to:
  /// **'Revenu total'**
  String get totalRevenue;

  /// No description provided for @quantitySold.
  ///
  /// In fr, this message translates to:
  /// **'Quantité vendue'**
  String get quantitySold;

  /// No description provided for @badgeRewardPoints.
  ///
  /// In fr, this message translates to:
  /// **'Points accordés'**
  String get badgeRewardPoints;

  /// No description provided for @badgeAwarded.
  ///
  /// In fr, this message translates to:
  /// **'Badge attribué'**
  String get badgeAwarded;

  /// No description provided for @badgeLocked.
  ///
  /// In fr, this message translates to:
  /// **'Badge verrouillé'**
  String get badgeLocked;

  /// No description provided for @showLess.
  ///
  /// In fr, this message translates to:
  /// **'Voir moins'**
  String get showLess;

  /// No description provided for @noBadgesAvailable.
  ///
  /// In fr, this message translates to:
  /// **'Aucun badge disponible.'**
  String get noBadgesAvailable;

  /// No description provided for @noBadgesInCategory.
  ///
  /// In fr, this message translates to:
  /// **'Aucun badge dans cette catégorie pour le moment.'**
  String get noBadgesInCategory;

  /// No description provided for @pointsLabel.
  ///
  /// In fr, this message translates to:
  /// **'Points accordées'**
  String get pointsLabel;

  /// No description provided for @rewardLabel.
  ///
  /// In fr, this message translates to:
  /// **'Récompense'**
  String get rewardLabel;

  /// No description provided for @customRewardLabel.
  ///
  /// In fr, this message translates to:
  /// **'Récompense'**
  String get customRewardLabel;

  /// No description provided for @manualSale.
  ///
  /// In fr, this message translates to:
  /// **'Vente manuelle'**
  String get manualSale;

  /// No description provided for @searchProducts.
  ///
  /// In fr, this message translates to:
  /// **'Rechercher des produits...'**
  String get searchProducts;

  /// No description provided for @search.
  ///
  /// In fr, this message translates to:
  /// **'Rechercher...'**
  String get search;

  /// No description provided for @quizResults.
  ///
  /// In fr, this message translates to:
  /// **'Résultats du quiz'**
  String get quizResults;

  /// No description provided for @congratulations.
  ///
  /// In fr, this message translates to:
  /// **'Félicitations !'**
  String get congratulations;

  /// No description provided for @goodEffort.
  ///
  /// In fr, this message translates to:
  /// **'Merci pour votre participation !'**
  String get goodEffort;

  /// No description provided for @reviewYourAnswers.
  ///
  /// In fr, this message translates to:
  /// **'Consulter vos réponses'**
  String get reviewYourAnswers;

  /// No description provided for @done.
  ///
  /// In fr, this message translates to:
  /// **'Terminé'**
  String get done;

  /// No description provided for @youEarnedPoints.
  ///
  /// In fr, this message translates to:
  /// **'Bravo, vous avez gagné {points} points au quiz !'**
  String youEarnedPoints(Object points);

  /// No description provided for @quizNoPointsEarned.
  ///
  /// In fr, this message translates to:
  /// **'Aucun point gagné sur ce quiz'**
  String get quizNoPointsEarned;

  /// No description provided for @questionNumber.
  ///
  /// In fr, this message translates to:
  /// **'Question {number} : {text}'**
  String questionNumber(Object number, Object text);

  /// No description provided for @correctAnswer.
  ///
  /// In fr, this message translates to:
  /// **'Bonne réponse'**
  String get correctAnswer;

  /// No description provided for @incorrectAnswer.
  ///
  /// In fr, this message translates to:
  /// **'Mauvaise réponse'**
  String get incorrectAnswer;

  /// No description provided for @yourAnswer.
  ///
  /// In fr, this message translates to:
  /// **'Votre réponse'**
  String get yourAnswer;

  /// No description provided for @explanation.
  ///
  /// In fr, this message translates to:
  /// **'Explication'**
  String get explanation;

  /// No description provided for @noAnswerSelected.
  ///
  /// In fr, this message translates to:
  /// **'Aucune réponse sélectionnée'**
  String get noAnswerSelected;

  /// No description provided for @chooseCorrectAnswer.
  ///
  /// In fr, this message translates to:
  /// **'Choisissez la bonne réponse'**
  String get chooseCorrectAnswer;

  /// No description provided for @chooseCorrectAnswers.
  ///
  /// In fr, this message translates to:
  /// **'Choisissez les bonnes réponses'**
  String get chooseCorrectAnswers;

  /// No description provided for @myInformation.
  ///
  /// In fr, this message translates to:
  /// **'Mes informations'**
  String get myInformation;

  /// No description provided for @securityCardTitle.
  ///
  /// In fr, this message translates to:
  /// **'Sécurité'**
  String get securityCardTitle;

  /// No description provided for @firstNameHint.
  ///
  /// In fr, this message translates to:
  /// **'Jean'**
  String get firstNameHint;

  /// No description provided for @lastNameHint.
  ///
  /// In fr, this message translates to:
  /// **'Dupont'**
  String get lastNameHint;

  /// No description provided for @emailHint.
  ///
  /// In fr, this message translates to:
  /// **'jean.dupont@email.com'**
  String get emailHint;

  /// No description provided for @phoneHint.
  ///
  /// In fr, this message translates to:
  /// **'Entrez votre numéro de téléphone'**
  String get phoneHint;

  /// No description provided for @dateOfBirthHint.
  ///
  /// In fr, this message translates to:
  /// **'Sélectionnez votre date de naissance'**
  String get dateOfBirthHint;

  /// No description provided for @passwordHint.
  ///
  /// In fr, this message translates to:
  /// **'Au moins 8 caractères'**
  String get passwordHint;

  /// No description provided for @confirmPasswordHint.
  ///
  /// In fr, this message translates to:
  /// **'Confirmez votre mot de passe'**
  String get confirmPasswordHint;

  /// No description provided for @firstNameRequiredError.
  ///
  /// In fr, this message translates to:
  /// **'Ce champ est obligatoire'**
  String get firstNameRequiredError;

  /// No description provided for @lastNameRequiredError.
  ///
  /// In fr, this message translates to:
  /// **'Ce champ est obligatoire'**
  String get lastNameRequiredError;

  /// No description provided for @emailRequiredError.
  ///
  /// In fr, this message translates to:
  /// **'L\'email est requis'**
  String get emailRequiredError;

  /// No description provided for @emailValidError.
  ///
  /// In fr, this message translates to:
  /// **'Veuillez entrer une adresse email valide'**
  String get emailValidError;

  /// No description provided for @phoneRequiredError.
  ///
  /// In fr, this message translates to:
  /// **'Le numéro de téléphone est requis'**
  String get phoneRequiredError;

  /// No description provided for @dobRequiredError.
  ///
  /// In fr, this message translates to:
  /// **'La date de naissance est requise'**
  String get dobRequiredError;

  /// No description provided for @passwordRequiredError.
  ///
  /// In fr, this message translates to:
  /// **'Le mot de passe est requis'**
  String get passwordRequiredError;

  /// No description provided for @passwordLengthError.
  ///
  /// In fr, this message translates to:
  /// **'Le mot de passe doit contenir au moins 8 caractères'**
  String get passwordLengthError;

  /// No description provided for @confirmPasswordRequiredError.
  ///
  /// In fr, this message translates to:
  /// **'Veuillez confirmer votre mot de passe'**
  String get confirmPasswordRequiredError;

  /// No description provided for @passwordMatchError.
  ///
  /// In fr, this message translates to:
  /// **'Les mots de passe ne correspondent pas'**
  String get passwordMatchError;

  /// No description provided for @cityRequiredError.
  ///
  /// In fr, this message translates to:
  /// **'Veuillez sélectionner une ville'**
  String get cityRequiredError;

  /// No description provided for @pharmacyLoadError.
  ///
  /// In fr, this message translates to:
  /// **'Erreur lors du chargement des pharmacies: {error}'**
  String pharmacyLoadError(String error);

  /// No description provided for @noPharmaciesError.
  ///
  /// In fr, this message translates to:
  /// **'Aucune pharmacie disponible.'**
  String get noPharmaciesError;

  /// Affiche le nombre de ventes enregistrées avec la bonne pluralisation
  ///
  /// In fr, this message translates to:
  /// **'{count,plural, =0{Aucune vente enregistrée} =1{1 vente enregistrée} other{{count} ventes enregistrées}}'**
  String salesRecorded(int count);

  /// No description provided for @notifications.
  ///
  /// In fr, this message translates to:
  /// **'Notifications'**
  String get notifications;

  /// No description provided for @markAsRead.
  ///
  /// In fr, this message translates to:
  /// **'Marquer comme lu'**
  String get markAsRead;

  /// No description provided for @noNotifications.
  ///
  /// In fr, this message translates to:
  /// **'Aucune notification'**
  String get noNotifications;

  /// No description provided for @notificationsDescription.
  ///
  /// In fr, this message translates to:
  /// **'Vous serez notifié des nouvelles formations\net badges disponibles'**
  String get notificationsDescription;

  /// No description provided for @notificationDeleted.
  ///
  /// In fr, this message translates to:
  /// **'Notification supprimée'**
  String get notificationDeleted;

  /// No description provided for @formationNotFound.
  ///
  /// In fr, this message translates to:
  /// **'Formation introuvable'**
  String get formationNotFound;

  /// No description provided for @authErrorUserNotFound.
  ///
  /// In fr, this message translates to:
  /// **'Utilisateur introuvable'**
  String get authErrorUserNotFound;

  /// No description provided for @authErrorWrongPassword.
  ///
  /// In fr, this message translates to:
  /// **'Mot de passe incorrect'**
  String get authErrorWrongPassword;

  /// No description provided for @authErrorEmailAlreadyInUse.
  ///
  /// In fr, this message translates to:
  /// **'Cet email est déjà utilisé'**
  String get authErrorEmailAlreadyInUse;

  /// No description provided for @authErrorInvalidEmail.
  ///
  /// In fr, this message translates to:
  /// **'Adresse email invalide'**
  String get authErrorInvalidEmail;

  /// No description provided for @authErrorWeakPassword.
  ///
  /// In fr, this message translates to:
  /// **'Le mot de passe est trop faible'**
  String get authErrorWeakPassword;

  /// No description provided for @authErrorGeneric.
  ///
  /// In fr, this message translates to:
  /// **'Une erreur s\'est produite. Veuillez réessayer.'**
  String get authErrorGeneric;

  /// No description provided for @authErrorTooManyRequests.
  ///
  /// In fr, this message translates to:
  /// **'Trop de tentatives. Veuillez réessayer plus tard.'**
  String get authErrorTooManyRequests;

  /// No description provided for @deleteAccount.
  ///
  /// In fr, this message translates to:
  /// **'Supprimer le compte'**
  String get deleteAccount;

  /// No description provided for @deleteAccountTitle.
  ///
  /// In fr, this message translates to:
  /// **'Confirmer la suppression du compte'**
  String get deleteAccountTitle;

  /// No description provided for @deleteAccountConfirmation.
  ///
  /// In fr, this message translates to:
  /// **'Êtes-vous sûr de vouloir supprimer votre compte ? Cette action est irréversible et toutes vos données seront définitivement supprimées.'**
  String get deleteAccountConfirmation;

  /// No description provided for @deleteAccountConfirm.
  ///
  /// In fr, this message translates to:
  /// **'Supprimer définitivement'**
  String get deleteAccountConfirm;

  /// No description provided for @recentLoginRequiredError.
  ///
  /// In fr, this message translates to:
  /// **'Pour des raisons de sécurité, cette action nécessite une connexion récente. Veuillez vous déconnecter et vous reconnecter avant de supprimer votre compte.'**
  String get recentLoginRequiredError;

  /// No description provided for @saleSuccessMessage.
  ///
  /// In fr, this message translates to:
  /// **'Vente enregistrée avec succès!'**
  String get saleSuccessMessage;

  /// No description provided for @giftAvailableTitle.
  ///
  /// In fr, this message translates to:
  /// **'Cadeau disponible !'**
  String get giftAvailableTitle;

  /// No description provided for @giftAvailableMessage.
  ///
  /// In fr, this message translates to:
  /// **'Cette pharmacie a des cadeaux assignés. Voulez-vous en offrir un au client ?'**
  String get giftAvailableMessage;

  /// No description provided for @noThanks.
  ///
  /// In fr, this message translates to:
  /// **'Non, merci'**
  String get noThanks;

  /// No description provided for @yesOffer.
  ///
  /// In fr, this message translates to:
  /// **'Oui, offrir'**
  String get yesOffer;

  /// No description provided for @offerGift.
  ///
  /// In fr, this message translates to:
  /// **'Offrir un cadeau'**
  String get offerGift;

  /// No description provided for @selectGift.
  ///
  /// In fr, this message translates to:
  /// **'Sélectionner le cadeau'**
  String get selectGift;

  /// No description provided for @giftQuantityHint.
  ///
  /// In fr, this message translates to:
  /// **'Nombre de cadeaux'**
  String get giftQuantityHint;

  /// No description provided for @fieldRequired.
  ///
  /// In fr, this message translates to:
  /// **'Requis'**
  String get fieldRequired;

  /// No description provided for @fieldInvalid.
  ///
  /// In fr, this message translates to:
  /// **'Invalide'**
  String get fieldInvalid;

  /// No description provided for @insufficientStock.
  ///
  /// In fr, this message translates to:
  /// **'Stock insuffisant'**
  String get insufficientStock;

  /// No description provided for @clientInfoOptional.
  ///
  /// In fr, this message translates to:
  /// **'Informations client (Optionnel)'**
  String get clientInfoOptional;

  /// No description provided for @confirm.
  ///
  /// In fr, this message translates to:
  /// **'Confirmer'**
  String get confirm;

  /// No description provided for @giftRecordedSuccess.
  ///
  /// In fr, this message translates to:
  /// **'Cadeau enregistré avec succès'**
  String get giftRecordedSuccess;

  /// No description provided for @errorOccurred.
  ///
  /// In fr, this message translates to:
  /// **'Erreur: {error}'**
  String errorOccurred(String error);

  /// No description provided for @pluxeePointsAvailable.
  ///
  /// In fr, this message translates to:
  /// **'Points Pluxee disponibles'**
  String get pluxeePointsAvailable;

  /// No description provided for @pointsAwaitingValidation.
  ///
  /// In fr, this message translates to:
  /// **'En attente de validation'**
  String get pointsAwaitingValidation;

  /// No description provided for @pointsAvailableInfo.
  ///
  /// In fr, this message translates to:
  /// **'Points validés que vous pouvez convertir en recharge Pluxee.'**
  String get pointsAvailableInfo;

  /// No description provided for @pointsAwaitingValidationInfo.
  ///
  /// In fr, this message translates to:
  /// **'Somme des points de vos ventes enregistrées, pas encore validées.'**
  String get pointsAwaitingValidationInfo;

  /// No description provided for @totalPointsInfo.
  ///
  /// In fr, this message translates to:
  /// **'Total de vos points validés, y compris ceux déjà échangés en Pluxee.'**
  String get totalPointsInfo;

  /// No description provided for @pointsAvailableInfoDermo.
  ///
  /// In fr, this message translates to:
  /// **'Points validés disponibles sur votre compte.'**
  String get pointsAvailableInfoDermo;

  /// No description provided for @totalPointsInfoDermo.
  ///
  /// In fr, this message translates to:
  /// **'Total de vos points validés.'**
  String get totalPointsInfoDermo;

  /// No description provided for @dinarEquivalent.
  ///
  /// In fr, this message translates to:
  /// **'soit {amount} TND'**
  String dinarEquivalent(String amount);

  /// No description provided for @pluxeePointsReserved.
  ///
  /// In fr, this message translates to:
  /// **'{points} pts réservés par une demande Pluxee en cours'**
  String pluxeePointsReserved(String points);

  /// No description provided for @quizPointsCalculating.
  ///
  /// In fr, this message translates to:
  /// **'Calcul de vos points…'**
  String get quizPointsCalculating;

  /// No description provided for @quizPointsToBeConfirmed.
  ///
  /// In fr, this message translates to:
  /// **'Points en attente de confirmation'**
  String get quizPointsToBeConfirmed;

  /// No description provided for @quizCapReached.
  ///
  /// In fr, this message translates to:
  /// **'Plafond des points quiz atteint : les quiz ne peuvent représenter qu’une part limitée de votre total de points. Vous recevez {granted} points sur {requested}.'**
  String quizCapReached(int granted, int requested);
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
      <String>['fr'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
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
