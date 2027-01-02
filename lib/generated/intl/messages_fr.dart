// DO NOT EDIT. This is code generated via package:intl/generate_localized.dart
// This is a library that provides messages for a fr locale. All the
// messages from the main program should be duplicated here with the same
// function name.

// Ignore issues from commonly used lints in this file.
// ignore_for_file:unnecessary_brace_in_string_interps, unnecessary_new
// ignore_for_file:prefer_single_quotes,comment_references, directives_ordering
// ignore_for_file:annotate_overrides,prefer_generic_function_type_aliases
// ignore_for_file:unused_import, file_names, avoid_escaping_inner_quotes
// ignore_for_file:unnecessary_string_interpolations, unnecessary_string_escapes

import 'package:intl/intl.dart';
import 'package:intl/message_lookup_by_library.dart';

final messages = new MessageLookup();

typedef String MessageIfAbsent(String messageStr, List<dynamic> args);

class MessageLookup extends MessageLookupByLibrary {
  String get localeName => 'fr';

  static String m0(note) => "SAIMPEX : ${note}";

  static String m1(name) => "Affecter ${name}";

  static String m2(id) => "ID du panier : ${id}";

  static String m3(x, y) => "Livrées ${x}/${y}";

  static String m4(name) => "Livreur : ${name}";

  static String m5(count) =>
      "Le livreur transporte aussi des commandes d\'autres magasins dans cette tournée : ${count}.";

  static String m6(x, y) => "Récupérées ${x}/${y}";

  static String m7(id) => "Tournée groupée n° ${id}";

  static String m8(code) => "Réservation n° ${code}";

  static String m9(code) => "Commande ${code}";

  static String m10(date) => "Annulée le ${date}";

  static String m11(name) =>
      "${name} ne pourra plus être affecté(e) à de nouvelles réservations tant que vous ne l’aurez pas réactivé(e).";

  static String m12(name) => "Avis sur l\'agent : ${name}";

  static String m13(count) => "${count} avis";

  static String m14(count) => "il y a ${count} j";

  static String m15(count) => "il y a ${count} h";

  static String m16(count) => "il y a ${count} min";

  static String m17(count) => "il y a ${count} j";

  static String m18(count) => "il y a ${count} h";

  static String m19(count) => "il y a ${count} min";

  static String m20(hours) => "Aujourd\'hui : ${hours}";

  static String m21(date) => "Créé le ${date}";

  static String m22(number) => "Véhicule ${number}";

  static String m23(count) =>
      "Le numéro doit contenir ${count} chiffres pour ce pays.";

  static String m24(value) => "${value} MRU";

  static String m25(value) => "${value} MRU par km";

  static String m26(value) => "${value} % de la commande";

  static String m27(hours, minutes) => "Dans ${hours} h ${minutes} min";

  static String m28(minutes) => "Dans ${minutes} min";

  static String m29(count) =>
      "${Intl.plural(count, zero: '0 minute', one: '1 minute', other: '${count} minutes')}";

  static String m30(days) => "Expire dans ${days} jours";

  static String m31(percent) =>
      "Partagés : votre magasin ${percent} %, le client le reste";

  static String m32(count) => "${count} bouteilles vides à récupérer";

  static String m33(count) => "Il y a ${count} jours";

  static String m34(count) => "Il y a ${count} heures";

  static String m35(count) => "Il y a ${count} minutes";

  static String m36(count) => "Choisir ${count}";

  static String m37(count) => "Jusqu\'à ${count}";

  static String m38(group) =>
      "Le minimum de choix ne peut pas dépasser le maximum dans ${group}";

  static String m39(group, max, count) =>
      "${group} autorise ${max} choix mais a ${count} options";

  static String m40(kg) => "Poids réel (${kg} kg)";

  static String m41(kg) => "Estimation du client (${kg} kg)";

  static String m42(rate) => "${rate} MRU / kg";

  static String m43(kg) => "Estimé ${kg} kg";

  static String m44(file) => "Menu exporté : ${file}";

  static String m45(name) =>
      "Voulez-vous vraiment supprimer la catégorie « ${name} » ?";

  static String m46(name) =>
      "Voulez-vous vraiment supprimer l\'étiquette « ${name} » ?";

  static String m47(minutes) => "${minutes} min";

  static String m48(unit) => "MRU / ${unit}";

  static String m49(id) => "COMMANDE #${id}";

  static String m50(count) => "${count} articles";

  static String m51(code) => "Commande ${code}";

  static String m52(code) => "Ordonnance ${code}";

  static String m53(stock) => "${stock} restant(s)";

  static String m54(width, height) =>
      "Elle est petite (${width} x ${height} px). Utilisez une photo plus grande pour un résultat net.";

  static String m55(code, time) =>
      "La précommande ${code} est prévue à ${time}. Merci de la préparer.";

  static String m56(time) => "Masqué jusqu\'à ${time}";

  static String m57(qty) => "Qté : ${qty}";

  static String m58(available, prescribed) =>
      "${available} sur ${prescribed} disponibles";

  static String m59(name) => "Voulez-vous vraiment retirer ${name} du devis ?";

  static String m60(hours, minutes) => "Expire dans ${hours} h ${minutes} min";

  static String m61(minutes) => "Expire dans ${minutes} min";

  static String m62(count) => "ARTICLES (${count})";

  static String m63(count) =>
      "${count} alternative(s) en attente de la réponse du client. Il ne peut pas payer avant de répondre.";

  static String m64(qty, price) => "${qty} × ${price} MRU";

  static String m65(count) => "${count} en stock";

  static String m66(count) => "${count} jours";

  static String m67(reason) => "Raison : ${reason}";

  static String m68(names) =>
      "${names} ont la même photo. Vérifiez que chacun a la bonne photo.";

  static String m69(file) => "Enregistré : ${file}";

  static String m70(date) => "Ajouté le : ${date}";

  static String m71(name) => "par ${name}";

  static String m72(name) => "Voulez-vous vraiment supprimer « ${name} » ?";

  static String m73(id) => "ID STOCK : #${id}";

  static String m74(time) => "Prévue pour ${time}";

  static String m75(code) =>
      "Confirmer cette étape pour la réservation ${code} ?";

  static String m76(date) =>
      "Cette réservation est prévue le ${date}, pas aujourd\'hui.";

  static String m77(count) =>
      "Seulement ${count} articles peuvent être retirés";

  static String m78(count) => "${count} en stock";

  static String m79(minutes) =>
      "Chaque modification est envoyée au client pour validation. Sans réponse sous ${minutes} minutes, elle est acceptée automatiquement, sauf un substitut plus cher, qui est retiré. Les totaux sont recalculés automatiquement.";

  static String m80(qty, amount) => "Commandé : ${qty} · ${amount}";

  static String m81(max) => "Saisissez une quantité de 1 à ${max}.";

  static String m82(name) =>
      "Le client est informé que ${name} n\'est pas disponible.";

  static String m83(qty, amount) => "Nouveau : ${qty} · ${amount}";

  static String m84(time) => "En attente du client · ${time}";

  static String m85(code) => "Commande n° ${code}";

  static String m86(count) => "Précommandes à venir (${count})";

  static String m87(count) => "${count} bouteilles";

  static String m88(count) => "${count} bouteilles restantes";

  static String m89(reason) => "Motif : ${reason}";

  static String m90(name) => "Voulez-vous vraiment supprimer « ${name} » ?";

  static String m91(min, max) => "${min} - ${max} km";

  static String m92(error) =>
      "Erreur lors de l\'acceptation de la commande : ${error}";

  static String m93(error) =>
      "Erreur lors de l\'acceptation de l\'abonnement : ${error}";

  static String m94(error) => "Erreur lors de l\'ajout du produit : ${error}";

  static String m95(error) =>
      "Erreur lors de l\'annulation de la commande : ${error}";

  static String m96(error) =>
      "Erreur lors de la suppression du produit : ${error}";

  static String m97(error) =>
      "Erreur lors du marquage de la commande comme prête : ${error}";

  static String m98(error) =>
      "Erreur lors de la suspension de l\'abonnement : ${error}";

  static String m99(error) =>
      "Erreur lors de la préparation de la commande : ${error}";

  static String m100(error) =>
      "Erreur lors du refus de l\'abonnement : ${error}";

  static String m101(error) =>
      "Erreur lors de la reprise de l\'abonnement : ${error}";

  static String m102(error) =>
      "Erreur lors de la mise à jour du statut : ${error}";

  static String m103(error) =>
      "Erreur lors de la mise à jour du prix : ${error}";

  static String m104(error) =>
      "Erreur lors de la mise à jour du stock : ${error}";

  static String m105(days) => "Tous les ${days} jours";

  static String m106(count) => "Tous ${count}";

  static String m107(count) => "En stock ${count}";

  static String m108(count) => "Stock faible ${count}";

  static String m109(id) => "ID : ${id}";

  static String m110(count) => "${count} images sélectionnées";

  static String m111(date) => "Dernière vente : ${date}";

  static String m112(count) => "+${count} autres produits";

  static String m113(count) => "ARTICLES (${count})";

  static String m114(date) => "Suspendu le : ${date}";

  static String m115(start) => "Début ${start}";

  static String m116(start, end) => "Début ${start} - Fin ${end}";

  static String m117(count) => "(${count} avis)";

  static String m118(count) => "${count} livraisons prévues";

  static String m119(id) => "ID STOCK : ${id}";

  static String m120(open, close) => "Aujourd\'hui : ${open} - ${close}";

  static String m121(name) => "Bienvenue chez ${name} !";

  final messages = _notInlinedMessages(_notInlinedMessages);
  static Map<String, Function> _notInlinedMessages(_) => <String, Function>{
    "aNewUpdateIsAvailableForThisAppPleaseDownload":
        MessageLookupByLibrary.simpleMessage(
          "Une nouvelle mise à jour est disponible pour cette application. Veuillez télécharger la dernière version pour continuer à l’utiliser",
        ),
    "aboutDescription": MessageLookupByLibrary.simpleMessage(
      "Servir des saveurs authentiques avec des ingrédients frais. Spécialisé dans les cuisines continentale et orientale.",
    ),
    "aboutTheRestaurant": MessageLookupByLibrary.simpleMessage(
      "À PROPOS DU RESTAURANT",
    ),
    "aboutTheStore": MessageLookupByLibrary.simpleMessage(
      "À PROPOS DU MAGASIN",
    ),
    "aboutUs": MessageLookupByLibrary.simpleMessage("À propos de nous"),
    "accept": MessageLookupByLibrary.simpleMessage("Accepter"),
    "acceptAndPrint": MessageLookupByLibrary.simpleMessage(
      "Accepter et imprimer",
    ),
    "acceptOrder": MessageLookupByLibrary.simpleMessage("Accepter la commande"),
    "accepted": MessageLookupByLibrary.simpleMessage("Acceptée"),
    "acceptingBookings": MessageLookupByLibrary.simpleMessage(
      "Ouvert · accepte les réservations",
    ),
    "acceptingBookingsHelp": MessageLookupByLibrary.simpleMessage(
      "Désactivez pour arrêter les nouvelles réservations.",
    ),
    "account": MessageLookupByLibrary.simpleMessage("Compte"),
    "accountName": MessageLookupByLibrary.simpleMessage("Nom du compte"),
    "accountNumber": MessageLookupByLibrary.simpleMessage("Numéro de compte"),
    "active": MessageLookupByLibrary.simpleMessage("ACTIF"),
    "activeLabel": MessageLookupByLibrary.simpleMessage("Actif"),
    "add": MessageLookupByLibrary.simpleMessage("Ajouter"),
    "addAddOn": MessageLookupByLibrary.simpleMessage("Ajouter une option"),
    "addCleaner": MessageLookupByLibrary.simpleMessage("Ajouter un agent"),
    "addCoupon": MessageLookupByLibrary.simpleMessage("Ajouter un coupon"),
    "addDeliveryNotesOptional": MessageLookupByLibrary.simpleMessage(
      "Ajouter des instructions de livraison (facultatif)",
    ),
    "addDistanceRange": MessageLookupByLibrary.simpleMessage(
      "Ajouter une tranche de distance",
    ),
    "addItem": MessageLookupByLibrary.simpleMessage("Ajouter un article"),
    "addItemAddedSuccessfully": MessageLookupByLibrary.simpleMessage(
      "Article ajouté avec succès",
    ),
    "addItemFailedToAdd": MessageLookupByLibrary.simpleMessage(
      "Échec de l\'ajout de l\'article",
    ),
    "addItemsTitle": MessageLookupByLibrary.simpleMessage(
      "Ajouter des articles",
    ),
    "addMenuTitle": MessageLookupByLibrary.simpleMessage("Ajouter un menu"),
    "addMoreItems": MessageLookupByLibrary.simpleMessage(
      "Ajouter plus d’articles",
    ),
    "addNewItem": MessageLookupByLibrary.simpleMessage(
      "AJOUTER UN NOUVEL ARTICLE",
    ),
    "addNewMenu": MessageLookupByLibrary.simpleMessage(
      "AJOUTER UN NOUVEAU MENU",
    ),
    "addOnDescriptionHint": MessageLookupByLibrary.simpleMessage(
      "Description courte",
    ),
    "addOnNameHint": MessageLookupByLibrary.simpleMessage(
      "Nom de l\'option, ex. Lavage moteur",
    ),
    "addOnServices": MessageLookupByLibrary.simpleMessage("Services en option"),
    "addPhoto": MessageLookupByLibrary.simpleMessage("Ajouter une photo"),
    "addService": MessageLookupByLibrary.simpleMessage("Ajouter le service"),
    "addVehicleType": MessageLookupByLibrary.simpleMessage(
      "Ajouter un type de véhicule",
    ),
    "addonUnitFlat": MessageLookupByLibrary.simpleMessage("Prix fixe"),
    "addonUnitHour": MessageLookupByLibrary.simpleMessage("Par heure"),
    "addonUnitPiece": MessageLookupByLibrary.simpleMessage("Par article"),
    "addonUnitRoom": MessageLookupByLibrary.simpleMessage("Par pièce (salle)"),
    "addonUnitUnit": MessageLookupByLibrary.simpleMessage("Par unité"),
    "address": MessageLookupByLibrary.simpleMessage("Adresse"),
    "addressNotAvailable": MessageLookupByLibrary.simpleMessage(
      "Adresse non disponible",
    ),
    "adminAdjustment": MessageLookupByLibrary.simpleMessage(
      "Ajustement par l\'administrateur",
    ),
    "adminNote": m0,
    "afterAttributesReferenceYouCanEditTheAttributesListBelow":
        MessageLookupByLibrary.simpleMessage(
          "Après la référence des attributs, vous pouvez modifier la liste des attributs ci-dessous et utiliser l\'ID d\'attribut dans la colonne attribute_id avec sa valeur correspondante.",
        ),
    "afterUploadingYouNeedToEditTheItemsIndividuallyTo":
        MessageLookupByLibrary.simpleMessage(
          "Après le téléchargement, vous devez modifier les éléments individuellement pour définir les images et les variations.",
        ),
    "all": MessageLookupByLibrary.simpleMessage("Tout"),
    "allCategories": MessageLookupByLibrary.simpleMessage(
      "Toutes les catégories",
    ),
    "allItems": MessageLookupByLibrary.simpleMessage("TOUS LES ARTICLES"),
    "allItemsFromThisRestaurant": MessageLookupByLibrary.simpleMessage(
      "Tous les articles de ce restaurant",
    ),
    "allItemsFromThisStore": MessageLookupByLibrary.simpleMessage(
      "Tous les articles de ce magasin",
    ),
    "allMenus": MessageLookupByLibrary.simpleMessage("TOUS LES MENUS"),
    "allRestaurants": MessageLookupByLibrary.simpleMessage(
      "Tous les restaurants",
    ),
    "allRevenue": MessageLookupByLibrary.simpleMessage("Tous les revenus"),
    "allStores": MessageLookupByLibrary.simpleMessage("Tous les magasins"),
    "alreadyOneCouponIsAppliedOnThisOrderIfYou":
        MessageLookupByLibrary.simpleMessage(
          "Un coupon est déjà appliqué à cette commande. Si vous souhaitez appliquer celui-ci, veuillez supprimer le coupon déjà appliqué",
        ),
    "amount": MessageLookupByLibrary.simpleMessage("Montant"),
    "announcement": MessageLookupByLibrary.simpleMessage("Annonce"),
    "anonymous": MessageLookupByLibrary.simpleMessage("Anonyme"),
    "applied": MessageLookupByLibrary.simpleMessage("Appliqué"),
    "apply": MessageLookupByLibrary.simpleMessage("Appliquer"),
    "applyCoupon": MessageLookupByLibrary.simpleMessage("Appliquer le coupon"),
    "applyOn": MessageLookupByLibrary.simpleMessage("Appliqué le"),
    "areYouSureYouWantToActivateThisCoupon":
        MessageLookupByLibrary.simpleMessage(
          "Êtes-vous sûr de vouloir activer ce coupon ?",
        ),
    "areYouSureYouWantToBlockThisCoupon": MessageLookupByLibrary.simpleMessage(
      "Êtes-vous sûr de vouloir bloquer ce coupon ?",
    ),
    "areYouSureYouWantToCancelThisOrder": MessageLookupByLibrary.simpleMessage(
      "Êtes-vous sûr de vouloir annuler cette commande ?",
    ),
    "areYouSureYouWantToClearThisChat": MessageLookupByLibrary.simpleMessage(
      "Êtes-vous sûr de vouloir effacer cette conversation ?",
    ),
    "areYouSureYouWantToDeleteItemFromYour":
        MessageLookupByLibrary.simpleMessage(
          "Êtes-vous sûr de vouloir supprimer cet article de votre panier ?",
        ),
    "areYouSureYouWantToDeleteThisCoupon": MessageLookupByLibrary.simpleMessage(
      "Êtes-vous sûr de vouloir supprimer ce coupon ?",
    ),
    "areYouSureYouWantToDeleteYourAccount":
        MessageLookupByLibrary.simpleMessage(
          "Êtes-vous sûr de vouloir supprimer votre compte ?",
        ),
    "areYouSureYouWantToLogout": MessageLookupByLibrary.simpleMessage(
      "Êtes-vous sûr de vouloir vous déconnecter ?",
    ),
    "areYouSureYouWantToPlaceThisOrder": MessageLookupByLibrary.simpleMessage(
      "Êtes-vous sûr de vouloir passer cette commande ?",
    ),
    "assignCleaner": MessageLookupByLibrary.simpleMessage("Affecter un agent"),
    "assignCleanerNamed": m1,
    "assigned": MessageLookupByLibrary.simpleMessage("ASSIGNÉ"),
    "assignedCleaner": MessageLookupByLibrary.simpleMessage("Agent affecté"),
    "assignedDeliveryPartner": MessageLookupByLibrary.simpleMessage(
      "Partenaire de livraison assigné",
    ),
    "assignedStatus": MessageLookupByLibrary.simpleMessage("Assigné"),
    "attribute": MessageLookupByLibrary.simpleMessage("Attribut"),
    "attributeLabel": MessageLookupByLibrary.simpleMessage("Attribut"),
    "attributesReference": MessageLookupByLibrary.simpleMessage(
      "Référence des attributs",
    ),
    "autoAcceptOrdersOffSubtitle": MessageLookupByLibrary.simpleMessage(
      "Vous acceptez ou refusez vous-même chaque nouvelle commande",
    ),
    "autoAcceptOrdersSubtitle": MessageLookupByLibrary.simpleMessage(
      "Les commandes seront acceptées automatiquement",
    ),
    "autoAcceptOrdersTitle": MessageLookupByLibrary.simpleMessage(
      "Acceptation automatique des commandes",
    ),
    "automaticPrinter": MessageLookupByLibrary.simpleMessage("Automatique"),
    "automaticPrinterHint": MessageLookupByLibrary.simpleMessage(
      "Imprimante USB si elle est branchée, sinon la première imprimante Bluetooth associée",
    ),
    "available": MessageLookupByLibrary.simpleMessage("Disponible"),
    "availableAt": MessageLookupByLibrary.simpleMessage("Disponible à"),
    "availableAttributes": MessageLookupByLibrary.simpleMessage(
      "Attributs disponibles",
    ),
    "availableOrderBalance": MessageLookupByLibrary.simpleMessage(
      "Solde des commandes disponible",
    ),
    "availablePayoutBalance": MessageLookupByLibrary.simpleMessage(
      "Solde des paiements disponible",
    ),
    "availablePoints": MessageLookupByLibrary.simpleMessage(
      "Points disponibles",
    ),
    "availableStatus": MessageLookupByLibrary.simpleMessage("Disponible"),
    "availableThe": MessageLookupByLibrary.simpleMessage("DISPONIBLE LE"),
    "availableTimeHeader": MessageLookupByLibrary.simpleMessage(
      "TEMPS DISPONIBLE",
    ),
    "averageRating": MessageLookupByLibrary.simpleMessage("Note moyenne"),
    "averageRatingLabel": MessageLookupByLibrary.simpleMessage("Note moyenne"),
    "balanceAdjustments": MessageLookupByLibrary.simpleMessage(
      "Ajustements du solde",
    ),
    "balanceAfter": MessageLookupByLibrary.simpleMessage("Solde après"),
    "balanceAfterPayout": MessageLookupByLibrary.simpleMessage(
      "Solde après paiement",
    ),
    "bankDetails": MessageLookupByLibrary.simpleMessage(
      "COORDONNÉES BANCAIRES",
    ),
    "bankName": MessageLookupByLibrary.simpleMessage("Nom de la banque"),
    "basicInformation": MessageLookupByLibrary.simpleMessage(
      "Informations de base",
    ),
    "basket": MessageLookupByLibrary.simpleMessage("Panier"),
    "basketDetailsTitle": MessageLookupByLibrary.simpleMessage("Détails"),
    "basketIdLabel": m2,
    "basketItems": MessageLookupByLibrary.simpleMessage("Articles du panier"),
    "basketItemsHeader": MessageLookupByLibrary.simpleMessage(
      "ARTICLES DU PANIER",
    ),
    "basketOrderDetails": MessageLookupByLibrary.simpleMessage(
      "Détails de la commande du panier",
    ),
    "basketOrders": MessageLookupByLibrary.simpleMessage("Commandes du panier"),
    "basketOrderss": MessageLookupByLibrary.simpleMessage(
      "Commandes du panier",
    ),
    "basketSearchHint": MessageLookupByLibrary.simpleMessage(
      "Recherche par ID, nom d\'article",
    ),
    "baskets": MessageLookupByLibrary.simpleMessage("BASKETS"),
    "batchTripAssigned": MessageLookupByLibrary.simpleMessage("Attribuée"),
    "batchTripCompleted": MessageLookupByLibrary.simpleMessage("Terminée"),
    "batchTripDelivered": m3,
    "batchTripDriver": m4,
    "batchTripDriverWaits": MessageLookupByLibrary.simpleMessage(
      "Le livreur attend toutes les commandes de cette tournée.",
    ),
    "batchTripOtherStores": m5,
    "batchTripPickedUp": m6,
    "batchTripThisOrder": MessageLookupByLibrary.simpleMessage(
      "Cette commande",
    ),
    "batchTripTitle": m7,
    "batchTripWaitingForDriver": MessageLookupByLibrary.simpleMessage(
      "En attente d\'un livreur",
    ),
    "beverages": MessageLookupByLibrary.simpleMessage("Boissons"),
    "blocked": MessageLookupByLibrary.simpleMessage("Bloqué"),
    "bluetoothUnavailable": MessageLookupByLibrary.simpleMessage(
      "Le Bluetooth est désactivé ou non autorisé. Activez-le et autorisez les appareils à proximité pour cette application.",
    ),
    "bookingCancelledBySaimpex": MessageLookupByLibrary.simpleMessage(
      "Annulée par SAIMPEX",
    ),
    "bookingHash": m8,
    "bookingSlots": MessageLookupByLibrary.simpleMessage(
      "Créneaux de réservation",
    ),
    "bookingStatusCompleted": MessageLookupByLibrary.simpleMessage("TERMINÉE"),
    "breakfast": MessageLookupByLibrary.simpleMessage("Petit-déjeuner"),
    "busy": MessageLookupByLibrary.simpleMessage("Occupé"),
    "busyModeOff": MessageLookupByLibrary.simpleMessage(
      "Le magasin accepte à nouveau les commandes",
    ),
    "busyModeOn": MessageLookupByLibrary.simpleMessage(
      "Magasin marqué comme occupé",
    ),
    "busyModeUpdateFailed": MessageLookupByLibrary.simpleMessage(
      "Impossible de modifier le mode occupé",
    ),
    "buyNow": MessageLookupByLibrary.simpleMessage("Acheter maintenant"),
    "byHotelLabel": MessageLookupByLibrary.simpleMessage("[Par l\'hôtel]"),
    "callAlreadyInCall": MessageLookupByLibrary.simpleMessage(
      "Vous êtes déjà en communication.",
    ),
    "callByPhone": MessageLookupByLibrary.simpleMessage(
      "Appeler par téléphone",
    ),
    "callCalling": MessageLookupByLibrary.simpleMessage("Appel en cours…"),
    "callCancel": MessageLookupByLibrary.simpleMessage("Annuler"),
    "callConnecting": MessageLookupByLibrary.simpleMessage("Connexion…"),
    "callContinue": MessageLookupByLibrary.simpleMessage("Continuer"),
    "callCustomer": MessageLookupByLibrary.simpleMessage("Appeler le client"),
    "callDeclined": MessageLookupByLibrary.simpleMessage("Appel refusé"),
    "callDriver": MessageLookupByLibrary.simpleMessage("Livreur"),
    "callEnd": MessageLookupByLibrary.simpleMessage("Raccrocher"),
    "callEndConfirm": MessageLookupByLibrary.simpleMessage(
      "Terminer cet appel ?",
    ),
    "callEndConfirmYes": MessageLookupByLibrary.simpleMessage("Raccrocher"),
    "callEnded": MessageLookupByLibrary.simpleMessage("Appel terminé"),
    "callFailed": MessageLookupByLibrary.simpleMessage(
      "L\'appel n\'a pas pu être établi",
    ),
    "callFullScreenBody": MessageLookupByLibrary.simpleMessage(
      "Autorisez SAIMPEX à afficher l’écran d’appel quand un livreur vous appelle et que votre téléphone est verrouillé. Sinon, vous ne recevez qu’une notification.",
    ),
    "callFullScreenTitle": MessageLookupByLibrary.simpleMessage(
      "Afficher les appels sur l’écran verrouillé",
    ),
    "callInApp": MessageLookupByLibrary.simpleMessage("Appeler"),
    "callMicDenied": MessageLookupByLibrary.simpleMessage(
      "Autorisez l\'accès au microphone dans les Réglages pour passer des appels.",
    ),
    "callMicRationale": MessageLookupByLibrary.simpleMessage(
      "SAIMPEX utilise le microphone uniquement pendant l\'appel pour que vous puissiez parler au livreur. Les appels ne sont pas enregistrés et les numéros ne sont jamais partagés.",
    ),
    "callMicTitle": MessageLookupByLibrary.simpleMessage(
      "Microphone nécessaire",
    ),
    "callMute": MessageLookupByLibrary.simpleMessage("Muet"),
    "callNoAnswer": MessageLookupByLibrary.simpleMessage("Pas de réponse"),
    "callNotNow": MessageLookupByLibrary.simpleMessage("Plus tard"),
    "callOpenSettings": MessageLookupByLibrary.simpleMessage(
      "Ouvrir les réglages",
    ),
    "callOrder": m9,
    "callPoorConnection": MessageLookupByLibrary.simpleMessage(
      "Connexion faible",
    ),
    "callPrivacyNote": MessageLookupByLibrary.simpleMessage(
      "Appel gratuit par internet. Les numéros restent privés.",
    ),
    "callReconnecting": MessageLookupByLibrary.simpleMessage("Reconnexion…"),
    "callRinging": MessageLookupByLibrary.simpleMessage("Ça sonne…"),
    "callSpeaker": MessageLookupByLibrary.simpleMessage("Haut-parleur"),
    "callSwitchBody": MessageLookupByLibrary.simpleMessage(
      "L\'appel internet n\'a pas pu se connecter. Voulez-vous passer à un appel téléphonique direct ?",
    ),
    "callSwitchTitle": MessageLookupByLibrary.simpleMessage(
      "L\'appel internet ne fonctionne pas",
    ),
    "callSwitchYes": MessageLookupByLibrary.simpleMessage(
      "Appeler directement",
    ),
    "callUs": MessageLookupByLibrary.simpleMessage("Appelez-nous"),
    "callUserBusy": MessageLookupByLibrary.simpleMessage(
      "L\'utilisateur est occupé",
    ),
    "callUsingPhone": MessageLookupByLibrary.simpleMessage(
      "Pas de connexion internet. Ouverture d’un appel téléphonique…",
    ),
    "camera": MessageLookupByLibrary.simpleMessage("Caméra"),
    "cameraPermissionIsRequiredToScanBarcodes":
        MessageLookupByLibrary.simpleMessage(
          "L’autorisation de la caméra est requise pour scanner les codes-barres",
        ),
    "cancel": MessageLookupByLibrary.simpleMessage("Annuler"),
    "cancelLeave": MessageLookupByLibrary.simpleMessage("Annuler le congé"),
    "cancelOrder": MessageLookupByLibrary.simpleMessage("Annuler la commande"),
    "cancelled": MessageLookupByLibrary.simpleMessage("Annulée"),
    "cancelledOnLabel": m10,
    "carWashAddOns": MessageLookupByLibrary.simpleMessage("Options"),
    "carWashAtHome": MessageLookupByLibrary.simpleMessage("À domicile"),
    "carWashAtHomeOrWork": MessageLookupByLibrary.simpleMessage(
      "À domicile / au travail",
    ),
    "carWashAtOtherAddress": MessageLookupByLibrary.simpleMessage(
      "À une autre adresse",
    ),
    "carWashAtStation": MessageLookupByLibrary.simpleMessage(
      "À la station de lavage",
    ),
    "carWashAtWorkplace": MessageLookupByLibrary.simpleMessage(
      "Sur le lieu de travail",
    ),
    "carWashMarkReadyForPickup": MessageLookupByLibrary.simpleMessage(
      "Marquer prêt à récupérer",
    ),
    "carWashMarkVehiclesReceived": MessageLookupByLibrary.simpleMessage(
      "Véhicules reçus",
    ),
    "carWashReachedLocation": MessageLookupByLibrary.simpleMessage(
      "Arrivé sur place",
    ),
    "carWashReadyForPickup": MessageLookupByLibrary.simpleMessage(
      "Prête à récupérer",
    ),
    "carWashServiceLocation": MessageLookupByLibrary.simpleMessage(
      "Lieu du service",
    ),
    "carWashStartTrip": MessageLookupByLibrary.simpleMessage(
      "Démarrer le trajet",
    ),
    "carWashStartWash": MessageLookupByLibrary.simpleMessage(
      "Commencer le lavage",
    ),
    "carWashStatusArrived": MessageLookupByLibrary.simpleMessage("ARRIVÉ"),
    "carWashVehicles": MessageLookupByLibrary.simpleMessage("Véhicules"),
    "carWashWaitingForVehicle": MessageLookupByLibrary.simpleMessage(
      "En attente du véhicule",
    ),
    "cart": MessageLookupByLibrary.simpleMessage("Panier"),
    "cash": MessageLookupByLibrary.simpleMessage("Espèces"),
    "cashOnDelivery": MessageLookupByLibrary.simpleMessage(
      "Paiement à la livraison",
    ),
    "category": MessageLookupByLibrary.simpleMessage("Catégorie"),
    "categoryLabel": MessageLookupByLibrary.simpleMessage("Catégorie"),
    "categoryName": MessageLookupByLibrary.simpleMessage("Nom de la catégorie"),
    "categoryRequests": MessageLookupByLibrary.simpleMessage(
      "Demandes de catégorie",
    ),
    "categoryRequestsHelp": MessageLookupByLibrary.simpleMessage(
      "Une catégorie manque ? Demandez à SAIMPEX de l\'ajouter. Vous pourrez l\'utiliser une fois approuvée.",
    ),
    "certificates": MessageLookupByLibrary.simpleMessage("CERTIFICATS"),
    "change": MessageLookupByLibrary.simpleMessage("Changer"),
    "chat": MessageLookupByLibrary.simpleMessage("Discussion"),
    "chatClosed": MessageLookupByLibrary.simpleMessage(
      "Cette discussion est fermée : la commande est terminée.",
    ),
    "chatDriver": MessageLookupByLibrary.simpleMessage("Livreur"),
    "chatLoadFailed": MessageLookupByLibrary.simpleMessage(
      "Impossible de charger les messages. Tirez vers le bas pour réessayer.",
    ),
    "chatNow": MessageLookupByLibrary.simpleMessage("Discuter maintenant"),
    "chatOrder": MessageLookupByLibrary.simpleMessage("Commande"),
    "chatSendFailed": MessageLookupByLibrary.simpleMessage(
      "Le message n\'a pas été envoyé. Réessayez.",
    ),
    "checkForUpdate": MessageLookupByLibrary.simpleMessage(
      "Vérifier la mise à jour",
    ),
    "checkout": MessageLookupByLibrary.simpleMessage("Passer à la caisse"),
    "chooseImageFrom": MessageLookupByLibrary.simpleMessage(
      "Choisir l’image depuis",
    ),
    "classicBasket": MessageLookupByLibrary.simpleMessage("Panier Classique"),
    "cleanerActivate": MessageLookupByLibrary.simpleMessage("Activer"),
    "cleanerActive": MessageLookupByLibrary.simpleMessage("Actif"),
    "cleanerActiveHelp": MessageLookupByLibrary.simpleMessage(
      "Seuls les agents actifs peuvent être affectés",
    ),
    "cleanerAvailable": MessageLookupByLibrary.simpleMessage("Disponible"),
    "cleanerBusy": MessageLookupByLibrary.simpleMessage("Occupé"),
    "cleanerDeactivate": MessageLookupByLibrary.simpleMessage("Désactiver"),
    "cleanerDeactivateConfirm": m11,
    "cleanerDeactivateTitle": MessageLookupByLibrary.simpleMessage(
      "Désactiver l\'agent ?",
    ),
    "cleanerDeactivated": MessageLookupByLibrary.simpleMessage("Désactivé"),
    "cleanerFilterAll": MessageLookupByLibrary.simpleMessage("Tous"),
    "cleanerInactive": MessageLookupByLibrary.simpleMessage("Inactifs"),
    "cleanerNameHint": MessageLookupByLibrary.simpleMessage("ex. Fatou Ba"),
    "cleanerNew": MessageLookupByLibrary.simpleMessage("Nouveau"),
    "cleanerReviewOf": m12,
    "cleanerReviewsCount": m13,
    "cleaningAcceptBooking": MessageLookupByLibrary.simpleMessage(
      "Accepter la réservation",
    ),
    "cleaningAcceptingBookings": MessageLookupByLibrary.simpleMessage(
      "Réservations acceptées",
    ),
    "cleaningAddAddon": MessageLookupByLibrary.simpleMessage(
      "Ajouter une option",
    ),
    "cleaningAddAddonButton": MessageLookupByLibrary.simpleMessage(
      "+ Ajouter une option",
    ),
    "cleaningAddService": MessageLookupByLibrary.simpleMessage(
      "Ajouter un service",
    ),
    "cleaningAddServiceButton": MessageLookupByLibrary.simpleMessage(
      "+ Ajouter un service",
    ),
    "cleaningAddSpace": MessageLookupByLibrary.simpleMessage(
      "Ajouter un espace",
    ),
    "cleaningAddSpaceButton": MessageLookupByLibrary.simpleMessage(
      "+ Ajouter un espace",
    ),
    "cleaningAddonName": MessageLookupByLibrary.simpleMessage(
      "Nom de l\'option",
    ),
    "cleaningAddonNameHint": MessageLookupByLibrary.simpleMessage(
      "ex. Nettoyage du frigo, Nettoyage du four",
    ),
    "cleaningAddonServicesHeader": MessageLookupByLibrary.simpleMessage(
      "SERVICES OPTIONNELS",
    ),
    "cleaningApartment": MessageLookupByLibrary.simpleMessage("Appartement"),
    "cleaningBasicInformationHeader": MessageLookupByLibrary.simpleMessage(
      "INFORMATIONS DE BASE",
    ),
    "cleaningBookingAvailabilityFailed": MessageLookupByLibrary.simpleMessage(
      "Impossible de mettre à jour la disponibilité. Veuillez réessayer.",
    ),
    "cleaningBookingCancelReasonHeader": MessageLookupByLibrary.simpleMessage(
      "MOTIF D\'ANNULATION",
    ),
    "cleaningBookingDaysAgo": m14,
    "cleaningBookingDetails": MessageLookupByLibrary.simpleMessage(
      "Détails de la réservation",
    ),
    "cleaningBookingHoursAgo": m15,
    "cleaningBookingLoadFailed": MessageLookupByLibrary.simpleMessage(
      "Impossible de charger les données. Veuillez réessayer.",
    ),
    "cleaningBookingMinutesAgo": m16,
    "cleaningBookingStatusCancelled": MessageLookupByLibrary.simpleMessage(
      "ANNULÉE",
    ),
    "cleaningBookingStatusOnTheWay": MessageLookupByLibrary.simpleMessage(
      "EN ROUTE",
    ),
    "cleaningBookingUpdateFailed": MessageLookupByLibrary.simpleMessage(
      "Impossible de mettre à jour la réservation. Veuillez réessayer.",
    ),
    "cleaningBookings": MessageLookupByLibrary.simpleMessage("Réservations"),
    "cleaningBookingsHeader": MessageLookupByLibrary.simpleMessage(
      "RÉSERVATIONS",
    ),
    "cleaningBusinessSection": MessageLookupByLibrary.simpleMessage(
      "Entreprise",
    ),
    "cleaningBusinessSettings": MessageLookupByLibrary.simpleMessage(
      "Paramètres de l\'entreprise",
    ),
    "cleaningChangeImage": MessageLookupByLibrary.simpleMessage(
      "Changer l\'image",
    ),
    "cleaningCleaningProducts": MessageLookupByLibrary.simpleMessage(
      "Produits de nettoyage",
    ),
    "cleaningCleaningProductsHeader": MessageLookupByLibrary.simpleMessage(
      "PRODUITS DE NETTOYAGE",
    ),
    "cleaningClosedStatus": MessageLookupByLibrary.simpleMessage("Fermé"),
    "cleaningCompleted": MessageLookupByLibrary.simpleMessage("Terminées"),
    "cleaningConfirmReject": MessageLookupByLibrary.simpleMessage(
      "Confirmer le refus",
    ),
    "cleaningCustomerHeader": MessageLookupByLibrary.simpleMessage("CLIENT"),
    "cleaningCustomerProvidesProducts": MessageLookupByLibrary.simpleMessage(
      "Le client fournit les produits",
    ),
    "cleaningCustomerProvidesProductsDesc":
        MessageLookupByLibrary.simpleMessage(
          "Le client fournit ses propres détergents, serpillière et chiffons.",
        ),
    "cleaningDaysAgoCount": m17,
    "cleaningDeleteAccountConfirm": MessageLookupByLibrary.simpleMessage(
      "Voulez-vous vraiment supprimer votre compte ? Cette action est irréversible.",
    ),
    "cleaningEditAddon": MessageLookupByLibrary.simpleMessage(
      "Modifier l\'option",
    ),
    "cleaningEditService": MessageLookupByLibrary.simpleMessage(
      "Modifier le service",
    ),
    "cleaningEditSpace": MessageLookupByLibrary.simpleMessage(
      "Modifier l\'espace",
    ),
    "cleaningEnterDescription": MessageLookupByLibrary.simpleMessage(
      "Saisissez la description",
    ),
    "cleaningEnterServiceType": MessageLookupByLibrary.simpleMessage(
      "Saisissez le type de service",
    ),
    "cleaningEnterThePrice": MessageLookupByLibrary.simpleMessage(
      "Saisissez le prix",
    ),
    "cleaningHoursAgoCount": m18,
    "cleaningIProvideProducts": MessageLookupByLibrary.simpleMessage(
      "Je fournis les produits",
    ),
    "cleaningIProvideProductsDesc": MessageLookupByLibrary.simpleMessage(
      "Votre équipe apporte détergents professionnels, aspirateurs et chiffons.",
    ),
    "cleaningImageFormatsHint": MessageLookupByLibrary.simpleMessage(
      "PNG, JPG jusqu\'à 5 Mo",
    ),
    "cleaningInProgress": MessageLookupByLibrary.simpleMessage("En cours"),
    "cleaningIssuesCoveredHeader": MessageLookupByLibrary.simpleMessage(
      "NUISIBLES TRAITÉS",
    ),
    "cleaningJustNow": MessageLookupByLibrary.simpleMessage("À l\'instant"),
    "cleaningLanguageArabic": MessageLookupByLibrary.simpleMessage("Arabe"),
    "cleaningLanguageEnglish": MessageLookupByLibrary.simpleMessage("Anglais"),
    "cleaningLanguageFrench": MessageLookupByLibrary.simpleMessage("Français"),
    "cleaningMakeItExtraCleanHeader": MessageLookupByLibrary.simpleMessage(
      "NETTOYAGE EXTRA",
    ),
    "cleaningMarkAsCompleted": MessageLookupByLibrary.simpleMessage(
      "Marquer comme terminé",
    ),
    "cleaningMarkOnTheWay": MessageLookupByLibrary.simpleMessage(
      "Marquer en route",
    ),
    "cleaningMessages": MessageLookupByLibrary.simpleMessage("Messages"),
    "cleaningMinutesAgoCount": m19,
    "cleaningMyServices": MessageLookupByLibrary.simpleMessage("Mes services"),
    "cleaningNewBookings": MessageLookupByLibrary.simpleMessage(
      "Nouvelles réservations",
    ),
    "cleaningNoBookingsHere": MessageLookupByLibrary.simpleMessage(
      "Aucune réservation ici",
    ),
    "cleaningNoMessagesFound": MessageLookupByLibrary.simpleMessage(
      "Aucun message trouvé",
    ),
    "cleaningNoServicesFound": MessageLookupByLibrary.simpleMessage(
      "Aucun service trouvé",
    ),
    "cleaningNotAccepting": MessageLookupByLibrary.simpleMessage(
      "Réservations fermées",
    ),
    "cleaningOffline": MessageLookupByLibrary.simpleMessage("Hors ligne"),
    "cleaningOnline": MessageLookupByLibrary.simpleMessage("En ligne"),
    "cleaningOpenStatus": MessageLookupByLibrary.simpleMessage("Ouvert"),
    "cleaningOptionPhoto": MessageLookupByLibrary.simpleMessage(
      "Photo (facultatif)",
    ),
    "cleaningOtherReason": MessageLookupByLibrary.simpleMessage("Autre motif"),
    "cleaningPestAnts": MessageLookupByLibrary.simpleMessage("Fourmis"),
    "cleaningPestBedBugs": MessageLookupByLibrary.simpleMessage(
      "Punaises de lit",
    ),
    "cleaningPestCockroaches": MessageLookupByLibrary.simpleMessage("Cafards"),
    "cleaningPestFlies": MessageLookupByLibrary.simpleMessage("Mouches"),
    "cleaningPestGeneralSanitization": MessageLookupByLibrary.simpleMessage(
      "Désinfection\ngénérale",
    ),
    "cleaningPestMosquitoes": MessageLookupByLibrary.simpleMessage(
      "Moustiques",
    ),
    "cleaningPestOtherPests": MessageLookupByLibrary.simpleMessage(
      "Autres nuisibles",
    ),
    "cleaningPestRodents": MessageLookupByLibrary.simpleMessage("Rongeurs"),
    "cleaningPestTermites": MessageLookupByLibrary.simpleMessage("Termites"),
    "cleaningProductSupplyFee": MessageLookupByLibrary.simpleMessage(
      "Frais de fourniture des produits",
    ),
    "cleaningProductsProvidedByProvider": MessageLookupByLibrary.simpleMessage(
      "Les produits de nettoyage seront fournis par le prestataire",
    ),
    "cleaningPropertyTypesHeader": MessageLookupByLibrary.simpleMessage(
      "TYPES DE LOGEMENT",
    ),
    "cleaningProvidedBySaimpex": MessageLookupByLibrary.simpleMessage(
      "Fournis par SAIMPEX",
    ),
    "cleaningProviderWillProvideProducts": MessageLookupByLibrary.simpleMessage(
      "Le prestataire fournira les produits",
    ),
    "cleaningReasonDescription": MessageLookupByLibrary.simpleMessage(
      "Motif / Description",
    ),
    "cleaningRejectBooking": MessageLookupByLibrary.simpleMessage(
      "Refuser la réservation",
    ),
    "cleaningRejectReasonNoCleaner": MessageLookupByLibrary.simpleMessage(
      "Aucun agent de nettoyage disponible",
    ),
    "cleaningRejectReasonOther": MessageLookupByLibrary.simpleMessage("Autre"),
    "cleaningRejectReasonOutsideArea": MessageLookupByLibrary.simpleMessage(
      "Hors de notre zone de service",
    ),
    "cleaningRejectReasonServiceUnavailable":
        MessageLookupByLibrary.simpleMessage(
          "Service temporairement indisponible",
        ),
    "cleaningRejectSheetSubtitle": MessageLookupByLibrary.simpleMessage(
      "Veuillez choisir un motif. Le client\nsera informé en conséquence",
    ),
    "cleaningRequestIdHeader": MessageLookupByLibrary.simpleMessage(
      "N° DE DEMANDE",
    ),
    "cleaningRequestNewServiceType": MessageLookupByLibrary.simpleMessage(
      "Demander un nouveau type de service",
    ),
    "cleaningRequestNewServiceTypeLink": MessageLookupByLibrary.simpleMessage(
      "+ Demander un nouveau type",
    ),
    "cleaningRevenueHeader": MessageLookupByLibrary.simpleMessage("REVENUS"),
    "cleaningSaveAddon": MessageLookupByLibrary.simpleMessage(
      "Enregistrer l\'option",
    ),
    "cleaningSaveSpace": MessageLookupByLibrary.simpleMessage(
      "Enregistrer l\'espace",
    ),
    "cleaningSearchCustomerOrOrderId": MessageLookupByLibrary.simpleMessage(
      "Rechercher un client ou un n° de commande..",
    ),
    "cleaningSearchServices": MessageLookupByLibrary.simpleMessage(
      "Rechercher des services",
    ),
    "cleaningSelectService": MessageLookupByLibrary.simpleMessage(
      "Choisir un service",
    ),
    "cleaningServiceImage": MessageLookupByLibrary.simpleMessage(
      "Image du service",
    ),
    "cleaningServiceType": MessageLookupByLibrary.simpleMessage(
      "Type de service",
    ),
    "cleaningServiceTypeName": MessageLookupByLibrary.simpleMessage(
      "Nom du type de service",
    ),
    "cleaningServiceTypeReasonHint": MessageLookupByLibrary.simpleMessage(
      "Expliquez brièvement pourquoi vous avez besoin de ce service",
    ),
    "cleaningShortDescription": MessageLookupByLibrary.simpleMessage(
      "Description courte",
    ),
    "cleaningSpaceName": MessageLookupByLibrary.simpleMessage(
      "Nom de l\'espace",
    ),
    "cleaningSpaceNameHint": MessageLookupByLibrary.simpleMessage(
      "ex. Chambre principale, Salon, Couloir, Balcon",
    ),
    "cleaningSpacePricingHeader": MessageLookupByLibrary.simpleMessage(
      "TARIFS PAR ESPACE",
    ),
    "cleaningSpacesHeader": MessageLookupByLibrary.simpleMessage("ESPACES"),
    "cleaningSpecialNotesHeader": MessageLookupByLibrary.simpleMessage(
      "NOTES PARTICULIÈRES",
    ),
    "cleaningStartCleaning": MessageLookupByLibrary.simpleMessage(
      "Commencer le nettoyage",
    ),
    "cleaningStartingRateHeader": MessageLookupByLibrary.simpleMessage(
      "TARIF DE DÉPART",
    ),
    "cleaningStatusAccepted": MessageLookupByLibrary.simpleMessage("ACCEPTÉE"),
    "cleaningStatusInProgress": MessageLookupByLibrary.simpleMessage(
      "EN COURS",
    ),
    "cleaningStatusNew": MessageLookupByLibrary.simpleMessage("NOUVELLE"),
    "cleaningSubmitRequest": MessageLookupByLibrary.simpleMessage(
      "Envoyer la demande",
    ),
    "cleaningSupportLegal": MessageLookupByLibrary.simpleMessage(
      "Assistance et mentions légales",
    ),
    "cleaningSvcAddOneSpace": MessageLookupByLibrary.simpleMessage(
      "Ajoutez au moins un espace avec son prix.",
    ),
    "cleaningSvcChatLoadError": MessageLookupByLibrary.simpleMessage(
      "Impossible de charger les messages.",
    ),
    "cleaningSvcChatUnavailable": MessageLookupByLibrary.simpleMessage(
      "Impossible de discuter avec ce client : il n\'a pas de compte dans l\'application. Veuillez l\'appeler.",
    ),
    "cleaningSvcGenericError": MessageLookupByLibrary.simpleMessage(
      "Une erreur s\'est produite. Veuillez réessayer.",
    ),
    "cleaningSvcLoadError": MessageLookupByLibrary.simpleMessage(
      "Impossible de charger vos services.",
    ),
    "cleaningSvcSelectServiceType": MessageLookupByLibrary.simpleMessage(
      "Veuillez choisir un type de service.",
    ),
    "cleaningSvcTypesLoadError": MessageLookupByLibrary.simpleMessage(
      "Impossible de charger les types de service.",
    ),
    "cleaningTapToUploadImage": MessageLookupByLibrary.simpleMessage(
      "Appuyez pour ajouter une image",
    ),
    "cleaningTodayHours": m20,
    "cleaningTodaysBookings": MessageLookupByLibrary.simpleMessage(
      "Réservations du jour",
    ),
    "cleaningTotal": MessageLookupByLibrary.simpleMessage("Total"),
    "cleaningTotalPaid": MessageLookupByLibrary.simpleMessage("Total payé"),
    "cleaningUnitHour": MessageLookupByLibrary.simpleMessage("Heure"),
    "cleaningUnitLabel": MessageLookupByLibrary.simpleMessage("Unité"),
    "cleaningUnitPiece": MessageLookupByLibrary.simpleMessage("Pièce"),
    "cleaningUnitRoom": MessageLookupByLibrary.simpleMessage("Pièce"),
    "cleaningUnitSqFt": MessageLookupByLibrary.simpleMessage("pi²"),
    "cleaningUnitSqMetre": MessageLookupByLibrary.simpleMessage("m²"),
    "cleaningUnitUnit": MessageLookupByLibrary.simpleMessage("Unité"),
    "cleaningUnitWholeProperty": MessageLookupByLibrary.simpleMessage(
      "Logement entier",
    ),
    "cleaningUpcoming": MessageLookupByLibrary.simpleMessage("À venir"),
    "cleaningVendorProfile": MessageLookupByLibrary.simpleMessage(
      "Profil du prestataire",
    ),
    "cleaningVilla": MessageLookupByLibrary.simpleMessage("Villa"),
    "cleaningWorkingHoursBookingSlots": MessageLookupByLibrary.simpleMessage(
      "Horaires et créneaux de réservation",
    ),
    "cleaningYourServicesHeader": MessageLookupByLibrary.simpleMessage(
      "VOS SERVICES",
    ),
    "clearAll": MessageLookupByLibrary.simpleMessage("Tout effacer"),
    "clickToView": MessageLookupByLibrary.simpleMessage("Cliquer pour voir"),
    "closed": MessageLookupByLibrary.simpleMessage("Fermé"),
    "codeLabel": MessageLookupByLibrary.simpleMessage("CODE"),
    "comboOffer": MessageLookupByLibrary.simpleMessage("Offre Combo"),
    "commission": MessageLookupByLibrary.simpleMessage("Commission"),
    "commissionPercentage": MessageLookupByLibrary.simpleMessage(
      "Pourcentage de commission",
    ),
    "completed": MessageLookupByLibrary.simpleMessage("TERMINÉ"),
    "completedLeaves": MessageLookupByLibrary.simpleMessage("Congés terminés"),
    "confirmProceed": MessageLookupByLibrary.simpleMessage(
      "Confirmer et continuer",
    ),
    "congratulationsYouveEarned": MessageLookupByLibrary.simpleMessage(
      "Félicitations ! Vous avez gagné",
    ),
    "contact": MessageLookupByLibrary.simpleMessage("Contact"),
    "continueText": MessageLookupByLibrary.simpleMessage("Continuer"),
    "continuee": MessageLookupByLibrary.simpleMessage("Continuer"),
    "coordinates": MessageLookupByLibrary.simpleMessage("Coordonnées"),
    "couldNotAccessTheSelectedFile": MessageLookupByLibrary.simpleMessage(
      "Impossible d\'accéder au fichier sélectionné",
    ),
    "countLabel": MessageLookupByLibrary.simpleMessage("NOMBRE"),
    "couponCode": MessageLookupByLibrary.simpleMessage("Code promo"),
    "couponCodeCopied": MessageLookupByLibrary.simpleMessage(
      "Code du coupon copié !",
    ),
    "couponName": MessageLookupByLibrary.simpleMessage("Nom du coupon"),
    "couponType": MessageLookupByLibrary.simpleMessage("Type de coupon"),
    "coupons": MessageLookupByLibrary.simpleMessage("Coupons"),
    "cravingsCallingAnswerWithABite": MessageLookupByLibrary.simpleMessage(
      "Une envie vous appelle ? Répondez avec une bouchée !",
    ),
    "createNewBasket": MessageLookupByLibrary.simpleMessage(
      "CRÉER UN NOUVEAU PANIER",
    ),
    "createdDate": MessageLookupByLibrary.simpleMessage("DATE DE CRÉATION"),
    "createdLabel": m21,
    "createdOnLabel": MessageLookupByLibrary.simpleMessage("CRÉÉ LE"),
    "credit": MessageLookupByLibrary.simpleMessage("Crédit"),
    "credited": MessageLookupByLibrary.simpleMessage("Crédité"),
    "crop": MessageLookupByLibrary.simpleMessage("Rogner"),
    "cropImage": MessageLookupByLibrary.simpleMessage("Rogner l’image"),
    "currentLocation": MessageLookupByLibrary.simpleMessage(
      "Position actuelle",
    ),
    "currentStock": MessageLookupByLibrary.simpleMessage("Stock actuel"),
    "currentlyClosed": MessageLookupByLibrary.simpleMessage(
      "Actuellement fermé",
    ),
    "currentlyClosedOpens": MessageLookupByLibrary.simpleMessage(
      "Actuellement fermé • Ouvre",
    ),
    "currentlyNoContactsFoundPleaseTryLater":
        MessageLookupByLibrary.simpleMessage(
          "Actuellement aucun contact trouvé, veuillez réessayer plus tard...",
        ),
    "currentlyNoItemsFoundPleaseTryLater": MessageLookupByLibrary.simpleMessage(
      "Aucun article trouvé pour le moment, veuillez réessayer plus tard",
    ),
    "currentlyNoRestaurantsAreAvailableInThisAreaTryAgain":
        MessageLookupByLibrary.simpleMessage(
          "Aucun restaurant n’est disponible dans cette zone pour le moment. Réessayez plus tard",
        ),
    "currentlyNoRestaurantsFound": MessageLookupByLibrary.simpleMessage(
      "Aucun restaurant trouvé actuellement",
    ),
    "currentlyNoStoresFound": MessageLookupByLibrary.simpleMessage(
      "Aucun magasin trouvé actuellement",
    ),
    "customerNotes": MessageLookupByLibrary.simpleMessage("Notes du client"),
    "cwfAtAnotherAddress": MessageLookupByLibrary.simpleMessage(
      "À une autre adresse",
    ),
    "cwfAtHome": MessageLookupByLibrary.simpleMessage("À domicile"),
    "cwfAtHomeWorkplace": MessageLookupByLibrary.simpleMessage(
      "À domicile/au travail",
    ),
    "cwfAtWashStation": MessageLookupByLibrary.simpleMessage(
      "À la station de lavage",
    ),
    "cwfAtWorkplace": MessageLookupByLibrary.simpleMessage("Au travail"),
    "cwfBookingSlot": MessageLookupByLibrary.simpleMessage(
      "CRÉNEAU DE RÉSERVATION",
    ),
    "cwfDistanceBased": MessageLookupByLibrary.simpleMessage(
      "Selon la distance",
    ),
    "cwfTypeName": MessageLookupByLibrary.simpleMessage("Nom du type"),
    "cwfVehicleNumber": m22,
    "dAgo": MessageLookupByLibrary.simpleMessage("il y a"),
    "dashboard": MessageLookupByLibrary.simpleMessage("Tableau de bord"),
    "dateLabel": MessageLookupByLibrary.simpleMessage("DATE"),
    "dateTime": MessageLookupByLibrary.simpleMessage("Date et heure"),
    "dateTimeLabel": MessageLookupByLibrary.simpleMessage("DATE ET HEURE"),
    "dbAccountFormat": MessageLookupByLibrary.simpleMessage(
      "Saisissez 6 à 30 chiffres ou un IBAN valide.",
    ),
    "dbAddressLength": MessageLookupByLibrary.simpleMessage(
      "L\'adresse doit contenir au moins 3 caractères.",
    ),
    "dbBankFormat": MessageLookupByLibrary.simpleMessage(
      "Utilisez uniquement des lettres, des espaces et . & \' ( ) , -",
    ),
    "dbCountryLetters": MessageLookupByLibrary.simpleMessage(
      "Utilisez uniquement des lettres et des espaces.",
    ),
    "dbEmailInvalid": MessageLookupByLibrary.simpleMessage(
      "Saisissez une adresse e-mail valide.",
    ),
    "dbHolderLetters": MessageLookupByLibrary.simpleMessage(
      "Utilisez uniquement des lettres et des espaces (\' et - autorisés).",
    ),
    "dbLicenceFormat": MessageLookupByLibrary.simpleMessage(
      "Utilisez uniquement des lettres, des chiffres et -.",
    ),
    "dbMobileDigits": MessageLookupByLibrary.simpleMessage(
      "Utilisez uniquement des chiffres.",
    ),
    "dbMobileLength": m23,
    "dbMobileLengthRange": MessageLookupByLibrary.simpleMessage(
      "Le numéro doit contenir entre 6 et 15 chiffres.",
    ),
    "dbNameLength": MessageLookupByLibrary.simpleMessage(
      "Le nom doit contenir entre 2 et 50 caractères.",
    ),
    "dbNameLetters": MessageLookupByLibrary.simpleMessage(
      "Utilisez uniquement des lettres et des espaces (\' et - autorisés).",
    ),
    "dbOptional": MessageLookupByLibrary.simpleMessage("facultatif"),
    "dbSalaryRange": MessageLookupByLibrary.simpleMessage(
      "Saisissez un montant supérieur à 0 et jusqu\'à 1 000 000.",
    ),
    "dbSwiftBic": MessageLookupByLibrary.simpleMessage("Code SWIFT / BIC"),
    "dbSwiftFormat": MessageLookupByLibrary.simpleMessage(
      "Le SWIFT/BIC doit contenir 8 ou 11 lettres et chiffres.",
    ),
    "debit": MessageLookupByLibrary.simpleMessage("Débit"),
    "defaultPreparationTime": MessageLookupByLibrary.simpleMessage(
      "Temps de préparation",
    ),
    "delete": MessageLookupByLibrary.simpleMessage("Supprimer"),
    "deleteAccount": MessageLookupByLibrary.simpleMessage(
      "Supprimer le compte",
    ),
    "deleteCart": MessageLookupByLibrary.simpleMessage("Supprimer le panier"),
    "deleteChat": MessageLookupByLibrary.simpleMessage(
      "Supprimer la discussion",
    ),
    "deleteConversationBody": MessageLookupByLibrary.simpleMessage(
      "Elle est retirée de votre liste. Elle revient si le client écrit à nouveau.",
    ),
    "deleteConversationTitle": MessageLookupByLibrary.simpleMessage(
      "Supprimer cette discussion ?",
    ),
    "delivered": MessageLookupByLibrary.simpleMessage("Livrée"),
    "delivering": MessageLookupByLibrary.simpleMessage("LIVRAISON EN COURS"),
    "delivery": MessageLookupByLibrary.simpleMessage("Livraison"),
    "deliveryAddress": MessageLookupByLibrary.simpleMessage(
      "Adresse de livraison",
    ),
    "deliveryBoys": MessageLookupByLibrary.simpleMessage("Livreurs"),
    "deliveryCompleted": MessageLookupByLibrary.simpleMessage(
      "Livraison effectuée",
    ),
    "deliveryFee": MessageLookupByLibrary.simpleMessage("Frais de livraison"),
    "deliveryFeeFixed": m24,
    "deliveryFeeFree": MessageLookupByLibrary.simpleMessage("Gratuit"),
    "deliveryFeeLabel": MessageLookupByLibrary.simpleMessage(
      "Frais de livraison",
    ),
    "deliveryFeePaidBy": MessageLookupByLibrary.simpleMessage(
      "Frais payés par",
    ),
    "deliveryFeePerKm": m25,
    "deliveryFeePercent": m26,
    "deliveryLocation": MessageLookupByLibrary.simpleMessage(
      "Lieu de livraison",
    ),
    "deliveryModel": MessageLookupByLibrary.simpleMessage("Livreurs"),
    "deliveryModelBoth": MessageLookupByLibrary.simpleMessage(
      "Vos livreurs et ceux de SAIMPEX",
    ),
    "deliveryModelOwn": MessageLookupByLibrary.simpleMessage(
      "Vos livreurs uniquement",
    ),
    "deliveryModelSaimpex": MessageLookupByLibrary.simpleMessage(
      "Livreurs SAIMPEX uniquement",
    ),
    "deliveryPartnerAccepted": MessageLookupByLibrary.simpleMessage(
      "Livreur a accepté",
    ),
    "deliveryPartnerAcceptedSub": MessageLookupByLibrary.simpleMessage(
      "La commande sera bientôt récupérée",
    ),
    "deliveryPartners": MessageLookupByLibrary.simpleMessage(
      "Partenaires de livraison",
    ),
    "deliveryStarted": MessageLookupByLibrary.simpleMessage(
      "Livraison commencée",
    ),
    "description": MessageLookupByLibrary.simpleMessage("Description"),
    "descriptionArabic": MessageLookupByLibrary.simpleMessage(
      "Description (arabe)",
    ),
    "descriptionEnglish": MessageLookupByLibrary.simpleMessage(
      "Description (anglais)",
    ),
    "descriptionEnglishLabel": MessageLookupByLibrary.simpleMessage(
      "Description (anglais)",
    ),
    "descriptionFrench": MessageLookupByLibrary.simpleMessage(
      "Description (français)",
    ),
    "details": MessageLookupByLibrary.simpleMessage("Détails"),
    "didntGetTheOtp": MessageLookupByLibrary.simpleMessage(
      "Vous n’avez pas reçu le code OTP ?",
    ),
    "dinnerSpecial": MessageLookupByLibrary.simpleMessage("Spécial Dîner"),
    "discount": MessageLookupByLibrary.simpleMessage("Remise"),
    "discountLabel": MessageLookupByLibrary.simpleMessage("REMISE"),
    "discountPrice": MessageLookupByLibrary.simpleMessage("Prix de remise"),
    "discountPriceLabel": MessageLookupByLibrary.simpleMessage("Prix réduit"),
    "doYouWantToReplaceThemWithDishesFrom":
        MessageLookupByLibrary.simpleMessage(
          "Voulez-vous les remplacer par des articles de",
        ),
    "done": MessageLookupByLibrary.simpleMessage("Terminé"),
    "download": MessageLookupByLibrary.simpleMessage("Télécharger"),
    "downloadTemplate": MessageLookupByLibrary.simpleMessage(
      "Télécharger le modèle",
    ),
    "downloadTheTemplateFileAndFillItWithProperData":
        MessageLookupByLibrary.simpleMessage(
          "Téléchargez le fichier modèle et remplissez-le avec les données appropriées.",
        ),
    "driver": MessageLookupByLibrary.simpleMessage("Chauffeur"),
    "driverAssigned": MessageLookupByLibrary.simpleMessage("Livreur assigné"),
    "driverChatNotAvailable": MessageLookupByLibrary.simpleMessage(
      "Le chat avec ce livreur n\'est pas encore disponible.",
    ),
    "driverDetails": MessageLookupByLibrary.simpleMessage(
      "Détails du chauffeur",
    ),
    "driverRequested": MessageLookupByLibrary.simpleMessage("Livreur demandé"),
    "dueInHoursMinutes": m27,
    "dueInMinutes": m28,
    "durationAcceptanceTime": MessageLookupByLibrary.simpleMessage(
      "Délai d’acceptation",
    ),
    "durationLabel": MessageLookupByLibrary.simpleMessage("Durée"),
    "durationMinutes": m29,
    "durationPartnerToRestaurant": MessageLookupByLibrary.simpleMessage(
      "Livreur jusqu’au restaurant",
    ),
    "durationPickupWait": MessageLookupByLibrary.simpleMessage(
      "Attente au retrait",
    ),
    "durationPreparation": MessageLookupByLibrary.simpleMessage(
      "Durée de préparation",
    ),
    "durationToCustomer": MessageLookupByLibrary.simpleMessage(
      "Restaurant jusqu’au client",
    ),
    "earnings": MessageLookupByLibrary.simpleMessage("Gains"),
    "earningsAvailable": MessageLookupByLibrary.simpleMessage("Disponible"),
    "earningsNet": MessageLookupByLibrary.simpleMessage("Net"),
    "earningsPending": MessageLookupByLibrary.simpleMessage("En attente"),
    "edit": MessageLookupByLibrary.simpleMessage("Modifier"),
    "editCleaner": MessageLookupByLibrary.simpleMessage("Modifier l\'agent"),
    "editItem": MessageLookupByLibrary.simpleMessage("Modifier l\'élément"),
    "editMenu": MessageLookupByLibrary.simpleMessage("Modifier le menu"),
    "editProfile": MessageLookupByLibrary.simpleMessage("Modifier le profil"),
    "editProfileDetails": MessageLookupByLibrary.simpleMessage(
      "Modifier les informations du profil",
    ),
    "editService": MessageLookupByLibrary.simpleMessage("Modifier le service"),
    "egAnnualVacationRenovation": MessageLookupByLibrary.simpleMessage(
      "par ex. Vacances annuelles, rénovation...",
    ),
    "email": MessageLookupByLibrary.simpleMessage("E-mail"),
    "emailUs": MessageLookupByLibrary.simpleMessage("Envoyez-nous un e-mail"),
    "endDate": MessageLookupByLibrary.simpleMessage("Date de fin"),
    "enterCategoryNameHint": MessageLookupByLibrary.simpleMessage(
      "Saisir le nom de la catégorie",
    ),
    "enterCount": MessageLookupByLibrary.simpleMessage("Entrez le nombre"),
    "enterCouponCode": MessageLookupByLibrary.simpleMessage(
      "Entrez le code promo",
    ),
    "enterCouponName": MessageLookupByLibrary.simpleMessage(
      "Entrez le nom du coupon",
    ),
    "enterDescription": MessageLookupByLibrary.simpleMessage(
      "Saisissez une description",
    ),
    "enterDescriptionHint": MessageLookupByLibrary.simpleMessage(
      "Entrer une description",
    ),
    "enterDescriptionInEnglish": MessageLookupByLibrary.simpleMessage(
      "Saisir la description en anglais...",
    ),
    "enterDiscount": MessageLookupByLibrary.simpleMessage("Entrez la remise"),
    "enterDiscountPrice": MessageLookupByLibrary.simpleMessage(
      "Saisir le prix de remise",
    ),
    "enterDiscountPriceHint": MessageLookupByLibrary.simpleMessage(
      "Entrer le prix réduit",
    ),
    "enterItemNameHint": MessageLookupByLibrary.simpleMessage(
      "Entrer le nom de l\'article",
    ),
    "enterMaxQuantityHint": MessageLookupByLibrary.simpleMessage(
      "Entrer la quantité maximale autorisée",
    ),
    "enterMaximumAllowedQuantity": MessageLookupByLibrary.simpleMessage(
      "Saisir la quantité maximale autorisée",
    ),
    "enterMinutes": MessageLookupByLibrary.simpleMessage("Saisir les minutes"),
    "enterMinutesHint": MessageLookupByLibrary.simpleMessage(
      "Entrer les minutes",
    ),
    "enterPrice": MessageLookupByLibrary.simpleMessage("Saisir le prix"),
    "enterPriceHint": MessageLookupByLibrary.simpleMessage("Entrer le prix"),
    "enterSerialNumber": MessageLookupByLibrary.simpleMessage(
      "Saisir le numéro de série",
    ),
    "enterSerialNumberHint": MessageLookupByLibrary.simpleMessage(
      "Entrer le numéro de série",
    ),
    "enterTagNameHint": MessageLookupByLibrary.simpleMessage(
      "Saisir le nom du tag",
    ),
    "enterYourName": MessageLookupByLibrary.simpleMessage("Entrez votre nom"),
    "enterYourPassword": MessageLookupByLibrary.simpleMessage(
      "Entrez votre mot de passe",
    ),
    "enterYourQuantityHere": MessageLookupByLibrary.simpleMessage(
      "Entrez la quantité ici",
    ),
    "enterYourUsername": MessageLookupByLibrary.simpleMessage(
      "Entrez votre nom d\'utilisateur",
    ),
    "enterYourWhatsappNumber": MessageLookupByLibrary.simpleMessage(
      "Entrez votre numéro WhatsApp",
    ),
    "errorLoadFailed": MessageLookupByLibrary.simpleMessage(
      "Impossible de charger cette page. Veuillez réessayer.",
    ),
    "errorScreenFailed": MessageLookupByLibrary.simpleMessage(
      "Un problème est survenu lors de l\'affichage de cet écran.",
    ),
    "errorServer": MessageLookupByLibrary.simpleMessage(
      "Le serveur rencontre un problème. Veuillez réessayer dans un instant.",
    ),
    "errorSessionExpired": MessageLookupByLibrary.simpleMessage(
      "Votre session a expiré. Veuillez vous reconnecter.",
    ),
    "errorTakingTooLong": MessageLookupByLibrary.simpleMessage(
      "Le chargement prend plus de temps que prévu. Vérifiez votre connexion et réessayez.",
    ),
    "expiresInDays": m30,
    "failedToUpdateItem": MessageLookupByLibrary.simpleMessage(
      "Échec de la mise à jour de l\'article",
    ),
    "feePaidByCustomer": MessageLookupByLibrary.simpleMessage("Le client"),
    "feePaidBySaimpex": MessageLookupByLibrary.simpleMessage("SAIMPEX"),
    "feePaidByStore": MessageLookupByLibrary.simpleMessage("Votre magasin"),
    "feePaidSplit": m31,
    "filters": MessageLookupByLibrary.simpleMessage("Filtres"),
    "filtersSorting": MessageLookupByLibrary.simpleMessage("Filtres et tri"),
    "findSomethingFromThisRestaurant": MessageLookupByLibrary.simpleMessage(
      "Trouvez quelque chose dans ce restaurant",
    ),
    "food": MessageLookupByLibrary.simpleMessage("Nourriture"),
    "foodPermit": MessageLookupByLibrary.simpleMessage("Permis alimentaire"),
    "friday": MessageLookupByLibrary.simpleMessage("Vendredi"),
    "fromDate": MessageLookupByLibrary.simpleMessage("Date de Début"),
    "fullName": MessageLookupByLibrary.simpleMessage("Nom complet"),
    "gallery": MessageLookupByLibrary.simpleMessage("Galerie"),
    "gasEmptyCylindersToCollect": m32,
    "getDirections": MessageLookupByLibrary.simpleMessage("Itinéraire"),
    "goToDashboard": MessageLookupByLibrary.simpleMessage(
      "Aller au tableau de bord",
    ),
    "gotIt": MessageLookupByLibrary.simpleMessage("Compris"),
    "grilledChicken": MessageLookupByLibrary.simpleMessage("Poulet Grillé"),
    "grocery": MessageLookupByLibrary.simpleMessage("Épicerie"),
    "gstNumber": MessageLookupByLibrary.simpleMessage("Numéro de TVA"),
    "gstVat": MessageLookupByLibrary.simpleMessage("GST/TVA"),
    "guestLogin": MessageLookupByLibrary.simpleMessage("Connexion invité"),
    "hAgo": MessageLookupByLibrary.simpleMessage("il y a"),
    "hcfAddOnsHeader": MessageLookupByLibrary.simpleMessage("SUPPLÉMENTS :"),
    "hcfAreasHeader": MessageLookupByLibrary.simpleMessage("ZONES"),
    "hcfBusinessReview": MessageLookupByLibrary.simpleMessage(
      "Avis sur l\'entreprise",
    ),
    "hcfIssueCoveredHeader": MessageLookupByLibrary.simpleMessage(
      "NUISIBLES TRAITÉS :",
    ),
    "hcfIssuesHeader": MessageLookupByLibrary.simpleMessage("PROBLÈMES"),
    "helpSupport": MessageLookupByLibrary.simpleMessage("Aide et assistance"),
    "hideFor1Hour": MessageLookupByLibrary.simpleMessage("Pendant 1 heure"),
    "hideFor4Hours": MessageLookupByLibrary.simpleMessage("Pendant 4 heures"),
    "hideProduct": MessageLookupByLibrary.simpleMessage("Masquer"),
    "hideProductHelp": MessageLookupByLibrary.simpleMessage(
      "Les clients ne peuvent ni le voir ni le commander tant qu\'il est masqué.",
    ),
    "hideProductTitle": MessageLookupByLibrary.simpleMessage(
      "Masquer ce produit",
    ),
    "hideUntilEndOfToday": MessageLookupByLibrary.simpleMessage(
      "Jusqu\'à la fin de la journée",
    ),
    "hideUntilShown": MessageLookupByLibrary.simpleMessage(
      "Jusqu\'à ce que je l\'affiche",
    ),
    "history": MessageLookupByLibrary.simpleMessage("Historique"),
    "holderName": MessageLookupByLibrary.simpleMessage("Nom du titulaire"),
    "home": MessageLookupByLibrary.simpleMessage("Accueil"),
    "homeWorkplacePricing": MessageLookupByLibrary.simpleMessage(
      "Prix à domicile / au travail",
    ),
    "homeWorkplacePricingHelp": MessageLookupByLibrary.simpleMessage(
      "Supplément quand vous vous déplacez chez le client, selon la distance.",
    ),
    "hr24": MessageLookupByLibrary.simpleMessage("24 h"),
    "ibanNumber": MessageLookupByLibrary.simpleMessage("Numéro IBAN"),
    "idNumber": MessageLookupByLibrary.simpleMessage("Identifiant"),
    "identityProofDocument": MessageLookupByLibrary.simpleMessage(
      "Document de preuve d\'identité",
    ),
    "imageFileNamesMustStartWithRestaurantmenusfilenameextensionEgRestaurantmenuspizzajpg":
        MessageLookupByLibrary.simpleMessage(
          "Les noms de fichiers image doivent commencer par restaurant/menus/{filename.extension} (par ex. restaurant/menus/pizza.jpg).",
        ),
    "imageFileNaming": MessageLookupByLibrary.simpleMessage(
      "Nommage des fichiers image",
    ),
    "importFailedBody": MessageLookupByLibrary.simpleMessage(
      "Aucun article n\'a été ajouté. Corrigez ces lignes dans le fichier puis renvoyez-le.",
    ),
    "importFailedTitle": MessageLookupByLibrary.simpleMessage(
      "Échec de l\'import",
    ),
    "importSelectCategoryFirst": MessageLookupByLibrary.simpleMessage(
      "Choisissez une catégorie avant l\'envoi.",
    ),
    "importSelectCategoryHint": MessageLookupByLibrary.simpleMessage(
      "Choisissez une catégorie et importez des articles en masse",
    ),
    "inactive": MessageLookupByLibrary.simpleMessage("INACTIF"),
    "inactiveLabel": MessageLookupByLibrary.simpleMessage("Inactif"),
    "instructions": MessageLookupByLibrary.simpleMessage("Instructions"),
    "invalidItemidWidgetitemid": MessageLookupByLibrary.simpleMessage(
      "ID d\'élément invalide : \${widget.itemId}",
    ),
    "invalidProductId": MessageLookupByLibrary.simpleMessage(
      "ID de produit invalide",
    ),
    "invalidProductInformation": MessageLookupByLibrary.simpleMessage(
      "Informations produit invalides",
    ),
    "isVeg": MessageLookupByLibrary.simpleMessage("Est végétarien"),
    "isVegLabel": MessageLookupByLibrary.simpleMessage("Végétarien ?"),
    "item": MessageLookupByLibrary.simpleMessage("Article"),
    "itemBulkImport": MessageLookupByLibrary.simpleMessage(
      "Import groupé d’articles",
    ),
    "itemDetailAddExtras": MessageLookupByLibrary.simpleMessage("Suppléments"),
    "itemDetailCategoryLabel": MessageLookupByLibrary.simpleMessage(
      "Catégorie :",
    ),
    "itemDetailDaysAgo": m33,
    "itemDetailHoursAgo": m34,
    "itemDetailJustNow": MessageLookupByLibrary.simpleMessage("À l\'instant"),
    "itemDetailMinShort": MessageLookupByLibrary.simpleMessage("min"),
    "itemDetailMinutesAgo": m35,
    "itemDetailOptional": MessageLookupByLibrary.simpleMessage("Facultatif"),
    "itemDetailPrepTimeLabel": MessageLookupByLibrary.simpleMessage(
      "Temps de préparation :",
    ),
    "itemDetailRequired": MessageLookupByLibrary.simpleMessage("Obligatoire"),
    "itemDetailSelectCount": m36,
    "itemDetailSerialNoLabel": MessageLookupByLibrary.simpleMessage(
      "N° de série :",
    ),
    "itemDetailUpToCount": m37,
    "itemDetailVariants": MessageLookupByLibrary.simpleMessage("Variantes"),
    "itemDetailViewStockHistory": MessageLookupByLibrary.simpleMessage(
      "Voir l\'historique du stock",
    ),
    "itemFormAddAnotherItem": MessageLookupByLibrary.simpleMessage(
      "Ajouter un autre article",
    ),
    "itemFormAddExtras": MessageLookupByLibrary.simpleMessage(
      "Ajouter des suppléments",
    ),
    "itemFormAddOption": MessageLookupByLibrary.simpleMessage(
      "Ajouter une option",
    ),
    "itemFormAddOptionGroup": MessageLookupByLibrary.simpleMessage(
      "Ajouter un groupe d\'options",
    ),
    "itemFormAddVariant": MessageLookupByLibrary.simpleMessage(
      "Ajouter une variante",
    ),
    "itemFormAdditionalPrice": MessageLookupByLibrary.simpleMessage(
      "Prix supplémentaire",
    ),
    "itemFormCurrency": MessageLookupByLibrary.simpleMessage("MRU"),
    "itemFormDeleteGroup": MessageLookupByLibrary.simpleMessage(
      "Supprimer le groupe",
    ),
    "itemFormEditOption": MessageLookupByLibrary.simpleMessage(
      "Modifier l\'option",
    ),
    "itemFormGroupName": MessageLookupByLibrary.simpleMessage("Nom du groupe"),
    "itemFormGroupNameHint": MessageLookupByLibrary.simpleMessage(
      "ex. Choisissez votre accompagnement, Ajoutez un supplément...",
    ),
    "itemFormItemImages": MessageLookupByLibrary.simpleMessage(
      "Images de l\'article",
    ),
    "itemFormItemName": MessageLookupByLibrary.simpleMessage(
      "Nom de l\'article",
    ),
    "itemFormItemNameHint": MessageLookupByLibrary.simpleMessage("ex. Burger"),
    "itemFormMaxSelections": MessageLookupByLibrary.simpleMessage(
      "Sélections maximum",
    ),
    "itemFormMinSelections": MessageLookupByLibrary.simpleMessage(
      "Sélections minimum",
    ),
    "itemFormOptionGroups": MessageLookupByLibrary.simpleMessage(
      "Groupes d\'options",
    ),
    "itemFormOptionImage": MessageLookupByLibrary.simpleMessage(
      "Image de l\'option",
    ),
    "itemFormOptionName": MessageLookupByLibrary.simpleMessage(
      "Nom de l\'option",
    ),
    "itemFormOptionNameHint": MessageLookupByLibrary.simpleMessage(
      "Saisir le nom de l\'option",
    ),
    "itemFormRequired": MessageLookupByLibrary.simpleMessage("Obligatoire"),
    "itemFormSaveOption": MessageLookupByLibrary.simpleMessage(
      "Enregistrer l\'option",
    ),
    "itemFormSelectTags": MessageLookupByLibrary.simpleMessage(
      "Sélectionner des étiquettes",
    ),
    "itemFormSelectionRequirement": MessageLookupByLibrary.simpleMessage(
      "Type de sélection",
    ),
    "itemFormVariantGroupHint": MessageLookupByLibrary.simpleMessage(
      "ex. Choisissez votre portion",
    ),
    "itemFormVariantGroupName": MessageLookupByLibrary.simpleMessage(
      "Nom du groupe de variantes",
    ),
    "itemFormVariantImage": MessageLookupByLibrary.simpleMessage(
      "Image de la variante",
    ),
    "itemFormVariantName": MessageLookupByLibrary.simpleMessage(
      "Nom de la variante",
    ),
    "itemFormVariantRequired": MessageLookupByLibrary.simpleMessage(
      "Ajoutez au moins une variante avec un nom et un prix",
    ),
    "itemFormVariants": MessageLookupByLibrary.simpleMessage("Variantes"),
    "itemIdLabel": MessageLookupByLibrary.simpleMessage("ID de l\'article"),
    "itemImage": MessageLookupByLibrary.simpleMessage("Image de l\'élément"),
    "itemImageLabel": MessageLookupByLibrary.simpleMessage(
      "Image de l\'article",
    ),
    "itemNameArabic": MessageLookupByLibrary.simpleMessage(
      "Nom de l\'élément (arabe)",
    ),
    "itemNameEnglish": MessageLookupByLibrary.simpleMessage(
      "Nom de l\'élément (anglais)",
    ),
    "itemNameEnglishLabel": MessageLookupByLibrary.simpleMessage(
      "Nom de l\'article (anglais)",
    ),
    "itemNameFrench": MessageLookupByLibrary.simpleMessage(
      "Nom de l\'élément (français)",
    ),
    "itemNameHint": MessageLookupByLibrary.simpleMessage(
      "Nom de l\'article, ex. Chemise",
    ),
    "itemNewArrivalTag": MessageLookupByLibrary.simpleMessage("Nouveauté"),
    "itemOrders": MessageLookupByLibrary.simpleMessage("COMMANDES D\'ARTICLES"),
    "itemOrdersHeader": MessageLookupByLibrary.simpleMessage(
      "COMMANDES D\'ARTICLES",
    ),
    "itemPopularTag": MessageLookupByLibrary.simpleMessage("Populaire"),
    "itemPricing": MessageLookupByLibrary.simpleMessage("Prix par article"),
    "itemPricingHelp": MessageLookupByLibrary.simpleMessage(
      "Fixez un prix pour chaque type de vêtement. Les clients choisissent les quantités en réservant.",
    ),
    "itemTotal": MessageLookupByLibrary.simpleMessage("Total de l’article"),
    "itemType": MessageLookupByLibrary.simpleMessage("Type d\'élément"),
    "itemTypeLabel": MessageLookupByLibrary.simpleMessage("Type d\'article"),
    "itemUpdatedSuccessfully": MessageLookupByLibrary.simpleMessage(
      "Article mis à jour avec succès",
    ),
    "itemValidationEnterDiscountPrice": MessageLookupByLibrary.simpleMessage(
      "Veuillez saisir le prix réduit",
    ),
    "itemValidationEnterName": MessageLookupByLibrary.simpleMessage(
      "Veuillez saisir le nom de l\'article",
    ),
    "itemValidationEnterPrepTime": MessageLookupByLibrary.simpleMessage(
      "Veuillez saisir le temps de préparation",
    ),
    "itemValidationEnterPrice": MessageLookupByLibrary.simpleMessage(
      "Veuillez saisir le prix",
    ),
    "itemValidationEnterSerialNumber": MessageLookupByLibrary.simpleMessage(
      "Veuillez saisir le numéro de série",
    ),
    "itemValidationMinOverMax": m38,
    "itemValidationSelectAttribute": MessageLookupByLibrary.simpleMessage(
      "Veuillez choisir un attribut",
    ),
    "itemValidationSelectCategory": MessageLookupByLibrary.simpleMessage(
      "Veuillez choisir une catégorie",
    ),
    "itemValidationSelectItem": MessageLookupByLibrary.simpleMessage(
      "Veuillez choisir un article",
    ),
    "itemValidationSelectTag": MessageLookupByLibrary.simpleMessage(
      "Veuillez choisir au moins une étiquette",
    ),
    "itemValidationTooFewOptions": m39,
    "items": MessageLookupByLibrary.simpleMessage("Articles"),
    "itemsCountLabel": MessageLookupByLibrary.simpleMessage(
      "NOMBRE D\'ARTICLES",
    ),
    "itemsTotal": MessageLookupByLibrary.simpleMessage("TOTAL DES ARTICLES"),
    "itemsTotalLabel": MessageLookupByLibrary.simpleMessage(
      "TOTAL DES ARTICLES",
    ),
    "joinedOn": MessageLookupByLibrary.simpleMessage("Inscrit le"),
    "km": MessageLookupByLibrary.simpleMessage("km"),
    "language": MessageLookupByLibrary.simpleMessage("Langue"),
    "lastPurchase": MessageLookupByLibrary.simpleMessage("Dernier achat"),
    "lastPurchaseLabel": MessageLookupByLibrary.simpleMessage("Dernier achat"),
    "laundryActualWeight": m40,
    "laundryActualWeightLabel": MessageLookupByLibrary.simpleMessage(
      "Poids réel",
    ),
    "laundryAdditionalPaymentPending": MessageLookupByLibrary.simpleMessage(
      "PAIEMENT SUPPLÉMENTAIRE EN ATTENTE",
    ),
    "laundryAlreadyPaid": MessageLookupByLibrary.simpleMessage("Déjà payé"),
    "laundryBalanceDue": MessageLookupByLibrary.simpleMessage("Reste à payer"),
    "laundryConfirmPickup": MessageLookupByLibrary.simpleMessage(
      "Confirmer le retrait",
    ),
    "laundryCustomerEstimate": m41,
    "laundryDelivered": MessageLookupByLibrary.simpleMessage("Livrée"),
    "laundryDelivery": MessageLookupByLibrary.simpleMessage("Livraison"),
    "laundryDeliveryTurnaround": MessageLookupByLibrary.simpleMessage(
      "Délai de livraison",
    ),
    "laundryFinalAmount": MessageLookupByLibrary.simpleMessage("Montant final"),
    "laundryInvoiceDifference": MessageLookupByLibrary.simpleMessage(
      "Différence de facture",
    ),
    "laundryMarkAsDelivered": MessageLookupByLibrary.simpleMessage(
      "Marquer comme livrée",
    ),
    "laundryMarkReadyForDelivery": MessageLookupByLibrary.simpleMessage(
      "Marquer prête à livrer",
    ),
    "laundryPaymentStatus": MessageLookupByLibrary.simpleMessage(
      "Statut du paiement",
    ),
    "laundryPickup": MessageLookupByLibrary.simpleMessage("Retrait"),
    "laundryPickupAndDelivery": MessageLookupByLibrary.simpleMessage(
      "Retrait et livraison",
    ),
    "laundryPickupSlot": MessageLookupByLibrary.simpleMessage(
      "Créneau de retrait",
    ),
    "laundryPriceBreakdown": MessageLookupByLibrary.simpleMessage(
      "Détail du prix",
    ),
    "laundryRatePerKg": m42,
    "laundryReadyForDelivery": MessageLookupByLibrary.simpleMessage(
      "Prête à livrer",
    ),
    "laundrySendPaymentRequest": MessageLookupByLibrary.simpleMessage(
      "Envoyer la demande de paiement",
    ),
    "laundryService": MessageLookupByLibrary.simpleMessage("Service"),
    "laundryVerifyWeight": MessageLookupByLibrary.simpleMessage(
      "Vérifier le poids",
    ),
    "laundryWaitingForPickup": MessageLookupByLibrary.simpleMessage(
      "En attente de retrait",
    ),
    "leave": MessageLookupByLibrary.simpleMessage("Congé"),
    "leaves": MessageLookupByLibrary.simpleMessage("Congés"),
    "leavesHistory": MessageLookupByLibrary.simpleMessage(
      "HISTORIQUE DES CONGÉS",
    ),
    "lnfEstimatedKg": m43,
    "lnfPaid": MessageLookupByLibrary.simpleMessage("Payé"),
    "loading": MessageLookupByLibrary.simpleMessage("Chargement..."),
    "loadingLocation": MessageLookupByLibrary.simpleMessage(
      "Chargement de la localisation…",
    ),
    "login": MessageLookupByLibrary.simpleMessage("Connexion"),
    "loginEnterPassword": MessageLookupByLibrary.simpleMessage(
      "Veuillez saisir votre mot de passe",
    ),
    "loginEnterUsername": MessageLookupByLibrary.simpleMessage(
      "Veuillez saisir votre nom d\'utilisateur",
    ),
    "loginFailed": MessageLookupByLibrary.simpleMessage(
      "Échec de la connexion. Veuillez réessayer.",
    ),
    "loginOrSignUp": MessageLookupByLibrary.simpleMessage(
      "Connexion ou inscription",
    ),
    "loginSuccessful": MessageLookupByLibrary.simpleMessage(
      "Connexion réussie",
    ),
    "logout": MessageLookupByLibrary.simpleMessage("Déconnexion"),
    "lunchMenu": MessageLookupByLibrary.simpleMessage("Menu du Déjeuner"),
    "mAgo": MessageLookupByLibrary.simpleMessage("il y a"),
    "mapsOpenFailed": MessageLookupByLibrary.simpleMessage(
      "Impossible d\'ouvrir l\'application de cartes.",
    ),
    "markAsBusy": MessageLookupByLibrary.simpleMessage("Marquer comme occupé"),
    "markAsBusyHelp": MessageLookupByLibrary.simpleMessage(
      "Les clients vous voient occupé et ne peuvent pas réserver pour l\'instant.",
    ),
    "markAsReady": MessageLookupByLibrary.simpleMessage("Marquer comme prêt"),
    "markLeave": MessageLookupByLibrary.simpleMessage("MARQUER UN CONGÉ"),
    "markLeaveButton": MessageLookupByLibrary.simpleMessage("Marquer le Congé"),
    "markSelfPickupCompleted": MessageLookupByLibrary.simpleMessage(
      "Retrait terminé",
    ),
    "maxAllowedQuantityLabel": MessageLookupByLibrary.simpleMessage(
      "Quantité maximale autorisée",
    ),
    "maxBookingsPerSlot": MessageLookupByLibrary.simpleMessage(
      "Réservations max par créneau",
    ),
    "maxKm": MessageLookupByLibrary.simpleMessage("Max"),
    "maximumAllowedQuantity": MessageLookupByLibrary.simpleMessage(
      "Quantité maximale autorisée",
    ),
    "member": MessageLookupByLibrary.simpleMessage("Membre"),
    "membership": MessageLookupByLibrary.simpleMessage("Adhésion"),
    "menu": MessageLookupByLibrary.simpleMessage("Menu"),
    "menuBulkImport": MessageLookupByLibrary.simpleMessage(
      "Importation en gros du menu",
    ),
    "menuExport": MessageLookupByLibrary.simpleMessage("Exporter"),
    "menuExportFailed": MessageLookupByLibrary.simpleMessage(
      "Impossible d\'exporter le menu. Réessayez.",
    ),
    "menuExportSaved": m44,
    "menuInformation": MessageLookupByLibrary.simpleMessage(
      "Informations du menu",
    ),
    "menuName": MessageLookupByLibrary.simpleMessage("NOM DU MENU"),
    "mgmtAddCategory": MessageLookupByLibrary.simpleMessage(
      "Ajouter une catégorie",
    ),
    "mgmtAddImage": MessageLookupByLibrary.simpleMessage("Ajouter une image"),
    "mgmtAddTag": MessageLookupByLibrary.simpleMessage("Ajouter une étiquette"),
    "mgmtCategories": MessageLookupByLibrary.simpleMessage("Catégories"),
    "mgmtCategoryAdded": MessageLookupByLibrary.simpleMessage(
      "Catégorie ajoutée avec succès",
    ),
    "mgmtCategoryDeleteFailed": MessageLookupByLibrary.simpleMessage(
      "Impossible de supprimer la catégorie",
    ),
    "mgmtCategoryDeleted": MessageLookupByLibrary.simpleMessage(
      "Catégorie supprimée avec succès",
    ),
    "mgmtCategorySaveFailed": MessageLookupByLibrary.simpleMessage(
      "Impossible d\'enregistrer la catégorie",
    ),
    "mgmtCategoryUpdated": MessageLookupByLibrary.simpleMessage(
      "Catégorie mise à jour avec succès",
    ),
    "mgmtChooseImageSource": MessageLookupByLibrary.simpleMessage(
      "Choisissez une image dans la galerie ou prenez une photo",
    ),
    "mgmtDeleteCategory": MessageLookupByLibrary.simpleMessage(
      "Supprimer la catégorie",
    ),
    "mgmtDeleteCategoryConfirm": m45,
    "mgmtDeleteTag": MessageLookupByLibrary.simpleMessage(
      "Supprimer l\'étiquette",
    ),
    "mgmtDeleteTagConfirm": m46,
    "mgmtEditCategory": MessageLookupByLibrary.simpleMessage(
      "Modifier la catégorie",
    ),
    "mgmtEditTag": MessageLookupByLibrary.simpleMessage(
      "Modifier l\'étiquette",
    ),
    "mgmtNoTagsFound": MessageLookupByLibrary.simpleMessage(
      "Aucune étiquette trouvée",
    ),
    "mgmtSearchCategory": MessageLookupByLibrary.simpleMessage(
      "Rechercher une catégorie",
    ),
    "mgmtSearchTag": MessageLookupByLibrary.simpleMessage(
      "Rechercher une étiquette",
    ),
    "mgmtSelectImage": MessageLookupByLibrary.simpleMessage(
      "Choisir une image",
    ),
    "mgmtStatusUpdateFailed": MessageLookupByLibrary.simpleMessage(
      "Impossible de mettre à jour le statut",
    ),
    "mgmtStatusUpdated": MessageLookupByLibrary.simpleMessage(
      "Statut mis à jour avec succès",
    ),
    "mgmtTagAdded": MessageLookupByLibrary.simpleMessage(
      "Étiquette ajoutée avec succès",
    ),
    "mgmtTagDeleteFailed": MessageLookupByLibrary.simpleMessage(
      "Impossible de supprimer l\'étiquette",
    ),
    "mgmtTagDeleted": MessageLookupByLibrary.simpleMessage(
      "Étiquette supprimée avec succès",
    ),
    "mgmtTagSaveFailed": MessageLookupByLibrary.simpleMessage(
      "Impossible d\'enregistrer l\'étiquette",
    ),
    "mgmtTagUpdated": MessageLookupByLibrary.simpleMessage(
      "Étiquette mise à jour avec succès",
    ),
    "mgmtUpdateStatus": MessageLookupByLibrary.simpleMessage(
      "Modifier le statut",
    ),
    "minKm": MessageLookupByLibrary.simpleMessage("Min"),
    "minimumOrderValue": MessageLookupByLibrary.simpleMessage(
      "Commande minimum",
    ),
    "mins": MessageLookupByLibrary.simpleMessage("min"),
    "minutesShort": m47,
    "missedSomething": MessageLookupByLibrary.simpleMessage(
      "Vous avez oublié quelque chose ?",
    ),
    "monday": MessageLookupByLibrary.simpleMessage("Lundi"),
    "morePoints": MessageLookupByLibrary.simpleMessage("Plus de points"),
    "mruOnThisOrder": MessageLookupByLibrary.simpleMessage(
      "MRU sur cette commande",
    ),
    "mruPerKg": MessageLookupByLibrary.simpleMessage("MRU / kg"),
    "mruPerUnit": m48,
    "mruWithThisCode": MessageLookupByLibrary.simpleMessage("MRU avec ce code"),
    "myCleaners": MessageLookupByLibrary.simpleMessage("Mes agents"),
    "myOrders": MessageLookupByLibrary.simpleMessage("Mes commandes"),
    "myPoints": MessageLookupByLibrary.simpleMessage("Mes points"),
    "myRestaurant": MessageLookupByLibrary.simpleMessage("Mon Restaurant"),
    "myStore": MessageLookupByLibrary.simpleMessage("Mon magasin"),
    "name": MessageLookupByLibrary.simpleMessage("Nom"),
    "nationalIdNumber": MessageLookupByLibrary.simpleMessage(
      "Numéro d\'ID national",
    ),
    "nationalIdType": MessageLookupByLibrary.simpleMessage(
      "Type d\'ID national",
    ),
    "need": MessageLookupByLibrary.simpleMessage("Besoin"),
    "needItFreshAddItToYourCart": MessageLookupByLibrary.simpleMessage(
      "Besoin de fraîcheur ? Ajoutez-le à votre panier !",
    ),
    "needsAnUpdate": MessageLookupByLibrary.simpleMessage(
      "Nécessite une mise à jour",
    ),
    "needsYourAttention": MessageLookupByLibrary.simpleMessage("À traiter"),
    "no": MessageLookupByLibrary.simpleMessage("Non"),
    "noBalanceAdjustmentsYet": MessageLookupByLibrary.simpleMessage(
      "Aucun ajustement du solde pour le moment",
    ),
    "noBasketsFound": MessageLookupByLibrary.simpleMessage(
      "Aucun panier trouvé",
    ),
    "noCategoriesFound": MessageLookupByLibrary.simpleMessage(
      "Aucune catégorie trouvée",
    ),
    "noCategoryRequests": MessageLookupByLibrary.simpleMessage(
      "Aucune demande pour l\'instant.",
    ),
    "noCleanersYet": MessageLookupByLibrary.simpleMessage(
      "Aucun agent pour l\'instant.",
    ),
    "noComment": MessageLookupByLibrary.simpleMessage("Aucun commentaire"),
    "noCommentProvided": MessageLookupByLibrary.simpleMessage(
      "Aucun commentaire fourni",
    ),
    "noCompletedLeavesFound": MessageLookupByLibrary.simpleMessage(
      "Aucun congé terminé trouvé",
    ),
    "noConversations": MessageLookupByLibrary.simpleMessage(
      "Aucune conversation",
    ),
    "noConversationsFound": MessageLookupByLibrary.simpleMessage(
      "Aucune conversation trouvée",
    ),
    "noCouponsAvailable": MessageLookupByLibrary.simpleMessage(
      "Aucun coupon disponible",
    ),
    "noCouponsAvailableRightNow": MessageLookupByLibrary.simpleMessage(
      "Aucun coupon disponible pour le moment",
    ),
    "noCouponsFound": MessageLookupByLibrary.simpleMessage(
      "Aucun coupon trouvé",
    ),
    "noDeliveryBoysFound": MessageLookupByLibrary.simpleMessage(
      "Aucun livreur trouvé",
    ),
    "noDescriptionAvailable": MessageLookupByLibrary.simpleMessage(
      "Aucune description disponible",
    ),
    "noEarningsYet": MessageLookupByLibrary.simpleMessage(
      "Aucun gain pour l\'instant.",
    ),
    "noGroceriesFound": MessageLookupByLibrary.simpleMessage(
      "Aucun produit alimentaire trouvé",
    ),
    "noGroceryOrdersYet": MessageLookupByLibrary.simpleMessage(
      "Aucune commande d’épicerie pour le moment",
    ),
    "noInternetConnection": MessageLookupByLibrary.simpleMessage(
      "Aucune connexion Internet",
    ),
    "noInternetConnectionDescription": MessageLookupByLibrary.simpleMessage(
      "Veuillez vérifier votre connexion Internet et réessayer",
    ),
    "noItemsFound": MessageLookupByLibrary.simpleMessage(
      "Aucun article trouvé",
    ),
    "noLabel": MessageLookupByLibrary.simpleMessage("Non"),
    "noLeaveHistoryFound": MessageLookupByLibrary.simpleMessage(
      "Aucun historique de congés trouvé.",
    ),
    "noMenusFound": MessageLookupByLibrary.simpleMessage("Aucun menu trouvé."),
    "noMessages": MessageLookupByLibrary.simpleMessage("Aucun message"),
    "noMessagesYet": MessageLookupByLibrary.simpleMessage(
      "Aucun message pour le moment",
    ),
    "noMinimum": MessageLookupByLibrary.simpleMessage("Aucune"),
    "noNotifications": MessageLookupByLibrary.simpleMessage(
      "Aucune notification trouvée",
    ),
    "noNotificationsFound": MessageLookupByLibrary.simpleMessage(
      "Aucune notification trouvée",
    ),
    "noOptionsAvailable": MessageLookupByLibrary.simpleMessage(
      "Aucune option disponible",
    ),
    "noOrderDetailsFound": MessageLookupByLibrary.simpleMessage(
      "Aucun détail de commande trouvé",
    ),
    "noOrders": MessageLookupByLibrary.simpleMessage("Aucune commande"),
    "noOrdersFound": MessageLookupByLibrary.simpleMessage(
      "Aucune commande trouvée",
    ),
    "noPairedPrinters": MessageLookupByLibrary.simpleMessage(
      "Aucun appareil Bluetooth associé. Associez d\'abord l\'imprimante dans les paramètres Bluetooth d\'Android.",
    ),
    "noPayoutsYet": MessageLookupByLibrary.simpleMessage(
      "Aucun paiement pour le moment",
    ),
    "noPopularItemsFound": MessageLookupByLibrary.simpleMessage(
      "Aucun article populaire trouvé",
    ),
    "noRedeemableRewards": MessageLookupByLibrary.simpleMessage(
      "Aucune récompense échangeable",
    ),
    "noRedeemedCustomersFound": MessageLookupByLibrary.simpleMessage(
      "Aucun client ayant utilisé des points trouvé",
    ),
    "noReportsInThisDateRange": MessageLookupByLibrary.simpleMessage(
      "Aucun rapport pour cette période",
    ),
    "noRestaurantsFound": MessageLookupByLibrary.simpleMessage(
      "Aucun restaurant trouvé",
    ),
    "noRestaurantsFounds": MessageLookupByLibrary.simpleMessage(
      "Aucun restaurant trouvé",
    ),
    "noReviewsFound": MessageLookupByLibrary.simpleMessage("Aucun avis trouvé"),
    "noStoresFound": MessageLookupByLibrary.simpleMessage(
      "Aucun magasin trouvé",
    ),
    "noSupportMessages": MessageLookupByLibrary.simpleMessage(
      "Aucun message de SAIMPEX pour l\'instant.",
    ),
    "noTrackingDetailsFound": MessageLookupByLibrary.simpleMessage(
      "Aucun détail de suivi trouvé",
    ),
    "noTransactionHistoryAvailable": MessageLookupByLibrary.simpleMessage(
      "Aucun historique de transactions disponible",
    ),
    "noUpcomingLeavesFound": MessageLookupByLibrary.simpleMessage(
      "Aucun congé à venir trouvé",
    ),
    "noUpcomingPreorders": MessageLookupByLibrary.simpleMessage(
      "Aucune précommande à venir",
    ),
    "nonVeg": MessageLookupByLibrary.simpleMessage("Non végétarien"),
    "notes": MessageLookupByLibrary.simpleMessage("Notes"),
    "notification": MessageLookupByLibrary.simpleMessage("Notification"),
    "notifications": MessageLookupByLibrary.simpleMessage("Notifications"),
    "now": MessageLookupByLibrary.simpleMessage("Maintenant"),
    "off": MessageLookupByLibrary.simpleMessage("OFF"),
    "onceYouHaveDownloadedAndFilledTheTemplateSelectThe":
        MessageLookupByLibrary.simpleMessage(
          "Une fois le modèle téléchargé et rempli, sélectionnez la catégorie correspondante et téléversez le fichier.",
        ),
    "ongoing": MessageLookupByLibrary.simpleMessage("En cours"),
    "onlinePayment": MessageLookupByLibrary.simpleMessage("Paiement en ligne"),
    "openOrder": MessageLookupByLibrary.simpleMessage("Ouvrir la commande"),
    "openWithAnotherApp": MessageLookupByLibrary.simpleMessage(
      "Ouvrir avec une autre application",
    ),
    "order": MessageLookupByLibrary.simpleMessage("Commande"),
    "orderAccepted": MessageLookupByLibrary.simpleMessage("Commande acceptée"),
    "orderAcceptedSuccessfully": MessageLookupByLibrary.simpleMessage(
      "Commande acceptée avec succès",
    ),
    "orderAmount": MessageLookupByLibrary.simpleMessage(
      "Montant de la commande",
    ),
    "orderColon": MessageLookupByLibrary.simpleMessage("Commande : "),
    "orderDetails": MessageLookupByLibrary.simpleMessage(
      "Détails de la commande",
    ),
    "orderDetailsNotFound": MessageLookupByLibrary.simpleMessage(
      "Détails de commande introuvables",
    ),
    "orderDurationBreakdown": MessageLookupByLibrary.simpleMessage(
      "Durées par étape",
    ),
    "orderIdLabel": m49,
    "orderItems": MessageLookupByLibrary.simpleMessage(
      "Articles de la commande",
    ),
    "orderMarkedPickedUpSuccessfully": MessageLookupByLibrary.simpleMessage(
      "Commande marquée comme récupérée avec succès",
    ),
    "orderMarkedReadySuccessfully": MessageLookupByLibrary.simpleMessage(
      "Commande marquée comme prête",
    ),
    "orderPickedUp": MessageLookupByLibrary.simpleMessage("Commande récupérée"),
    "orderPlaced": MessageLookupByLibrary.simpleMessage("Commande passée"),
    "orderPlacedSuccessfully": MessageLookupByLibrary.simpleMessage(
      "Commande passée avec succès !",
    ),
    "orderPreparationStarted": MessageLookupByLibrary.simpleMessage(
      "Préparation de la commande commencée",
    ),
    "orderPreparationStartedSuccessfully": MessageLookupByLibrary.simpleMessage(
      "Préparation de la commande démarrée",
    ),
    "orderReady": MessageLookupByLibrary.simpleMessage("Commande prête"),
    "orderRejectedSuccessfully": MessageLookupByLibrary.simpleMessage(
      "Commande refusée",
    ),
    "orderRules": MessageLookupByLibrary.simpleMessage("Règles de commande"),
    "orderRulesSetBySaimpex": MessageLookupByLibrary.simpleMessage(
      "SAIMPEX fixe ces règles. Pour les changer, écrivez à SAIMPEX depuis Messages du support ou Aide et support.",
    ),
    "orderRulesUnavailable": MessageLookupByLibrary.simpleMessage(
      "Impossible de charger les règles de commande.",
    ),
    "orderSuccessfullyPlacedBy": MessageLookupByLibrary.simpleMessage(
      "Commande passée avec succès par",
    ),
    "orderTimeline": MessageLookupByLibrary.simpleMessage(
      "Chronologie de la commande",
    ),
    "ordered": MessageLookupByLibrary.simpleMessage("Commandé"),
    "orderedItems": MessageLookupByLibrary.simpleMessage("Articles commandés"),
    "orders": MessageLookupByLibrary.simpleMessage("Commandes"),
    "ordersCountLabel": MessageLookupByLibrary.simpleMessage(
      "NOMBRE DE COMMANDES",
    ),
    "ordersHeader": MessageLookupByLibrary.simpleMessage("COMMANDES"),
    "otpVerification": MessageLookupByLibrary.simpleMessage("Vérification OTP"),
    "outOfStock": MessageLookupByLibrary.simpleMessage("En rupture de stock"),
    "owner": MessageLookupByLibrary.simpleMessage("Propriétaire"),
    "ownerEmail": MessageLookupByLibrary.simpleMessage("Email du propriétaire"),
    "ownerIdentityProof": MessageLookupByLibrary.simpleMessage(
      "PREUVE D\'IDENTITÉ DU PROPRIÉTAIRE",
    ),
    "ownerName": MessageLookupByLibrary.simpleMessage("Nom du propriétaire"),
    "ownerPhone": MessageLookupByLibrary.simpleMessage(
      "Téléphone du propriétaire",
    ),
    "packagingCost": MessageLookupByLibrary.simpleMessage("Coût d\'emballage"),
    "paper58mm": MessageLookupByLibrary.simpleMessage("58 mm"),
    "paper80mm": MessageLookupByLibrary.simpleMessage("80 mm"),
    "paperSize": MessageLookupByLibrary.simpleMessage("Taille du papier"),
    "paperSizeHint": MessageLookupByLibrary.simpleMessage(
      "Si les tickets sont trop longs ou si les lignes sont coupées, choisissez la taille de votre rouleau.",
    ),
    "password": MessageLookupByLibrary.simpleMessage("Mot de passe"),
    "pay": MessageLookupByLibrary.simpleMessage("Payer"),
    "payAfterDelivery": MessageLookupByLibrary.simpleMessage(
      "Payer après la livraison",
    ),
    "paymentDetails": MessageLookupByLibrary.simpleMessage(
      "DÉTAILS DU PAIEMENT",
    ),
    "paymentId": MessageLookupByLibrary.simpleMessage("ID de paiement"),
    "paymentMethod": MessageLookupByLibrary.simpleMessage("Mode de paiement"),
    "paymentOn": MessageLookupByLibrary.simpleMessage("Paiement le"),
    "paymentSummary": MessageLookupByLibrary.simpleMessage(
      "Récapitulatif des paiements",
    ),
    "paymentSummaryDetails": MessageLookupByLibrary.simpleMessage(
      "DÉTAILS DE PAIEMENT",
    ),
    "paymentType": MessageLookupByLibrary.simpleMessage("Type de paiement"),
    "payoutReceived": MessageLookupByLibrary.simpleMessage("Paiements reçus"),
    "payouts": MessageLookupByLibrary.simpleMessage("Paiements"),
    "pending": MessageLookupByLibrary.simpleMessage("En attente"),
    "pendingOrderBalance": MessageLookupByLibrary.simpleMessage(
      "Solde des commandes en attente",
    ),
    "percentage": MessageLookupByLibrary.simpleMessage("Pourcentage"),
    "pfDeliveryPartners": MessageLookupByLibrary.simpleMessage(
      "Partenaires de livraison",
    ),
    "pfFailedToUnmarkLeave": MessageLookupByLibrary.simpleMessage(
      "Impossible de retirer le congé",
    ),
    "pfLeaveUnmarked": MessageLookupByLibrary.simpleMessage(
      "Congé retiré avec succès",
    ),
    "pfTodayLabel": MessageLookupByLibrary.simpleMessage("Aujourd\'hui :"),
    "pharmacyDetailAwaitingCustomerPayment":
        MessageLookupByLibrary.simpleMessage(
          "En attente du paiement du client",
        ),
    "pharmacyDetailBadgeAwaitingPayment": MessageLookupByLibrary.simpleMessage(
      "EN ATTENTE DE PAIEMENT",
    ),
    "pharmacyDetailBadgeDelivered": MessageLookupByLibrary.simpleMessage(
      "LIVRÉE",
    ),
    "pharmacyDetailBadgeNew": MessageLookupByLibrary.simpleMessage("NOUVELLE"),
    "pharmacyDetailBadgePreparing": MessageLookupByLibrary.simpleMessage(
      "EN PRÉPARATION",
    ),
    "pharmacyDetailBadgeReady": MessageLookupByLibrary.simpleMessage("PRÊTE"),
    "pharmacyDetailBadgeReviewCompleted": MessageLookupByLibrary.simpleMessage(
      "EXAMEN TERMINÉ",
    ),
    "pharmacyDetailBadgeReviewing": MessageLookupByLibrary.simpleMessage(
      "EN EXAMEN",
    ),
    "pharmacyDetailBadgeToPrepare": MessageLookupByLibrary.simpleMessage(
      "À PRÉPARER",
    ),
    "pharmacyDetailCustomerHeader": MessageLookupByLibrary.simpleMessage(
      "CLIENT",
    ),
    "pharmacyDetailDeliveryPartner": MessageLookupByLibrary.simpleMessage(
      "LIVREUR",
    ),
    "pharmacyDetailDeliveryType": MessageLookupByLibrary.simpleMessage(
      "TYPE DE LIVRAISON",
    ),
    "pharmacyDetailImageLoadFailed": MessageLookupByLibrary.simpleMessage(
      "Impossible de charger l\'ordonnance",
    ),
    "pharmacyDetailMarkReviewed": MessageLookupByLibrary.simpleMessage(
      "Marquer comme examinée",
    ),
    "pharmacyDetailNoPrescriptionImage": MessageLookupByLibrary.simpleMessage(
      "Aucune image d\'ordonnance",
    ),
    "pharmacyDetailOrderTimeline": MessageLookupByLibrary.simpleMessage(
      "CHRONOLOGIE DE LA COMMANDE",
    ),
    "pharmacyDetailPrescription": MessageLookupByLibrary.simpleMessage(
      "Ordonnance",
    ),
    "pharmacyDetailReadyForDispatch": MessageLookupByLibrary.simpleMessage(
      "Prête à expédier",
    ),
    "pharmacyDetailRequestId": MessageLookupByLibrary.simpleMessage(
      "N° DE DEMANDE",
    ),
    "pharmacyDetailReviewPrescription": MessageLookupByLibrary.simpleMessage(
      "Examiner l\'ordonnance",
    ),
    "pharmacyDetailRotate": MessageLookupByLibrary.simpleMessage("Pivoter"),
    "pharmacyDetailSpecialNotes": MessageLookupByLibrary.simpleMessage(
      "NOTES SPÉCIALES",
    ),
    "pharmacyDetailStartPreparing": MessageLookupByLibrary.simpleMessage(
      "Commencer la préparation",
    ),
    "pharmacyDetailStepOrderAccepted": MessageLookupByLibrary.simpleMessage(
      "Commande acceptée",
    ),
    "pharmacyDetailStepOrderDelivered": MessageLookupByLibrary.simpleMessage(
      "Commande livrée",
    ),
    "pharmacyDetailStepOrderReceived": MessageLookupByLibrary.simpleMessage(
      "Commande reçue",
    ),
    "pharmacyDetailStepPaid": MessageLookupByLibrary.simpleMessage("Payée"),
    "pharmacyDetailStepPartnerAssigned": MessageLookupByLibrary.simpleMessage(
      "Livreur assigné",
    ),
    "pharmacyDetailStepPickedUpByCustomer":
        MessageLookupByLibrary.simpleMessage("Retirée par le client"),
    "pharmacyDetailStepPickedUpByRider": MessageLookupByLibrary.simpleMessage(
      "Récupérée par le livreur",
    ),
    "pharmacyDetailStepPreparingMedicines":
        MessageLookupByLibrary.simpleMessage("Préparation des médicaments"),
    "pharmacyDetailStepPrescriptionReceived":
        MessageLookupByLibrary.simpleMessage("Ordonnance reçue"),
    "pharmacyDetailStepQuotationSent": MessageLookupByLibrary.simpleMessage(
      "Devis envoyé",
    ),
    "pharmacyDetailStepReadyForPickup": MessageLookupByLibrary.simpleMessage(
      "Prête à retirer",
    ),
    "pharmacyDetailStepReviewCompleted": MessageLookupByLibrary.simpleMessage(
      "Examen terminé",
    ),
    "pharmacyDetailStepUnderReview": MessageLookupByLibrary.simpleMessage(
      "En cours d\'examen",
    ),
    "pharmacyDetailUploadedPrescription": MessageLookupByLibrary.simpleMessage(
      "ORDONNANCE ENVOYÉE",
    ),
    "pharmacyDetailViewFullPrescription": MessageLookupByLibrary.simpleMessage(
      "Voir l\'ordonnance complète",
    ),
    "pharmacyDetailZoom": MessageLookupByLibrary.simpleMessage("Zoom"),
    "pharmacyDetailsTitle": MessageLookupByLibrary.simpleMessage(
      "DÉTAILS DE LA PHARMACIE",
    ),
    "pharmacyErrBarcodeUsed": MessageLookupByLibrary.simpleMessage(
      "Ce code-barres est déjà utilisé par un autre produit.",
    ),
    "pharmacyErrCategory": MessageLookupByLibrary.simpleMessage(
      "Sélectionnez une catégorie.",
    ),
    "pharmacyErrExpiry": MessageLookupByLibrary.simpleMessage(
      "Saisissez une date valide (mm/jj/aaaa).",
    ),
    "pharmacyErrLowStock": MessageLookupByLibrary.simpleMessage(
      "L\'alerte de stock bas doit être inférieure au stock disponible.",
    ),
    "pharmacyErrOfferAbovePrice": MessageLookupByLibrary.simpleMessage(
      "Le prix promotionnel ne peut pas dépasser le prix de vente.",
    ),
    "pharmacyErrPrice": MessageLookupByLibrary.simpleMessage(
      "Saisissez un montant supérieur à 0.",
    ),
    "pharmacyErrStock": MessageLookupByLibrary.simpleMessage(
      "Saisissez un nombre entier supérieur à 0.",
    ),
    "pharmacyErrWholeNumber": MessageLookupByLibrary.simpleMessage(
      "Saisissez un nombre entier, 0 ou plus.",
    ),
    "pharmacyGenericEquivalent": MessageLookupByLibrary.simpleMessage(
      "Équivalent générique",
    ),
    "pharmacyGenericEquivalentHelp": MessageLookupByLibrary.simpleMessage(
      "La version générique que les clients peuvent choisir à la place. Elle peut venir d\'une autre pharmacie.",
    ),
    "pharmacyGenericName": MessageLookupByLibrary.simpleMessage(
      "Nom générique",
    ),
    "pharmacyGenericNameHint": MessageLookupByLibrary.simpleMessage(
      "ex. Paracétamol",
    ),
    "pharmacyGenericNoMatch": MessageLookupByLibrary.simpleMessage(
      "Aucun produit trouvé",
    ),
    "pharmacyGenericNone": MessageLookupByLibrary.simpleMessage("Aucun"),
    "pharmacyGenericRemoveLink": MessageLookupByLibrary.simpleMessage(
      "Retirer le lien",
    ),
    "pharmacyGenericSearchHint": MessageLookupByLibrary.simpleMessage(
      "Rechercher par nom ou nom générique",
    ),
    "pharmacyGenericTypeTwo": MessageLookupByLibrary.simpleMessage(
      "Tapez au moins 2 lettres",
    ),
    "pharmacyHomeAwaitingPayment": MessageLookupByLibrary.simpleMessage(
      "En attente de paiement",
    ),
    "pharmacyHomeBadgeAwaitingPayment": MessageLookupByLibrary.simpleMessage(
      "EN ATTENTE DE PAIEMENT",
    ),
    "pharmacyHomeBadgeNew": MessageLookupByLibrary.simpleMessage("NOUVEAU"),
    "pharmacyHomeBadgeReviewCompleted": MessageLookupByLibrary.simpleMessage(
      "EXAMEN TERMINÉ",
    ),
    "pharmacyHomeBadgeReviewing": MessageLookupByLibrary.simpleMessage(
      "EN EXAMEN",
    ),
    "pharmacyHomeBadgeToPrepare": MessageLookupByLibrary.simpleMessage(
      "À PRÉPARER",
    ),
    "pharmacyHomeItemCount": m50,
    "pharmacyHomeMarkAsReviewed": MessageLookupByLibrary.simpleMessage(
      "Marquer comme examinée",
    ),
    "pharmacyHomeNotAssigned": MessageLookupByLibrary.simpleMessage(
      "Non assigné",
    ),
    "pharmacyHomeOneItem": MessageLookupByLibrary.simpleMessage("1 article"),
    "pharmacyHomeOrderCode": m51,
    "pharmacyHomePrescription": MessageLookupByLibrary.simpleMessage(
      "Ordonnance",
    ),
    "pharmacyHomePrescriptionCode": m52,
    "pharmacyHomeQuotationLabel": MessageLookupByLibrary.simpleMessage("DEVIS"),
    "pharmacyHomeReviewPrescription": MessageLookupByLibrary.simpleMessage(
      "Examiner l\'ordonnance",
    ),
    "pharmacyHomeStartPreparing": MessageLookupByLibrary.simpleMessage(
      "Commencer la préparation",
    ),
    "pharmacyHomeTotalsPeriod": MessageLookupByLibrary.simpleMessage(
      "Depuis le début · commandes annulées non comptées",
    ),
    "pharmacyHomeViewFullPrescription": MessageLookupByLibrary.simpleMessage(
      "Voir l\'ordonnance complète",
    ),
    "pharmacyInvBoxes": MessageLookupByLibrary.simpleMessage("Boîtes"),
    "pharmacyInvCameraPermissionBarcode": MessageLookupByLibrary.simpleMessage(
      "L\'autorisation de la caméra est nécessaire pour scanner les codes-barres",
    ),
    "pharmacyInvCategoryAnalgesics": MessageLookupByLibrary.simpleMessage(
      "Analgésiques et antipyrétiques",
    ),
    "pharmacyInvCategoryMedicalDevices": MessageLookupByLibrary.simpleMessage(
      "Dispositifs médicaux",
    ),
    "pharmacyInvCategoryVitamins": MessageLookupByLibrary.simpleMessage(
      "Vitamines",
    ),
    "pharmacyInvCurrentStock": MessageLookupByLibrary.simpleMessage(
      "Stock actuel",
    ),
    "pharmacyInvDeleteProduct": MessageLookupByLibrary.simpleMessage(
      "Supprimer le produit",
    ),
    "pharmacyInvDosage": MessageLookupByLibrary.simpleMessage("Dosage"),
    "pharmacyInvEditProduct": MessageLookupByLibrary.simpleMessage(
      "Modifier le produit",
    ),
    "pharmacyInvEnterQuantity": MessageLookupByLibrary.simpleMessage(
      "Veuillez saisir la quantité",
    ),
    "pharmacyInvEnterValidQuantity": MessageLookupByLibrary.simpleMessage(
      "Veuillez saisir une quantité valide",
    ),
    "pharmacyInvExpiry": MessageLookupByLibrary.simpleMessage("Expiration"),
    "pharmacyInvExpiryDate": MessageLookupByLibrary.simpleMessage(
      "Date d\'expiration",
    ),
    "pharmacyInvForm": MessageLookupByLibrary.simpleMessage("Forme"),
    "pharmacyInvFormCapsule": MessageLookupByLibrary.simpleMessage("Gélule"),
    "pharmacyInvFormDevice": MessageLookupByLibrary.simpleMessage("Appareil"),
    "pharmacyInvFormSyrup": MessageLookupByLibrary.simpleMessage("Sirop"),
    "pharmacyInvFormTablet": MessageLookupByLibrary.simpleMessage("Comprimé"),
    "pharmacyInvItemIdMissing": MessageLookupByLibrary.simpleMessage(
      "L\'identifiant de l\'article est manquant",
    ),
    "pharmacyInvMedicineName": MessageLookupByLibrary.simpleMessage(
      "Nom du médicament",
    ),
    "pharmacyInvMedicineNameHint": MessageLookupByLibrary.simpleMessage(
      "ex. Paracétamol 500 mg",
    ),
    "pharmacyInvNoMedicinesFound": MessageLookupByLibrary.simpleMessage(
      "Aucun médicament trouvé",
    ),
    "pharmacyInvPositionBarcode": MessageLookupByLibrary.simpleMessage(
      "Placez le code-barres dans le cadre",
    ),
    "pharmacyInvPrescriptionRequired": MessageLookupByLibrary.simpleMessage(
      "Ordonnance requise",
    ),
    "pharmacyInvPrescriptionRequiredHint": MessageLookupByLibrary.simpleMessage(
      "Le client doit fournir une ordonnance",
    ),
    "pharmacyInvProductSpecifications": MessageLookupByLibrary.simpleMessage(
      "Caractéristiques du produit",
    ),
    "pharmacyInvStockLeft": m53,
    "pharmacyInvUnitBottle": MessageLookupByLibrary.simpleMessage("Flacon"),
    "pharmacyInvUnitBox": MessageLookupByLibrary.simpleMessage("Boîte"),
    "pharmacyInvUnitPiece": MessageLookupByLibrary.simpleMessage("Pièce"),
    "pharmacyInvUnitStrip": MessageLookupByLibrary.simpleMessage("Plaquette"),
    "pharmacyMsgAcceptFailed": MessageLookupByLibrary.simpleMessage(
      "Impossible d\'accepter la commande",
    ),
    "pharmacyMsgCancelOrderFailed": MessageLookupByLibrary.simpleMessage(
      "Impossible d\'annuler la commande",
    ),
    "pharmacyMsgCancelPrescriptionFailed": MessageLookupByLibrary.simpleMessage(
      "Impossible d\'annuler l\'ordonnance",
    ),
    "pharmacyMsgOrderAccepted": MessageLookupByLibrary.simpleMessage(
      "Commande acceptée",
    ),
    "pharmacyMsgOrderCancelled": MessageLookupByLibrary.simpleMessage(
      "Commande annulée",
    ),
    "pharmacyMsgPrepareFailed": MessageLookupByLibrary.simpleMessage(
      "Impossible de commencer la préparation",
    ),
    "pharmacyMsgPreparing": MessageLookupByLibrary.simpleMessage(
      "Préparation de la commande commencée",
    ),
    "pharmacyMsgPrescriptionCancelled": MessageLookupByLibrary.simpleMessage(
      "Ordonnance annulée",
    ),
    "pharmacyMsgQuoteFailed": MessageLookupByLibrary.simpleMessage(
      "Impossible d\'envoyer le devis",
    ),
    "pharmacyMsgQuoteSent": MessageLookupByLibrary.simpleMessage(
      "Devis envoyé",
    ),
    "pharmacyMsgReady": MessageLookupByLibrary.simpleMessage(
      "Commande marquée comme prête",
    ),
    "pharmacyMsgReadyFailed": MessageLookupByLibrary.simpleMessage(
      "Impossible de marquer la commande comme prête",
    ),
    "pharmacyMsgRejectFailed": MessageLookupByLibrary.simpleMessage(
      "Impossible de refuser l\'ordonnance",
    ),
    "pharmacyMsgRejected": MessageLookupByLibrary.simpleMessage(
      "Ordonnance refusée",
    ),
    "pharmacyMsgReviewFailed": MessageLookupByLibrary.simpleMessage(
      "Impossible de lancer l\'examen",
    ),
    "pharmacyMsgReviewed": MessageLookupByLibrary.simpleMessage(
      "Ordonnance marquée comme examinée",
    ),
    "pharmacyMsgReviewedFailed": MessageLookupByLibrary.simpleMessage(
      "Impossible de marquer l\'ordonnance comme examinée",
    ),
    "pharmacyMsgUnderReview": MessageLookupByLibrary.simpleMessage(
      "Ordonnance mise en cours d\'examen",
    ),
    "pharmacyOtcBadgeAccepted": MessageLookupByLibrary.simpleMessage(
      "ACCEPTÉE",
    ),
    "pharmacyOtcBadgeCancelled": MessageLookupByLibrary.simpleMessage(
      "ANNULÉE",
    ),
    "pharmacyOtcBadgeDelivered": MessageLookupByLibrary.simpleMessage("LIVRÉE"),
    "pharmacyOtcBadgeNew": MessageLookupByLibrary.simpleMessage("NOUVELLE"),
    "pharmacyOtcBadgePreparing": MessageLookupByLibrary.simpleMessage(
      "EN PRÉPARATION",
    ),
    "pharmacyOtcBadgeReady": MessageLookupByLibrary.simpleMessage("PRÊTE"),
    "pharmacyOtcConfirmReject": MessageLookupByLibrary.simpleMessage(
      "Confirmer le refus",
    ),
    "pharmacyOtcCustomerHeader": MessageLookupByLibrary.simpleMessage("CLIENT"),
    "pharmacyOtcDeliveryAddressTitle": MessageLookupByLibrary.simpleMessage(
      "Adresse de livraison",
    ),
    "pharmacyOtcDeliveryTypeHeader": MessageLookupByLibrary.simpleMessage(
      "TYPE DE LIVRAISON",
    ),
    "pharmacyOtcInvalidPrescription": MessageLookupByLibrary.simpleMessage(
      "Ordonnance invalide ou illisible",
    ),
    "pharmacyOtcNearCustomerLocation": MessageLookupByLibrary.simpleMessage(
      "Près de la position du client",
    ),
    "pharmacyOtcOrderDelivered": MessageLookupByLibrary.simpleMessage(
      "Commande livrée",
    ),
    "pharmacyOtcOrderReceived": MessageLookupByLibrary.simpleMessage(
      "Commande reçue",
    ),
    "pharmacyOtcOther": MessageLookupByLibrary.simpleMessage("Autre"),
    "pharmacyOtcOtherReason": MessageLookupByLibrary.simpleMessage(
      "Autre motif",
    ),
    "pharmacyOtcPartnerAssigned": MessageLookupByLibrary.simpleMessage(
      "Livreur assigné",
    ),
    "pharmacyOtcPickedUpByCustomer": MessageLookupByLibrary.simpleMessage(
      "Retirée par le client",
    ),
    "pharmacyOtcPickedUpByRider": MessageLookupByLibrary.simpleMessage(
      "Récupérée par le livreur",
    ),
    "pharmacyOtcPreparingMedicines": MessageLookupByLibrary.simpleMessage(
      "Préparation des médicaments",
    ),
    "pharmacyOtcReadyForDispatch": MessageLookupByLibrary.simpleMessage(
      "Prête à expédier",
    ),
    "pharmacyOtcReadyForPickup": MessageLookupByLibrary.simpleMessage(
      "Prête à retirer",
    ),
    "pharmacyOtcReasonTitle": MessageLookupByLibrary.simpleMessage("Motif"),
    "pharmacyOtcRejectHint": MessageLookupByLibrary.simpleMessage(
      "Veuillez choisir un motif. Le client sera informé en conséquence",
    ),
    "pharmacyOtcRejectOrder": MessageLookupByLibrary.simpleMessage(
      "Refuser la commande",
    ),
    "pharmacyOtcRequestIdHeader": MessageLookupByLibrary.simpleMessage(
      "N° DE DEMANDE",
    ),
    "pharmacyOtcTemporaryStoreClosure": MessageLookupByLibrary.simpleMessage(
      "Fermeture temporaire de la pharmacie",
    ),
    "pharmacyOtcTotalPaid": MessageLookupByLibrary.simpleMessage("Total payé"),
    "pharmacyProfileTitle": MessageLookupByLibrary.simpleMessage(
      "Profil de la pharmacie",
    ),
    "phoneNumber": MessageLookupByLibrary.simpleMessage("Numéro de téléphone"),
    "photoCheckTitle": MessageLookupByLibrary.simpleMessage(
      "Vérifiez votre photo",
    ),
    "photoChooseAnother": MessageLookupByLibrary.simpleMessage(
      "Choisir une autre photo",
    ),
    "photoEnhanceAsIs": MessageLookupByLibrary.simpleMessage(
      "Utiliser telle quelle",
    ),
    "photoEnhanceAsIsHint": MessageLookupByLibrary.simpleMessage(
      "Aucune modification",
    ),
    "photoEnhanceContinue": MessageLookupByLibrary.simpleMessage("Continuer"),
    "photoEnhanceKeep": MessageLookupByLibrary.simpleMessage(
      "Garder mon arrière-plan",
    ),
    "photoEnhanceKeepHint": MessageLookupByLibrary.simpleMessage(
      "Améliore la lumière, les couleurs et la netteté",
    ),
    "photoEnhanceRemove": MessageLookupByLibrary.simpleMessage(
      "Supprimer l\'arrière-plan",
    ),
    "photoEnhanceRemoveHint": MessageLookupByLibrary.simpleMessage(
      "Produit sur un fond blanc uni",
    ),
    "photoEnhanceTitle": MessageLookupByLibrary.simpleMessage(
      "Améliorer cette photo",
    ),
    "photoIssueBlurry": MessageLookupByLibrary.simpleMessage(
      "Elle semble floue. Tenez le téléphone stable et touchez l\'écran pour faire la mise au point.",
    ),
    "photoIssueBright": MessageLookupByLibrary.simpleMessage(
      "Elle est surexposée. Évitez le soleil direct et le flash.",
    ),
    "photoIssueDark": MessageLookupByLibrary.simpleMessage(
      "Elle est trop sombre. Prenez-la près d\'une fenêtre ou avec une bonne lumière.",
    ),
    "photoIssueLowRes": m54,
    "photoUseAnyway": MessageLookupByLibrary.simpleMessage(
      "Utiliser quand même",
    ),
    "pickWhatYouWantAndFillYourBasket": MessageLookupByLibrary.simpleMessage(
      "Choisissez ce que vous voulez et remplissez votre panier !",
    ),
    "pickYourFavouritesAndStartYourFeast": MessageLookupByLibrary.simpleMessage(
      "Choisissez vos favoris et commencez votre festin !",
    ),
    "pickedUp": MessageLookupByLibrary.simpleMessage("RÉCUPÉRÉ"),
    "placeOrder": MessageLookupByLibrary.simpleMessage("Passer la commande"),
    "pleaseAddYourItemsToCart": MessageLookupByLibrary.simpleMessage(
      "Veuillez ajouter des articles au panier",
    ),
    "pleaseChooseLocation": MessageLookupByLibrary.simpleMessage(
      "Veuillez choisir un emplacement",
    ),
    "pleaseEnterCouponCode": MessageLookupByLibrary.simpleMessage(
      "Veuillez entrer le code du coupon",
    ),
    "pleaseEnterNameOfLengthAtleast3": MessageLookupByLibrary.simpleMessage(
      "Veuillez entrer un nom d’au moins 3 caractères",
    ),
    "pleaseEnterOtp": MessageLookupByLibrary.simpleMessage(
      "Veuillez entrer le code OTP",
    ),
    "pleaseEnterTheVerificationCodeSentTo":
        MessageLookupByLibrary.simpleMessage(
          "Veuillez saisir le code de vérification envoyé à",
        ),
    "pleaseEnterValidOtp": MessageLookupByLibrary.simpleMessage(
      "Veuillez entrer un OTP valide",
    ),
    "pleaseEnterYourMobileNumber": MessageLookupByLibrary.simpleMessage(
      "Veuillez entrer votre numéro de mobile",
    ),
    "pleaseEnterYourName": MessageLookupByLibrary.simpleMessage(
      "Veuillez entrer votre nom",
    ),
    "pleaseEnterYourQuantity": MessageLookupByLibrary.simpleMessage(
      "Veuillez entrer la quantité",
    ),
    "pleaseLeaveThePackageAtTheFrontDoorAndRing":
        MessageLookupByLibrary.simpleMessage(
          "Veuillez laisser le colis à la porte d\'entrée et sonner",
        ),
    "pleaseLogin": MessageLookupByLibrary.simpleMessage(
      "Veuillez vous connecter",
    ),
    "pleaseLoginToUseThisFeature": MessageLookupByLibrary.simpleMessage(
      "Veuillez vous connecter pour utiliser cette fonctionnalité",
    ),
    "pleaseSelectAnXlsxFileOnly": MessageLookupByLibrary.simpleMessage(
      "Veuillez sélectionner un fichier .xlsx uniquement",
    ),
    "pleaseSelectCouponType": MessageLookupByLibrary.simpleMessage(
      "Veuillez sélectionner le type de coupon",
    ),
    "pleaseSelectFromDateAndToDate": MessageLookupByLibrary.simpleMessage(
      "Veuillez sélectionner la date de début et la date de fin",
    ),
    "pleaseSigninToYourAccountAndStartTheAdventure":
        MessageLookupByLibrary.simpleMessage(
          "Veuillez vous connecter à votre compte et commencer l\'aventure",
        ),
    "points": MessageLookupByLibrary.simpleMessage("Points"),
    "pointsLabel": MessageLookupByLibrary.simpleMessage("POINTS"),
    "popularItems": MessageLookupByLibrary.simpleMessage("Articles populaires"),
    "positionTheBarcodeWithinTheFrame": MessageLookupByLibrary.simpleMessage(
      "Placez le code-barres dans le cadre",
    ),
    "postuploadEditing": MessageLookupByLibrary.simpleMessage(
      "Modification après téléchargement",
    ),
    "preOrders": MessageLookupByLibrary.simpleMessage("Précommandes"),
    "preorderBadge": MessageLookupByLibrary.simpleMessage("Précommande"),
    "preorderDueNow": MessageLookupByLibrary.simpleMessage(
      "À livrer maintenant",
    ),
    "preorderReminderBody": m55,
    "preorderReminderTitle": MessageLookupByLibrary.simpleMessage(
      "Précommande bientôt due",
    ),
    "preparationTime": MessageLookupByLibrary.simpleMessage(
      "TEMPS DE PRÉPARATION",
    ),
    "preparationTimeLabel": MessageLookupByLibrary.simpleMessage(
      "Temps de préparation",
    ),
    "preparationTimeMinutes": MessageLookupByLibrary.simpleMessage(
      "Temps de préparation (minutes)",
    ),
    "preparationTimeMinutesLabel": MessageLookupByLibrary.simpleMessage(
      "Temps de préparation (minutes)",
    ),
    "prepareOrder": MessageLookupByLibrary.simpleMessage(
      "Préparer la commande",
    ),
    "preparing": MessageLookupByLibrary.simpleMessage("En préparation"),
    "preparingFood": MessageLookupByLibrary.simpleMessage(
      "Préparation des repas",
    ),
    "preparingOrder": MessageLookupByLibrary.simpleMessage(
      "Préparation de la commande",
    ),
    "price": MessageLookupByLibrary.simpleMessage("Prix"),
    "priceLabel": MessageLookupByLibrary.simpleMessage("PRIX"),
    "pricingPerItem": MessageLookupByLibrary.simpleMessage("À l\'article"),
    "pricingPerKg": MessageLookupByLibrary.simpleMessage("Au kilo"),
    "pricingUnit": MessageLookupByLibrary.simpleMessage("Unité de prix"),
    "printFailed": MessageLookupByLibrary.simpleMessage(
      "Échec de l\'impression. Vérifiez que l\'imprimante est allumée et associée.",
    ),
    "printOrder": MessageLookupByLibrary.simpleMessage("Imprimer la commande"),
    "printTestPage": MessageLookupByLibrary.simpleMessage(
      "Imprimer une page de test",
    ),
    "printer": MessageLookupByLibrary.simpleMessage("Imprimante"),
    "printerTest": MessageLookupByLibrary.simpleMessage("Test d\'imprimante"),
    "printingAndroidOnly": MessageLookupByLibrary.simpleMessage(
      "L\'impression n\'est disponible que sur les appareils Android.",
    ),
    "privacyPolicy": MessageLookupByLibrary.simpleMessage(
      "Politique de confidentialité",
    ),
    "proceed": MessageLookupByLibrary.simpleMessage("Continuer"),
    "processingExpress": MessageLookupByLibrary.simpleMessage("Express"),
    "processingStandard24h": MessageLookupByLibrary.simpleMessage(
      "Standard (24 h)",
    ),
    "processingTime": MessageLookupByLibrary.simpleMessage(
      "Délai de traitement",
    ),
    "productHiddenForever": MessageLookupByLibrary.simpleMessage(
      "Masqué jusqu\'à ce que vous l\'affichiez",
    ),
    "productHiddenUntil": m56,
    "productOutOfStock": MessageLookupByLibrary.simpleMessage(
      "Produit en rupture de stock",
    ),
    "productVisible": MessageLookupByLibrary.simpleMessage(
      "Visible par les clients",
    ),
    "products": MessageLookupByLibrary.simpleMessage("Produits"),
    "profile": MessageLookupByLibrary.simpleMessage("Profil"),
    "profileNothingChanged": MessageLookupByLibrary.simpleMessage(
      "Aucune modification pour l\'instant.",
    ),
    "qty": MessageLookupByLibrary.simpleMessage("Qté"),
    "qtyLabel": m57,
    "quantity": MessageLookupByLibrary.simpleMessage("Quantité"),
    "quickEditAdvanced": MessageLookupByLibrary.simpleMessage(
      "Modification avancée (variantes, options, suppléments)",
    ),
    "quickEditAvailable": MessageLookupByLibrary.simpleMessage("Disponible"),
    "quickEditAvailableOff": MessageLookupByLibrary.simpleMessage(
      "Affiché en rupture de stock",
    ),
    "quickEditAvailableOn": MessageLookupByLibrary.simpleMessage(
      "Les clients peuvent commander cet article",
    ),
    "quickEditChangePhoto": MessageLookupByLibrary.simpleMessage(
      "Changer la photo",
    ),
    "quickEditName": MessageLookupByLibrary.simpleMessage(
      "Nom de l\'article (anglais)",
    ),
    "quickEditNameRequired": MessageLookupByLibrary.simpleMessage(
      "Saisissez le nom de l\'article.",
    ),
    "quickEditNewPhotoChosen": MessageLookupByLibrary.simpleMessage(
      "Nouvelle photo choisie",
    ),
    "quickEditOfferAbovePrice": MessageLookupByLibrary.simpleMessage(
      "Le prix remisé ne doit pas dépasser le prix.",
    ),
    "quickEditOfferPrice": MessageLookupByLibrary.simpleMessage("Prix remisé"),
    "quickEditOptional": MessageLookupByLibrary.simpleMessage("Facultatif"),
    "quickEditPrice": MessageLookupByLibrary.simpleMessage("Prix"),
    "quickEditPriceInvalid": MessageLookupByLibrary.simpleMessage(
      "Saisissez un prix valide (0 ou plus).",
    ),
    "quickEditSave": MessageLookupByLibrary.simpleMessage("Enregistrer"),
    "quickEditTitle": MessageLookupByLibrary.simpleMessage(
      "Modification rapide",
    ),
    "quickEditVariantPrices": MessageLookupByLibrary.simpleMessage(
      "Prix des variantes",
    ),
    "quoteAddMedicine": MessageLookupByLibrary.simpleMessage(
      "Ajouter un médicament",
    ),
    "quoteAddOneMedicine": MessageLookupByLibrary.simpleMessage(
      "Ajoutez au moins un médicament",
    ),
    "quoteAlternativesIfAccepted": MessageLookupByLibrary.simpleMessage(
      "Alternatives (si le client accepte)",
    ),
    "quoteAvailabilityTitle": MessageLookupByLibrary.simpleMessage(
      "Disponibilité en pharmacie",
    ),
    "quoteAvailable": MessageLookupByLibrary.simpleMessage("Disponible"),
    "quoteAvailableInStock": MessageLookupByLibrary.simpleMessage(
      "Disponible (en stock)",
    ),
    "quoteAvailableOf": m58,
    "quoteAvailableQty": MessageLookupByLibrary.simpleMessage(
      "Quantité disponible",
    ),
    "quoteCreateTitle": MessageLookupByLibrary.simpleMessage("Créer un devis"),
    "quoteCustomer": MessageLookupByLibrary.simpleMessage("Client"),
    "quoteDecisionAccepted": MessageLookupByLibrary.simpleMessage(
      "Accepté par le client",
    ),
    "quoteDecisionRejected": MessageLookupByLibrary.simpleMessage(
      "Refusé par le client",
    ),
    "quoteDecisionWaiting": MessageLookupByLibrary.simpleMessage(
      "En attente du client",
    ),
    "quoteDelete": MessageLookupByLibrary.simpleMessage("Supprimer"),
    "quoteDeleteBody": m59,
    "quoteDeleteTitle": MessageLookupByLibrary.simpleMessage(
      "Supprimer le médicament ?",
    ),
    "quoteExpired": MessageLookupByLibrary.simpleMessage("Expiré"),
    "quoteExpiresInHours": m60,
    "quoteExpiresInMinutes": m61,
    "quoteInStock": MessageLookupByLibrary.simpleMessage("En stock"),
    "quoteItemTotal": MessageLookupByLibrary.simpleMessage(
      "Total des articles",
    ),
    "quoteItemsTitle": MessageLookupByLibrary.simpleMessage(
      "Articles du devis",
    ),
    "quoteLeaveBody": MessageLookupByLibrary.simpleMessage(
      "Les médicaments ajoutés n\'ont pas été envoyés et seront perdus.",
    ),
    "quoteLeaveConfirm": MessageLookupByLibrary.simpleMessage("Quitter"),
    "quoteLeaveStay": MessageLookupByLibrary.simpleMessage("Continuer"),
    "quoteLeaveTitle": MessageLookupByLibrary.simpleMessage(
      "Quitter le devis ?",
    ),
    "quoteLimited": MessageLookupByLibrary.simpleMessage("Limité"),
    "quoteNoItems": MessageLookupByLibrary.simpleMessage(
      "Aucun article dans ce devis.",
    ),
    "quoteNotAvailable": MessageLookupByLibrary.simpleMessage("Indisponible"),
    "quoteNotAvailableOut": MessageLookupByLibrary.simpleMessage(
      "Indisponible (rupture de stock)",
    ),
    "quoteNotCarried": MessageLookupByLibrary.simpleMessage(
      "Absent de votre inventaire",
    ),
    "quoteNotCharged": MessageLookupByLibrary.simpleMessage("Non facturé"),
    "quoteOrderItems": m62,
    "quotePartialLimited": MessageLookupByLibrary.simpleMessage(
      "Partiellement disponible (limité)",
    ),
    "quotePartiallyAvailable": MessageLookupByLibrary.simpleMessage(
      "Partiellement disponible",
    ),
    "quotePendingAlternatives": m63,
    "quotePrescribedQty": MessageLookupByLibrary.simpleMessage(
      "Quantité prescrite",
    ),
    "quotePrescriptionMissing": MessageLookupByLibrary.simpleMessage(
      "L\'identifiant de l\'ordonnance est requis",
    ),
    "quoteQtyTimesPrice": m64,
    "quoteSaveAndNext": MessageLookupByLibrary.simpleMessage(
      "Enregistrer et ajouter un autre",
    ),
    "quoteSend": MessageLookupByLibrary.simpleMessage("Envoyer le devis"),
    "quoteSentBody": MessageLookupByLibrary.simpleMessage(
      "Le devis a été envoyé au client\npour vérification et validation",
    ),
    "quoteSentLabel": MessageLookupByLibrary.simpleMessage("Devis envoyé"),
    "quoteServerTotalNote": MessageLookupByLibrary.simpleMessage(
      "Le client paie les articles disponibles et les alternatives qu\'il accepte. Le montant final est calculé par le serveur.",
    ),
    "quoteStockLeft": m65,
    "quoteSuggestAlternative": MessageLookupByLibrary.simpleMessage(
      "Proposer un médicament alternatif",
    ),
    "quoteSuggestedAlternative": MessageLookupByLibrary.simpleMessage(
      "Alternative proposée",
    ),
    "quoteSummary": MessageLookupByLibrary.simpleMessage(
      "RÉCAPITULATIF DU DEVIS",
    ),
    "quoteTotal": MessageLookupByLibrary.simpleMessage("Total"),
    "quoteTotalAmount": MessageLookupByLibrary.simpleMessage("Montant total"),
    "quoteTypeMedicine": MessageLookupByLibrary.simpleMessage(
      "Saisissez le nom du médicament...",
    ),
    "quoteUnit": MessageLookupByLibrary.simpleMessage("Unité"),
    "quoteValidLabel": MessageLookupByLibrary.simpleMessage(
      "Validité du devis",
    ),
    "quoteValidityDays": m66,
    "quoteValidityOneDay": MessageLookupByLibrary.simpleMessage("1 jour"),
    "rateOrder": MessageLookupByLibrary.simpleMessage("Évaluer la commande"),
    "rateOrderedItems": MessageLookupByLibrary.simpleMessage(
      "Évaluer les articles commandés",
    ),
    "rateRestaurantReview": MessageLookupByLibrary.simpleMessage(
      "Évaluer l’avis du restaurant",
    ),
    "rateStoreReview": MessageLookupByLibrary.simpleMessage(
      "Évaluer l’avis du magasin",
    ),
    "rateYourDeliveryExperience": MessageLookupByLibrary.simpleMessage(
      "Évaluez votre expérience de livraison",
    ),
    "rateYourOrder": MessageLookupByLibrary.simpleMessage(
      "Évaluez votre commande",
    ),
    "ratingReviews": MessageLookupByLibrary.simpleMessage(
      "Évaluations et commentaires",
    ),
    "reachedRestaurant": MessageLookupByLibrary.simpleMessage(
      "ARRIVÉ AU RESTAURANT",
    ),
    "reachedRestaurantSub": MessageLookupByLibrary.simpleMessage(
      "Le livreur est arrivé au restaurant",
    ),
    "reachedRestaurantTitle": MessageLookupByLibrary.simpleMessage(
      "Arrivé au restaurant",
    ),
    "reachedStore": MessageLookupByLibrary.simpleMessage("ARRIVÉ AU MAGASIN"),
    "ready": MessageLookupByLibrary.simpleMessage("Prête"),
    "readyAtLabel": MessageLookupByLibrary.simpleMessage("PRÊTE LE"),
    "reasonColonLabel": m67,
    "reasonForLeave": MessageLookupByLibrary.simpleMessage("Motif du Congé"),
    "reasonLabel": MessageLookupByLibrary.simpleMessage("Raison"),
    "receivedPayouts": MessageLookupByLibrary.simpleMessage("Paiements reçus"),
    "redeemNow": MessageLookupByLibrary.simpleMessage("Échanger maintenant"),
    "redeemPointsLabel": MessageLookupByLibrary.simpleMessage(
      "POINTS DE RACHAT",
    ),
    "redeemableRewards": MessageLookupByLibrary.simpleMessage(
      "Récompenses échangeables",
    ),
    "redeemed": MessageLookupByLibrary.simpleMessage("Utilisé"),
    "redeemedAmount": MessageLookupByLibrary.simpleMessage("Montant utilisé"),
    "redeemedCustomers": MessageLookupByLibrary.simpleMessage(
      "CLIENTS AYANT RACHETÉ",
    ),
    "redeemedCustomersHeader": MessageLookupByLibrary.simpleMessage(
      "CLIENTS AYANT RACHETÉ",
    ),
    "redeemedPoints": MessageLookupByLibrary.simpleMessage("Points utilisés"),
    "redeemedStatus": MessageLookupByLibrary.simpleMessage("RACHETÉ"),
    "regDate": MessageLookupByLibrary.simpleMessage("Date d\'enreg."),
    "regNumber": MessageLookupByLibrary.simpleMessage("Numéro d\'enreg."),
    "registrationDetails": MessageLookupByLibrary.simpleMessage(
      "DÉTAILS DE L\'ENREGISTREMENT",
    ),
    "reject": MessageLookupByLibrary.simpleMessage("Refuser"),
    "rejectReasonOperationalIssue": MessageLookupByLibrary.simpleMessage(
      "Problème opérationnel temporaire",
    ),
    "rejectReasonRestaurantClosed": MessageLookupByLibrary.simpleMessage(
      "Restaurant temporairement fermé",
    ),
    "rejectReasonSlotFull": MessageLookupByLibrary.simpleMessage(
      "Le créneau est complet",
    ),
    "rejectReasonTechnicalIssue": MessageLookupByLibrary.simpleMessage(
      "Problème technique",
    ),
    "rejectReasonTimeUnavailable": MessageLookupByLibrary.simpleMessage(
      "Impossible d\'accepter à l\'heure choisie",
    ),
    "remove": MessageLookupByLibrary.simpleMessage("Supprimer"),
    "repeatedPhotoCheck": MessageLookupByLibrary.simpleMessage(
      "Vérifier les photos",
    ),
    "repeatedPhotoMessage": m68,
    "repeatedPhotoSaveAnyway": MessageLookupByLibrary.simpleMessage(
      "Enregistrer quand même",
    ),
    "repeatedPhotoTitle": MessageLookupByLibrary.simpleMessage(
      "Même photo utilisée deux fois ?",
    ),
    "replace": MessageLookupByLibrary.simpleMessage("Remplacer"),
    "replaceCartItem": MessageLookupByLibrary.simpleMessage(
      "Remplacer l’article du panier ?",
    ),
    "replyToSaimpex": MessageLookupByLibrary.simpleMessage(
      "Répondre à SAIMPEX…",
    ),
    "requestApproved": MessageLookupByLibrary.simpleMessage("Approuvée"),
    "requestNameAndReason": MessageLookupByLibrary.simpleMessage(
      "Saisissez un nom et une raison.",
    ),
    "requestNewCategory": MessageLookupByLibrary.simpleMessage(
      "Demander une catégorie",
    ),
    "requestNewServiceType": MessageLookupByLibrary.simpleMessage(
      "Demander un nouveau type",
    ),
    "requestPending": MessageLookupByLibrary.simpleMessage("En attente"),
    "requestReasonHint": MessageLookupByLibrary.simpleMessage(
      "Pourquoi en avez-vous besoin ?",
    ),
    "requestRejected": MessageLookupByLibrary.simpleMessage("Refusée"),
    "requestSentForReview": MessageLookupByLibrary.simpleMessage(
      "Envoyé. SAIMPEX va l\'examiner.",
    ),
    "requestTimedOut": MessageLookupByLibrary.simpleMessage(
      "La requête a expiré. Veuillez réessayer.",
    ),
    "resendCodeIn30Sec": MessageLookupByLibrary.simpleMessage(
      "Renvoyer le code dans 30 secondes",
    ),
    "resendOtp": MessageLookupByLibrary.simpleMessage("Renvoyer le code OTP"),
    "reset": MessageLookupByLibrary.simpleMessage("Réinitialiser"),
    "resetButton": MessageLookupByLibrary.simpleMessage("Réinitialiser"),
    "restaurant": MessageLookupByLibrary.simpleMessage("Restaurant"),
    "restaurantCommission": MessageLookupByLibrary.simpleMessage(
      "Pourcentage de commission du restaurant par commande",
    ),
    "restaurantDetails": MessageLookupByLibrary.simpleMessage(
      "DÉTAILS DU RESTAURANT",
    ),
    "restaurantManagement": MessageLookupByLibrary.simpleMessage(
      "Gestion de restaurant",
    ),
    "restaurantOne": MessageLookupByLibrary.simpleMessage("Restaurant 1"),
    "restaurantReports": MessageLookupByLibrary.simpleMessage(
      "Rapports du Restaurant",
    ),
    "restaurantStatus": MessageLookupByLibrary.simpleMessage(
      "Statut du restaurant",
    ),
    "retry": MessageLookupByLibrary.simpleMessage("Réessayer"),
    "revenue": MessageLookupByLibrary.simpleMessage("Revenu"),
    "revenueLabel": MessageLookupByLibrary.simpleMessage("Revenu"),
    "revenueReport": MessageLookupByLibrary.simpleMessage("Rapport de revenus"),
    "reviews": MessageLookupByLibrary.simpleMessage("Avis"),
    "rmCouponAddFailed": MessageLookupByLibrary.simpleMessage(
      "Impossible d\'ajouter le coupon",
    ),
    "rmCouponAdded": MessageLookupByLibrary.simpleMessage(
      "Coupon ajouté avec succès",
    ),
    "rmCouponDeleteFailed": MessageLookupByLibrary.simpleMessage(
      "Impossible de supprimer le coupon",
    ),
    "rmCouponDeleted": MessageLookupByLibrary.simpleMessage(
      "Coupon supprimé avec succès",
    ),
    "rmCouponUpdateFailed": MessageLookupByLibrary.simpleMessage(
      "Impossible de mettre à jour le coupon",
    ),
    "rmCouponUpdated": MessageLookupByLibrary.simpleMessage(
      "Coupon mis à jour avec succès",
    ),
    "rmEnterDescription": MessageLookupByLibrary.simpleMessage(
      "Veuillez saisir une description",
    ),
    "rmEnterMaxQuantity": MessageLookupByLibrary.simpleMessage(
      "Veuillez saisir la quantité maximale autorisée",
    ),
    "rmEnterSixDigitCode": MessageLookupByLibrary.simpleMessage(
      "Saisissez le code à 6 chiffres",
    ),
    "rmImageUploadFailed": MessageLookupByLibrary.simpleMessage(
      "Échec de l\'envoi de l\'image",
    ),
    "rmImageUploaded": MessageLookupByLibrary.simpleMessage(
      "Image ajoutée avec succès",
    ),
    "rmImportSuccess": MessageLookupByLibrary.simpleMessage(
      "Articles importés avec succès",
    ),
    "rmItemDeleteFailed": MessageLookupByLibrary.simpleMessage(
      "Impossible de supprimer l\'article",
    ),
    "rmItemDeleted": MessageLookupByLibrary.simpleMessage(
      "Article supprimé avec succès",
    ),
    "rmReviewsLoadFailed": MessageLookupByLibrary.simpleMessage(
      "Impossible de charger les notes et avis",
    ),
    "rmSelectVegType": MessageLookupByLibrary.simpleMessage(
      "Veuillez choisir végétarien ou non végétarien",
    ),
    "rmTemplateDownloadFailed": MessageLookupByLibrary.simpleMessage(
      "Impossible de télécharger le modèle",
    ),
    "rmTemplateSaved": m69,
    "rmUploadOneImage": MessageLookupByLibrary.simpleMessage(
      "Veuillez ajouter au moins une image",
    ),
    "rsAcceptWithin": MessageLookupByLibrary.simpleMessage("À accepter sous"),
    "rsAccountHolderName": MessageLookupByLibrary.simpleMessage(
      "Nom du titulaire du compte",
    ),
    "rsAddTimeSlot": MessageLookupByLibrary.simpleMessage("Ajouter un créneau"),
    "rsAddValidTimeSlot": MessageLookupByLibrary.simpleMessage(
      "Veuillez ajouter au moins un créneau valide.",
    ),
    "rsAdded": MessageLookupByLibrary.simpleMessage("Ajouts"),
    "rsAddedOn": m70,
    "rsAddressMin3": MessageLookupByLibrary.simpleMessage(
      "L\'adresse doit contenir au moins 3 caractères",
    ),
    "rsBasketOrder": MessageLookupByLibrary.simpleMessage("Commande panier"),
    "rsByUser": m71,
    "rsChooseFromGallery": MessageLookupByLibrary.simpleMessage(
      "Choisir dans la galerie",
    ),
    "rsClosedAllDay": MessageLookupByLibrary.simpleMessage(
      "Fermé toute la journée (jour de repos)",
    ),
    "rsCode": MessageLookupByLibrary.simpleMessage("Indicatif"),
    "rsConfirmDeleteDeliveryBoy": MessageLookupByLibrary.simpleMessage(
      "Voulez-vous vraiment supprimer ce livreur ?",
    ),
    "rsConfirmDeleteDeliveryBoyNamed": m72,
    "rsCountry": MessageLookupByLibrary.simpleMessage("Pays"),
    "rsDeleteDeliveryBoy": MessageLookupByLibrary.simpleMessage(
      "Supprimer le livreur",
    ),
    "rsDeliveryBoyAdded": MessageLookupByLibrary.simpleMessage(
      "Livreur ajouté avec succès",
    ),
    "rsDeliveryBoyDeleted": MessageLookupByLibrary.simpleMessage(
      "Livreur supprimé avec succès",
    ),
    "rsDeliveryBoyName": MessageLookupByLibrary.simpleMessage("Nom du livreur"),
    "rsDeliveryBoyUpdated": MessageLookupByLibrary.simpleMessage(
      "Livreur mis à jour avec succès",
    ),
    "rsDocuments": MessageLookupByLibrary.simpleMessage("Documents"),
    "rsEmailAddress": MessageLookupByLibrary.simpleMessage("Adresse e-mail"),
    "rsEmploymentBankInfo": MessageLookupByLibrary.simpleMessage(
      "Emploi et informations bancaires",
    ),
    "rsEnterAccountHolderName": MessageLookupByLibrary.simpleMessage(
      "Veuillez saisir le nom du titulaire du compte",
    ),
    "rsEnterAccountIbanHint": MessageLookupByLibrary.simpleMessage(
      "Saisir le numéro de compte / IBAN",
    ),
    "rsEnterAccountNumber": MessageLookupByLibrary.simpleMessage(
      "Veuillez saisir le numéro de compte",
    ),
    "rsEnterAddress": MessageLookupByLibrary.simpleMessage(
      "Veuillez saisir l\'adresse",
    ),
    "rsEnterAddressHint": MessageLookupByLibrary.simpleMessage(
      "Saisir l\'adresse",
    ),
    "rsEnterBankName": MessageLookupByLibrary.simpleMessage(
      "Veuillez saisir le nom de la banque",
    ),
    "rsEnterBankNameHint": MessageLookupByLibrary.simpleMessage(
      "Saisir le nom de la banque",
    ),
    "rsEnterCountry": MessageLookupByLibrary.simpleMessage(
      "Veuillez saisir le pays",
    ),
    "rsEnterCountryCode": MessageLookupByLibrary.simpleMessage(
      "Veuillez saisir l\'indicatif du pays",
    ),
    "rsEnterCountryHint": MessageLookupByLibrary.simpleMessage(
      "Saisir le pays",
    ),
    "rsEnterDeliveryBoyNameHint": MessageLookupByLibrary.simpleMessage(
      "Saisir le nom du livreur",
    ),
    "rsEnterEmail": MessageLookupByLibrary.simpleMessage(
      "Veuillez saisir l\'e-mail",
    ),
    "rsEnterEmailHint": MessageLookupByLibrary.simpleMessage(
      "Saisir l\'adresse e-mail",
    ),
    "rsEnterHolderHint": MessageLookupByLibrary.simpleMessage(
      "Saisir le nom du titulaire du compte",
    ),
    "rsEnterIfscSwift": MessageLookupByLibrary.simpleMessage(
      "Veuillez saisir le code IFSC / SWIFT",
    ),
    "rsEnterLicenseHint": MessageLookupByLibrary.simpleMessage(
      "Saisir le numéro de permis",
    ),
    "rsEnterMobile": MessageLookupByLibrary.simpleMessage(
      "Veuillez saisir le numéro de mobile",
    ),
    "rsEnterMobileHint": MessageLookupByLibrary.simpleMessage(
      "Saisir le numéro de mobile",
    ),
    "rsEnterMonthlySalary": MessageLookupByLibrary.simpleMessage(
      "Veuillez saisir le salaire mensuel",
    ),
    "rsEnterName": MessageLookupByLibrary.simpleMessage(
      "Veuillez saisir le nom",
    ),
    "rsEnterSalaryHint": MessageLookupByLibrary.simpleMessage(
      "Saisir le salaire mensuel",
    ),
    "rsEnterSwiftHint": MessageLookupByLibrary.simpleMessage(
      "Saisir le code SWIFT/BIC (8 ou 11 caractères)",
    ),
    "rsFailedAddDeliveryBoy": MessageLookupByLibrary.simpleMessage(
      "Échec de l\'ajout du livreur",
    ),
    "rsFailedDeleteDeliveryBoy": MessageLookupByLibrary.simpleMessage(
      "Échec de la suppression du livreur",
    ),
    "rsFailedUpdateDeliveryBoy": MessageLookupByLibrary.simpleMessage(
      "Échec de la mise à jour du livreur",
    ),
    "rsFemale": MessageLookupByLibrary.simpleMessage("Femme"),
    "rsGender": MessageLookupByLibrary.simpleMessage("Sexe"),
    "rsIdProof": MessageLookupByLibrary.simpleMessage("Pièce d\'identité"),
    "rsIfscSwiftCode": MessageLookupByLibrary.simpleMessage(
      "Code IFSC / SWIFT",
    ),
    "rsImport": MessageLookupByLibrary.simpleMessage("Importer"),
    "rsLicenseNumber": MessageLookupByLibrary.simpleMessage("Numéro de permis"),
    "rsLicenseNumberOptional": MessageLookupByLibrary.simpleMessage(
      "Numéro de permis (facultatif)",
    ),
    "rsMale": MessageLookupByLibrary.simpleMessage("Homme"),
    "rsMauritaniaMobile8Digits": MessageLookupByLibrary.simpleMessage(
      "Les numéros mauritaniens comportent exactement 8 chiffres",
    ),
    "rsMinAbbr": MessageLookupByLibrary.simpleMessage("min"),
    "rsMobileNumber": MessageLookupByLibrary.simpleMessage("Numéro de mobile"),
    "rsMonthlySalary": MessageLookupByLibrary.simpleMessage("Salaire mensuel"),
    "rsNameMin3": MessageLookupByLibrary.simpleMessage(
      "Le nom doit contenir au moins 3 caractères",
    ),
    "rsOpen24Hr": MessageLookupByLibrary.simpleMessage("Ouvert 24 h"),
    "rsPersonalInformation": MessageLookupByLibrary.simpleMessage(
      "Informations personnelles",
    ),
    "rsPrepTimeTitle": MessageLookupByLibrary.simpleMessage(
      "Temps de préparation",
    ),
    "rsPrintedSuccessfully": MessageLookupByLibrary.simpleMessage(
      "Impression réussie",
    ),
    "rsProfilePhoto": MessageLookupByLibrary.simpleMessage("Photo de profil"),
    "rsRemaining": MessageLookupByLibrary.simpleMessage("RESTANT"),
    "rsRemoved": MessageLookupByLibrary.simpleMessage("Retraits"),
    "rsSelectBothDates": MessageLookupByLibrary.simpleMessage(
      "Veuillez sélectionner les deux dates",
    ),
    "rsSelectGender": MessageLookupByLibrary.simpleMessage(
      "Veuillez sélectionner le sexe",
    ),
    "rsSelectGenderHint": MessageLookupByLibrary.simpleMessage(
      "Sélectionner le sexe",
    ),
    "rsSelectIdProof": MessageLookupByLibrary.simpleMessage(
      "Veuillez sélectionner une pièce d\'identité",
    ),
    "rsSelectProfileImage": MessageLookupByLibrary.simpleMessage(
      "Veuillez sélectionner une photo de profil",
    ),
    "rsStockId": m73,
    "rsUpdateDeliveryBoy": MessageLookupByLibrary.simpleMessage(
      "Modifier le livreur",
    ),
    "rsUploadLimitHint": MessageLookupByLibrary.simpleMessage(
      "PNG, JPG jusqu\'à 4 Mo",
    ),
    "rsViewStockHistory": MessageLookupByLibrary.simpleMessage(
      "Voir l\'historique du stock",
    ),
    "saimpex": MessageLookupByLibrary.simpleMessage("SAIMPEX"),
    "saimpexSupport": MessageLookupByLibrary.simpleMessage("Support SAIMPEX"),
    "salesPerformance": MessageLookupByLibrary.simpleMessage(
      "Ventes & performance",
    ),
    "salesPerformanceHeader": MessageLookupByLibrary.simpleMessage(
      "VENTES ET PERFORMANCE",
    ),
    "salesReport": MessageLookupByLibrary.simpleMessage("Rapport des ventes"),
    "saturday": MessageLookupByLibrary.simpleMessage("Samedi"),
    "save": MessageLookupByLibrary.simpleMessage("Enregistrer"),
    "saveChanges": MessageLookupByLibrary.simpleMessage("Enregistrer"),
    "saveCleaner": MessageLookupByLibrary.simpleMessage("Enregistrer l\'agent"),
    "scanBarcode": MessageLookupByLibrary.simpleMessage(
      "Scanner le code-barres",
    ),
    "scheduled": MessageLookupByLibrary.simpleMessage("PROGRAMMÉ"),
    "scheduledForTime": m74,
    "search": MessageLookupByLibrary.simpleMessage("Rechercher"),
    "searchAmountOrTransactionId": MessageLookupByLibrary.simpleMessage(
      "Rechercher le montant ou l\'ID de transaction",
    ),
    "searchByIdName": MessageLookupByLibrary.simpleMessage(
      "Recherche par ID, nom",
    ),
    "searchCategories": MessageLookupByLibrary.simpleMessage(
      "Rechercher des catégories",
    ),
    "searchCleaner": MessageLookupByLibrary.simpleMessage(
      "Rechercher un agent",
    ),
    "searchCoupon": MessageLookupByLibrary.simpleMessage(
      "Rechercher un coupon",
    ),
    "searchForAreaStreetName": MessageLookupByLibrary.simpleMessage(
      "Rechercher une zone ou un nom de rue.....",
    ),
    "searchForItems": MessageLookupByLibrary.simpleMessage(
      "Rechercher des articles",
    ),
    "searchName": MessageLookupByLibrary.simpleMessage("Rechercher le nom"),
    "searchNameOrMobileNumber": MessageLookupByLibrary.simpleMessage(
      "Rechercher un nom ou un numéro de portable",
    ),
    "seeAll": MessageLookupByLibrary.simpleMessage("Tout voir"),
    "select": MessageLookupByLibrary.simpleMessage("Sélectionner"),
    "selectAttributeHint": MessageLookupByLibrary.simpleMessage(
      "Sélectionner un attribut",
    ),
    "selectCategory": MessageLookupByLibrary.simpleMessage(
      "Sélectionner la catégorie",
    ),
    "selectCategoryHint": MessageLookupByLibrary.simpleMessage(
      "Sélectionner une catégorie",
    ),
    "selectDeliveryLocation": MessageLookupByLibrary.simpleMessage(
      "Sélectionnez l’adresse de livraison",
    ),
    "selectTagHint": MessageLookupByLibrary.simpleMessage(
      "Sélectionner une étiquette",
    ),
    "selectTypeHint": MessageLookupByLibrary.simpleMessage(
      "Sélectionner le type",
    ),
    "selectVendorType": MessageLookupByLibrary.simpleMessage("Choisir le type"),
    "selectYourLocation": MessageLookupByLibrary.simpleMessage(
      "Sélectionnez votre emplacement",
    ),
    "selfPickup": MessageLookupByLibrary.simpleMessage("Retrait sur place"),
    "send": MessageLookupByLibrary.simpleMessage("Envoyer"),
    "sendForApproval": MessageLookupByLibrary.simpleMessage(
      "Envoyer pour approbation",
    ),
    "sendingToPrinter": MessageLookupByLibrary.simpleMessage(
      "Envoi à l\'imprimante…",
    ),
    "serialNoLabel": MessageLookupByLibrary.simpleMessage("Numéro de série"),
    "serialNumber": MessageLookupByLibrary.simpleMessage("Numéro de série"),
    "serverDown": MessageLookupByLibrary.simpleMessage("Serveur indisponible"),
    "serviceAddOneItem": MessageLookupByLibrary.simpleMessage(
      "Ajoutez au moins un article",
    ),
    "serviceAddOneVehicleType": MessageLookupByLibrary.simpleMessage(
      "Ajoutez au moins un type de véhicule",
    ),
    "serviceChooseType": MessageLookupByLibrary.simpleMessage(
      "Choisissez un type de service",
    ),
    "serviceDeliveryCharge": MessageLookupByLibrary.simpleMessage(
      "Frais de service de livraison",
    ),
    "serviceEditOnWebPanel": MessageLookupByLibrary.simpleMessage(
      "Pour l\'instant, ajoutez et modifiez ces services sur le portail web vendeur SAIMPEX.",
    ),
    "serviceEnterPrice": MessageLookupByLibrary.simpleMessage(
      "Saisissez le prix au kilo",
    ),
    "serviceImage": MessageLookupByLibrary.simpleMessage("Image du service"),
    "serviceKindCarWash": MessageLookupByLibrary.simpleMessage("Lavage auto"),
    "serviceKindHomeCleaning": MessageLookupByLibrary.simpleMessage("Ménage"),
    "serviceKindLaundry": MessageLookupByLibrary.simpleMessage("Blanchisserie"),
    "serviceStepConfirm": MessageLookupByLibrary.simpleMessage("Confirmer"),
    "serviceStepConfirmBody": m75,
    "serviceStepFutureWarning": m76,
    "serviceTypeLabel": MessageLookupByLibrary.simpleMessage("Type de service"),
    "serviceTypeName": MessageLookupByLibrary.simpleMessage(
      "Nom du type de service",
    ),
    "settings": MessageLookupByLibrary.simpleMessage("Paramètres"),
    "shortDescription": MessageLookupByLibrary.simpleMessage(
      "Description courte",
    ),
    "showProductNow": MessageLookupByLibrary.simpleMessage("Afficher"),
    "slotAvailable": MessageLookupByLibrary.simpleMessage("Disponible"),
    "slotUnavailable": MessageLookupByLibrary.simpleMessage("Indisponible"),
    "somethingWentWrong": MessageLookupByLibrary.simpleMessage(
      "Une erreur s\'est produite. Réessayez.",
    ),
    "sorryWereDownForMaintenanceWellBeBackUpShortly":
        MessageLookupByLibrary.simpleMessage(
          "Désolé, nous sommes en maintenance. Nous serons de retour très bientôt",
        ),
    "sortBy": MessageLookupByLibrary.simpleMessage("Trier par"),
    "sortFilter": MessageLookupByLibrary.simpleMessage("Trier et filtrer"),
    "startDate": MessageLookupByLibrary.simpleMessage("Date de début"),
    "startTypingToSearch": MessageLookupByLibrary.simpleMessage(
      "Commencez à taper pour rechercher",
    ),
    "statistics": MessageLookupByLibrary.simpleMessage("Statistiques"),
    "status": MessageLookupByLibrary.simpleMessage("Statut"),
    "stockAddedSuccessfully": MessageLookupByLibrary.simpleMessage(
      "Stock ajouté avec succès",
    ),
    "stockEnterValidQuantity": MessageLookupByLibrary.simpleMessage(
      "Saisissez une quantité valide",
    ),
    "stockMovementType": MessageLookupByLibrary.simpleMessage("Type"),
    "stockOnlyAvailableToRemove": m77,
    "stockRemovedSuccessfully": MessageLookupByLibrary.simpleMessage(
      "Stock retiré avec succès",
    ),
    "storeCommission": MessageLookupByLibrary.simpleMessage(
      "Pourcentage de commission du magasin par commande",
    ),
    "storeDetails": MessageLookupByLibrary.simpleMessage("DÉTAILS DU MAGASIN"),
    "storeId": MessageLookupByLibrary.simpleMessage("ID du magasin"),
    "storeManagement": MessageLookupByLibrary.simpleMessage(
      "Gestion du magasin",
    ),
    "storeReports": MessageLookupByLibrary.simpleMessage("Rapports du magasin"),
    "storeStatus": MessageLookupByLibrary.simpleMessage("Statut du magasin"),
    "submit": MessageLookupByLibrary.simpleMessage("Soumettre"),
    "submitButton": MessageLookupByLibrary.simpleMessage("Soumettre"),
    "submitLeaveRequest": MessageLookupByLibrary.simpleMessage(
      "SOUMETTRE LA DEMANDE DE CONGÉ",
    ),
    "submitRating": MessageLookupByLibrary.simpleMessage(
      "Soumettre l’évaluation",
    ),
    "substitutionAccepted": MessageLookupByLibrary.simpleMessage(
      "Accepté par le client",
    ),
    "substitutionAddNotes": MessageLookupByLibrary.simpleMessage(
      "Ajouter une note",
    ),
    "substitutionAutoAccepted": MessageLookupByLibrary.simpleMessage(
      "Accepté automatiquement",
    ),
    "substitutionAvailableQuantity": MessageLookupByLibrary.simpleMessage(
      "Quantité disponible",
    ),
    "substitutionChangeQty": MessageLookupByLibrary.simpleMessage(
      "Modifier qté",
    ),
    "substitutionChangeQtyOnlyOne": MessageLookupByLibrary.simpleMessage(
      "Une seule unité commandée : la quantité ne peut pas être réduite. Utilisez plutôt « Retirer ».",
    ),
    "substitutionChangeQuantity": MessageLookupByLibrary.simpleMessage(
      "Modifier la quantité",
    ),
    "substitutionConfirmSelection": MessageLookupByLibrary.simpleMessage(
      "Confirmer la sélection",
    ),
    "substitutionEditItems": MessageLookupByLibrary.simpleMessage(
      "Modifier les articles",
    ),
    "substitutionInStock": m78,
    "substitutionInfo": m79,
    "substitutionItemRemoved": MessageLookupByLibrary.simpleMessage(
      "Article retiré",
    ),
    "substitutionOrdered": m80,
    "substitutionOrderedQuantity": MessageLookupByLibrary.simpleMessage(
      "Quantité commandée",
    ),
    "substitutionQuantityChanged": MessageLookupByLibrary.simpleMessage(
      "Quantité modifiée",
    ),
    "substitutionQuantityHint": m81,
    "substitutionRejected": MessageLookupByLibrary.simpleMessage(
      "Refusé par le client",
    ),
    "substitutionRemoveBody": m82,
    "substitutionRemoveItem": MessageLookupByLibrary.simpleMessage("Retirer"),
    "substitutionRemoveTitle": MessageLookupByLibrary.simpleMessage(
      "Retirer cet article ?",
    ),
    "substitutionRemovedNote": MessageLookupByLibrary.simpleMessage(
      "Cet article est retiré de la commande dès que le client confirme.",
    ),
    "substitutionSearchProducts": MessageLookupByLibrary.simpleMessage(
      "Rechercher dans vos produits...",
    ),
    "substitutionSent": MessageLookupByLibrary.simpleMessage(
      "Envoyé au client pour validation.",
    ),
    "substitutionSuggest": MessageLookupByLibrary.simpleMessage(
      "Proposer un substitut",
    ),
    "substitutionSuggestTitle": MessageLookupByLibrary.simpleMessage(
      "Proposer un substitut",
    ),
    "substitutionSuggested": MessageLookupByLibrary.simpleMessage(
      "Substitut proposé",
    ),
    "substitutionUpdateQuantity": MessageLookupByLibrary.simpleMessage(
      "Mettre à jour la quantité",
    ),
    "substitutionUpdated": m83,
    "substitutionUpdatedTotal": MessageLookupByLibrary.simpleMessage(
      "Nouveau total de l\'article :",
    ),
    "substitutionWaiting": MessageLookupByLibrary.simpleMessage(
      "En attente du client",
    ),
    "substitutionWaitingFor": m84,
    "substitutionWithdrawn": MessageLookupByLibrary.simpleMessage("Retiré"),
    "subtotal": MessageLookupByLibrary.simpleMessage("Sous-total"),
    "sunday": MessageLookupByLibrary.simpleMessage("Dimanche"),
    "supportMessages": MessageLookupByLibrary.simpleMessage(
      "Messages du support",
    ),
    "supportOrderCode": m85,
    "sushiPlatter": MessageLookupByLibrary.simpleMessage("Plateau de Sushi"),
    "swiftCode": MessageLookupByLibrary.simpleMessage("Code SWIFT"),
    "tags": MessageLookupByLibrary.simpleMessage("Tags"),
    "tagsLabel": MessageLookupByLibrary.simpleMessage("Étiquettes"),
    "tapToUploadImage": MessageLookupByLibrary.simpleMessage(
      "Touchez pour ajouter une image",
    ),
    "tax": MessageLookupByLibrary.simpleMessage("Taxe"),
    "templatePreview": MessageLookupByLibrary.simpleMessage("Aperçu du modèle"),
    "termsConditions": MessageLookupByLibrary.simpleMessage(
      "Termes et conditions",
    ),
    "testPageSent": MessageLookupByLibrary.simpleMessage(
      "Page de test envoyée à l\'imprimante",
    ),
    "theRestaurantPreparingYourFood": MessageLookupByLibrary.simpleMessage(
      "Le restaurant prépare votre commande",
    ),
    "thursday": MessageLookupByLibrary.simpleMessage("Jeudi"),
    "ticketSentToPrinter": MessageLookupByLibrary.simpleMessage(
      "Ticket envoyé à l\'imprimante",
    ),
    "tinNifNumber": MessageLookupByLibrary.simpleMessage("Numéro TIN/NIF"),
    "toDate": MessageLookupByLibrary.simpleMessage("Date de Fin"),
    "toPay": MessageLookupByLibrary.simpleMessage("À payer"),
    "today": MessageLookupByLibrary.simpleMessage("Aujourd’hui"),
    "todaysDeliveries": MessageLookupByLibrary.simpleMessage(
      "Livraisons du jour",
    ),
    "todaysOrders": MessageLookupByLibrary.simpleMessage("Commandes du jour"),
    "topSellingDishes": MessageLookupByLibrary.simpleMessage(
      "Plats les plus vendus",
    ),
    "totalAmount": MessageLookupByLibrary.simpleMessage("Montant total"),
    "totalBill": MessageLookupByLibrary.simpleMessage("Total de la facture"),
    "totalOrders": MessageLookupByLibrary.simpleMessage("Total des commandes"),
    "totalOrdersStat": MessageLookupByLibrary.simpleMessage(
      "Total des Commandes",
    ),
    "totalPayoutBalance": MessageLookupByLibrary.simpleMessage(
      "Solde total des paiements",
    ),
    "totalPayoutReceived": MessageLookupByLibrary.simpleMessage(
      "Total des paiements reçus",
    ),
    "totalProfit": MessageLookupByLibrary.simpleMessage("Bénéfice total"),
    "totalRatings": MessageLookupByLibrary.simpleMessage(
      "Nombre total d\'avis",
    ),
    "totalRevenue": MessageLookupByLibrary.simpleMessage("Revenu total"),
    "totalReviews": MessageLookupByLibrary.simpleMessage(
      "Nombre total de critiques",
    ),
    "totalReviewsStat": MessageLookupByLibrary.simpleMessage("Total des avis"),
    "totalSaleAmount": MessageLookupByLibrary.simpleMessage(
      "Montant total des ventes",
    ),
    "trackOrder": MessageLookupByLibrary.simpleMessage("Suivre la commande"),
    "trackYourOrder": MessageLookupByLibrary.simpleMessage(
      "Suivre votre commande",
    ),
    "tradeLicense": MessageLookupByLibrary.simpleMessage("Licence commerciale"),
    "tradeLicenseNo": MessageLookupByLibrary.simpleMessage(
      "Numéro de licence commerciale",
    ),
    "transactionHistory": MessageLookupByLibrary.simpleMessage(
      "Historique des transactions",
    ),
    "tryAgain": MessageLookupByLibrary.simpleMessage("Réessayer"),
    "trySearchingWithDifferentKeywords": MessageLookupByLibrary.simpleMessage(
      "Essayez de rechercher avec des mots-clés différents",
    ),
    "tuesday": MessageLookupByLibrary.simpleMessage("Mardi"),
    "typeAMessage": MessageLookupByLibrary.simpleMessage("Tapez un message…"),
    "typeYourReviewHere": MessageLookupByLibrary.simpleMessage(
      "Tapez votre avis ici",
    ),
    "unavailable": MessageLookupByLibrary.simpleMessage("Indisponible"),
    "unitBottle": MessageLookupByLibrary.simpleMessage("bouteille"),
    "unitBox": MessageLookupByLibrary.simpleMessage("boîte"),
    "unitCentilitre": MessageLookupByLibrary.simpleMessage("cl"),
    "unitDozen": MessageLookupByLibrary.simpleMessage("douzaine"),
    "unitGram": MessageLookupByLibrary.simpleMessage("g"),
    "unitKg": MessageLookupByLibrary.simpleMessage("kg"),
    "unitLitre": MessageLookupByLibrary.simpleMessage("L"),
    "unitMetre": MessageLookupByLibrary.simpleMessage("mètre"),
    "unitMillilitre": MessageLookupByLibrary.simpleMessage("ml"),
    "unitPack": MessageLookupByLibrary.simpleMessage("paquet"),
    "unitPiece": MessageLookupByLibrary.simpleMessage("pièce"),
    "unitSet": MessageLookupByLibrary.simpleMessage("lot"),
    "unknown": MessageLookupByLibrary.simpleMessage("Inconnu"),
    "unknownDriver": MessageLookupByLibrary.simpleMessage("Chauffeur inconnu"),
    "unknownVendor": MessageLookupByLibrary.simpleMessage("Vendeur inconnu"),
    "upcomingLeaves": MessageLookupByLibrary.simpleMessage("Congés à venir"),
    "upcomingPreordersCount": m86,
    "update": MessageLookupByLibrary.simpleMessage("Mettre à jour"),
    "updateCoupon": MessageLookupByLibrary.simpleMessage(
      "Mettre à jour le coupon",
    ),
    "updateCouponStatus": MessageLookupByLibrary.simpleMessage(
      "Mettre à jour le statut du coupon",
    ),
    "updateDetailsButton": MessageLookupByLibrary.simpleMessage(
      "Mettre à jour les détails",
    ),
    "updatedDate": MessageLookupByLibrary.simpleMessage("DATE DE MISE À JOUR"),
    "updatedOnLabel": MessageLookupByLibrary.simpleMessage("MIS À JOUR LE"),
    "uploadDrive": MessageLookupByLibrary.simpleMessage(
      "Télécharger depuis Drive",
    ),
    "uploadImage": MessageLookupByLibrary.simpleMessage("Charger une image"),
    "uploadImageHere": MessageLookupByLibrary.simpleMessage(
      "Téléverser l\'image ici",
    ),
    "uploadImageHint": MessageLookupByLibrary.simpleMessage(
      "Télécharger l\'image ici",
    ),
    "uploadImagesLabel": MessageLookupByLibrary.simpleMessage(
      "Envoyer des images",
    ),
    "upto": MessageLookupByLibrary.simpleMessage("Jusqu’à"),
    "username": MessageLookupByLibrary.simpleMessage("Nom d\'utilisateur"),
    "validUptoLabel": MessageLookupByLibrary.simpleMessage("VALABLE JUSQU\'À"),
    "vatGstNumber": MessageLookupByLibrary.simpleMessage("Numéro de TVA/GST"),
    "veg": MessageLookupByLibrary.simpleMessage("Végétarien"),
    "vegBurger": MessageLookupByLibrary.simpleMessage("Burger Végétarien"),
    "vehicleTypeHint": MessageLookupByLibrary.simpleMessage(
      "Type de véhicule, ex. Berline",
    ),
    "vendor": MessageLookupByLibrary.simpleMessage("Vendeur"),
    "vendorIdLabel": MessageLookupByLibrary.simpleMessage("ID"),
    "vendorType": MessageLookupByLibrary.simpleMessage("Type de vendeur"),
    "vendorTypeCarWash": MessageLookupByLibrary.simpleMessage("Lavage auto"),
    "vendorTypeGas": MessageLookupByLibrary.simpleMessage("Gaz"),
    "vendorTypeGrocery": MessageLookupByLibrary.simpleMessage("Épicerie"),
    "vendorTypeGroceryRestaurant": MessageLookupByLibrary.simpleMessage(
      "Épicerie / Restaurant",
    ),
    "vendorTypeHomeCleaning": MessageLookupByLibrary.simpleMessage(
      "Nettoyage à domicile",
    ),
    "vendorTypeLaundry": MessageLookupByLibrary.simpleMessage("Blanchisserie"),
    "vendorTypeLocalStore": MessageLookupByLibrary.simpleMessage(
      "Commerce de proximité",
    ),
    "vendorTypePharmacy": MessageLookupByLibrary.simpleMessage("Pharmacie"),
    "vendorTypeRestaurant": MessageLookupByLibrary.simpleMessage("Restaurant"),
    "vendorTypeUseWebPanel": MessageLookupByLibrary.simpleMessage(
      "Ce type de vendeur n\'est pas encore dans l\'application. Utilisez le portail web vendeur SAIMPEX.",
    ),
    "vendorTypeWater": MessageLookupByLibrary.simpleMessage("Eau"),
    "version": MessageLookupByLibrary.simpleMessage("Version"),
    "viewAll": MessageLookupByLibrary.simpleMessage("Voir tout"),
    "viewAllCoupons": MessageLookupByLibrary.simpleMessage(
      "Voir tous les coupons",
    ),
    "viewDetails": MessageLookupByLibrary.simpleMessage("Voir les détails"),
    "viewOrders": MessageLookupByLibrary.simpleMessage("Voir les commandes"),
    "viewPaymentProof": MessageLookupByLibrary.simpleMessage(
      "Voir la preuve de paiement",
    ),
    "viewReports": MessageLookupByLibrary.simpleMessage("Voir les rapports"),
    "waitingForDeliveryPartner": MessageLookupByLibrary.simpleMessage(
      "En attente d’un livreur",
    ),
    "walletPayment": MessageLookupByLibrary.simpleMessage(
      "Portefeuille SAIMPEX",
    ),
    "waterAcceptingOrders": MessageLookupByLibrary.simpleMessage(
      "Accepte les commandes",
    ),
    "waterAccountDeletedSuccessfully": MessageLookupByLibrary.simpleMessage(
      "Compte supprimé avec succès",
    ),
    "waterActive": MessageLookupByLibrary.simpleMessage("Actif"),
    "waterAddDeliveryBoy": MessageLookupByLibrary.simpleMessage(
      "Ajouter un livreur",
    ),
    "waterAddDistanceRange": MessageLookupByLibrary.simpleMessage(
      "Ajouter une tranche de distance",
    ),
    "waterAddMore": MessageLookupByLibrary.simpleMessage("Ajouter"),
    "waterAddProduct": MessageLookupByLibrary.simpleMessage(
      "Ajouter un produit",
    ),
    "waterAddedDeliveryBoysAppearHere": MessageLookupByLibrary.simpleMessage(
      "Les livreurs ajoutés apparaîtront ici",
    ),
    "waterAddedProductsWillAppearHere": MessageLookupByLibrary.simpleMessage(
      "Les produits ajoutés apparaîtront ici",
    ),
    "waterAfternoon": MessageLookupByLibrary.simpleMessage("Après-midi"),
    "waterAmountDue": MessageLookupByLibrary.simpleMessage("Montant dû"),
    "waterAvailableStock": MessageLookupByLibrary.simpleMessage(
      "Stock disponible",
    ),
    "waterBankDetails": MessageLookupByLibrary.simpleMessage(
      "Coordonnées bancaires",
    ),
    "waterBarcode": MessageLookupByLibrary.simpleMessage("Code-barres"),
    "waterBasicInformation": MessageLookupByLibrary.simpleMessage(
      "INFORMATIONS DE BASE",
    ),
    "waterBiWeekly": MessageLookupByLibrary.simpleMessage(
      "Toutes les 2 semaines",
    ),
    "waterBottleReturnSettings": MessageLookupByLibrary.simpleMessage(
      "RETOUR DES BOUTEILLES",
    ),
    "waterBottleSize": MessageLookupByLibrary.simpleMessage(
      "Taille de la bouteille",
    ),
    "waterBottles": MessageLookupByLibrary.simpleMessage("Bouteilles"),
    "waterBottlesCount": m87,
    "waterBottlesLeft": m88,
    "waterBrand": MessageLookupByLibrary.simpleMessage("Marque"),
    "waterBrandName": MessageLookupByLibrary.simpleMessage("Nom de la marque"),
    "waterBusiness": MessageLookupByLibrary.simpleMessage("Entreprise"),
    "waterBusinessSettings": MessageLookupByLibrary.simpleMessage(
      "Paramètres de l\'entreprise",
    ),
    "waterBusinessSettingsUpdated": MessageLookupByLibrary.simpleMessage(
      "Paramètres de l\'entreprise mis à jour",
    ),
    "waterCalendarAfternoon": MessageLookupByLibrary.simpleMessage(
      "Après-midi",
    ),
    "waterCalendarAll": MessageLookupByLibrary.simpleMessage("Tous"),
    "waterCalendarEvening": MessageLookupByLibrary.simpleMessage("Soir"),
    "waterCalendarMorning": MessageLookupByLibrary.simpleMessage("Matin"),
    "waterCalendarNotAvailable": MessageLookupByLibrary.simpleMessage(
      "Calendrier des livraisons pas encore disponible",
    ),
    "waterCalendarNotAvailableHint": MessageLookupByLibrary.simpleMessage(
      "Les livraisons d\'abonnement prévues s\'afficheront ici dès que cette fonction sera prête. La prochaine livraison de chaque abonnement est visible dans ses détails.",
    ),
    "waterCalendarPaused": MessageLookupByLibrary.simpleMessage("En pause"),
    "waterCalendarTotal": MessageLookupByLibrary.simpleMessage("Total"),
    "waterCallNow": MessageLookupByLibrary.simpleMessage("Appeler"),
    "waterCancelLeaveConfirm": MessageLookupByLibrary.simpleMessage(
      "Voulez-vous vraiment annuler ce congé ?",
    ),
    "waterCancelReason": m89,
    "waterCertificate": MessageLookupByLibrary.simpleMessage("Certificat"),
    "waterChatWithCustomer": MessageLookupByLibrary.simpleMessage(
      "Discuter avec le client",
    ),
    "waterClosed": MessageLookupByLibrary.simpleMessage("Fermé"),
    "waterConfirmDeleteItem": MessageLookupByLibrary.simpleMessage(
      "Voulez-vous vraiment supprimer cet article ?",
    ),
    "waterConfirmDeleteNamedItem": m90,
    "waterConfirmMarkAvailable": MessageLookupByLibrary.simpleMessage(
      "Voulez-vous vraiment marquer cet article comme disponible ?",
    ),
    "waterConfirmMarkOutOfStock": MessageLookupByLibrary.simpleMessage(
      "Voulez-vous vraiment marquer cet article en rupture de stock ?",
    ),
    "waterConfirmReject": MessageLookupByLibrary.simpleMessage(
      "Confirmer le refus",
    ),
    "waterCount": MessageLookupByLibrary.simpleMessage("Nombre"),
    "waterCreatedCouponsAppearHere": MessageLookupByLibrary.simpleMessage(
      "Les coupons créés apparaîtront ici",
    ),
    "waterCurrentStatus": MessageLookupByLibrary.simpleMessage("Statut actuel"),
    "waterCurrentlyPaused": MessageLookupByLibrary.simpleMessage(
      "Actuellement suspendu",
    ),
    "waterCustomer": MessageLookupByLibrary.simpleMessage("Client"),
    "waterCustomerHeader": MessageLookupByLibrary.simpleMessage("CLIENT"),
    "waterCustomerMessagesWillAppearHere": MessageLookupByLibrary.simpleMessage(
      "Les messages des clients apparaîtront ici",
    ),
    "waterCustomerRequestedPause": MessageLookupByLibrary.simpleMessage(
      "Suspension demandée par le client",
    ),
    "waterDaily": MessageLookupByLibrary.simpleMessage("Quotidien"),
    "waterDatePlaceholder": MessageLookupByLibrary.simpleMessage("jj-mm-aaaa"),
    "waterDelivered": MessageLookupByLibrary.simpleMessage("Livrée"),
    "waterDelivery": MessageLookupByLibrary.simpleMessage("Livraison"),
    "waterDeliveryAddressTitle": MessageLookupByLibrary.simpleMessage(
      "Adresse de livraison",
    ),
    "waterDeliveryFee": MessageLookupByLibrary.simpleMessage(
      "Frais de livraison",
    ),
    "waterDeliveryHistory": MessageLookupByLibrary.simpleMessage(
      "HISTORIQUE DES LIVRAISONS",
    ),
    "waterDeliveryPartnerAssigned": MessageLookupByLibrary.simpleMessage(
      "Livreur assigné",
    ),
    "waterDeliveryPartnerHeader": MessageLookupByLibrary.simpleMessage(
      "LIVREUR",
    ),
    "waterDeliveryTypeHeader": MessageLookupByLibrary.simpleMessage(
      "TYPE DE LIVRAISON",
    ),
    "waterDescription": MessageLookupByLibrary.simpleMessage("Description"),
    "waterDistanceRangeKm": m91,
    "waterEditDistanceRange": MessageLookupByLibrary.simpleMessage(
      "Modifier la tranche de distance",
    ),
    "waterEditPrice": MessageLookupByLibrary.simpleMessage("Modifier le prix"),
    "waterEditWorkingHour": MessageLookupByLibrary.simpleMessage(
      "Modifier l\'horaire",
    ),
    "waterEnd": MessageLookupByLibrary.simpleMessage("Fin"),
    "waterEndTime": MessageLookupByLibrary.simpleMessage("Heure de fin"),
    "waterEndTimeAfterStartTime": MessageLookupByLibrary.simpleMessage(
      "L\'heure de fin doit être après l\'heure de début",
    ),
    "waterEnterMinMaxDistance": MessageLookupByLibrary.simpleMessage(
      "Saisissez la distance minimale et maximale",
    ),
    "waterEnterPrice": MessageLookupByLibrary.simpleMessage(
      "Saisissez un prix",
    ),
    "waterEnterQuantity": MessageLookupByLibrary.simpleMessage(
      "Saisir la quantité",
    ),
    "waterEnterReason": MessageLookupByLibrary.simpleMessage(
      "Saisissez un motif",
    ),
    "waterErrorAcceptingOrder": m92,
    "waterErrorAcceptingSubscription": m93,
    "waterErrorAddingProduct": m94,
    "waterErrorCancellingOrder": m95,
    "waterErrorDeletingProduct": m96,
    "waterErrorMarkingOrderAsReady": m97,
    "waterErrorPausingSubscription": m98,
    "waterErrorPreparingOrder": m99,
    "waterErrorRejectingSubscription": m100,
    "waterErrorResumingSubscription": m101,
    "waterErrorUpdatingItemStatus": m102,
    "waterErrorUpdatingPrice": m103,
    "waterErrorUpdatingStock": m104,
    "waterEstValue": MessageLookupByLibrary.simpleMessage("Valeur est."),
    "waterEstimatedDeliveryFee": MessageLookupByLibrary.simpleMessage(
      "Frais de livraison estimés",
    ),
    "waterEvening": MessageLookupByLibrary.simpleMessage("Soir"),
    "waterEveryNDays": m105,
    "waterExpressDelivery": MessageLookupByLibrary.simpleMessage(
      "Livraison express",
    ),
    "waterFailedToAcceptOrder": MessageLookupByLibrary.simpleMessage(
      "Impossible d\'accepter la commande",
    ),
    "waterFailedToAcceptSubscription": MessageLookupByLibrary.simpleMessage(
      "Impossible d\'accepter l\'abonnement",
    ),
    "waterFailedToAddProduct": MessageLookupByLibrary.simpleMessage(
      "Échec de l\'ajout du produit",
    ),
    "waterFailedToCancelLeave": MessageLookupByLibrary.simpleMessage(
      "Échec de l\'annulation du congé",
    ),
    "waterFailedToCancelOrder": MessageLookupByLibrary.simpleMessage(
      "Impossible d\'annuler la commande",
    ),
    "waterFailedToDeleteAccount": MessageLookupByLibrary.simpleMessage(
      "Échec de la suppression du compte",
    ),
    "waterFailedToDeleteProduct": MessageLookupByLibrary.simpleMessage(
      "Échec de la suppression du produit",
    ),
    "waterFailedToLoadImage": MessageLookupByLibrary.simpleMessage(
      "Impossible de charger l\'image",
    ),
    "waterFailedToMarkLeave": MessageLookupByLibrary.simpleMessage(
      "Échec de l\'enregistrement du congé",
    ),
    "waterFailedToMarkOrderAsReady": MessageLookupByLibrary.simpleMessage(
      "Impossible de marquer la commande comme prête",
    ),
    "waterFailedToMarkPickedUp": MessageLookupByLibrary.simpleMessage(
      "Impossible de marquer la commande comme retirée",
    ),
    "waterFailedToPauseSubscription": MessageLookupByLibrary.simpleMessage(
      "Impossible de suspendre l\'abonnement",
    ),
    "waterFailedToPrepareOrder": MessageLookupByLibrary.simpleMessage(
      "Impossible de préparer la commande",
    ),
    "waterFailedToRejectSubscription": MessageLookupByLibrary.simpleMessage(
      "Impossible de refuser l\'abonnement",
    ),
    "waterFailedToResumeSubscription": MessageLookupByLibrary.simpleMessage(
      "Impossible de reprendre l\'abonnement",
    ),
    "waterFailedToUpdateBusinessSettings": MessageLookupByLibrary.simpleMessage(
      "Échec de la mise à jour des paramètres",
    ),
    "waterFailedToUpdateItemStatus": MessageLookupByLibrary.simpleMessage(
      "Échec de la mise à jour du statut de l\'article",
    ),
    "waterFailedToUpdatePrice": MessageLookupByLibrary.simpleMessage(
      "Échec de la mise à jour du prix",
    ),
    "waterFailedToUpdateStock": MessageLookupByLibrary.simpleMessage(
      "Échec de la mise à jour du stock",
    ),
    "waterFailedToUpdateWorkingHours": MessageLookupByLibrary.simpleMessage(
      "Échec de la mise à jour des horaires",
    ),
    "waterFillInEveryField": MessageLookupByLibrary.simpleMessage(
      "Veuillez remplir tous les champs",
    ),
    "waterFilterAllCount": m106,
    "waterFilterByCategory": MessageLookupByLibrary.simpleMessage(
      "Filtrer par catégorie",
    ),
    "waterFilterInStockCount": m107,
    "waterFilterLowStockCount": m108,
    "waterFlat": MessageLookupByLibrary.simpleMessage("Montant fixe"),
    "waterFrequency": MessageLookupByLibrary.simpleMessage("Fréquence"),
    "waterIdLabel": m109,
    "waterImage": MessageLookupByLibrary.simpleMessage("Image"),
    "waterImageFormatHint": MessageLookupByLibrary.simpleMessage(
      "PNG, JPG jusqu\'à 5 Mo",
    ),
    "waterImagesSelected": m110,
    "waterInProgress": MessageLookupByLibrary.simpleMessage("En cours"),
    "waterInStock": MessageLookupByLibrary.simpleMessage("En stock"),
    "waterInventory": MessageLookupByLibrary.simpleMessage("Inventaire"),
    "waterInventoryControl": MessageLookupByLibrary.simpleMessage(
      "GESTION DU STOCK",
    ),
    "waterItem": MessageLookupByLibrary.simpleMessage("Article d\'eau"),
    "waterItemMarkedAvailable": MessageLookupByLibrary.simpleMessage(
      "Article marqué comme disponible",
    ),
    "waterItemMarkedOutOfStock": MessageLookupByLibrary.simpleMessage(
      "Article marqué en rupture de stock",
    ),
    "waterLastSold": m111,
    "waterLeaveCancelledSuccessfully": MessageLookupByLibrary.simpleMessage(
      "Congé annulé avec succès",
    ),
    "waterLeaveManagement": MessageLookupByLibrary.simpleMessage(
      "Gestion des congés",
    ),
    "waterLeaveMarkedSuccessfully": MessageLookupByLibrary.simpleMessage(
      "Congé enregistré avec succès",
    ),
    "waterLogoutFailed": MessageLookupByLibrary.simpleMessage(
      "Échec de la déconnexion.",
    ),
    "waterLowStock": MessageLookupByLibrary.simpleMessage("Stock faible"),
    "waterLowStockAlert": MessageLookupByLibrary.simpleMessage(
      "Alerte stock faible",
    ),
    "waterMarkAsPickedUp": MessageLookupByLibrary.simpleMessage(
      "Marquer comme retirée",
    ),
    "waterMarkAvailable": MessageLookupByLibrary.simpleMessage(
      "Marquer disponible",
    ),
    "waterMarkLeaveConfirm": MessageLookupByLibrary.simpleMessage(
      "Voulez-vous vraiment marquer un congé pour les dates sélectionnées ?",
    ),
    "waterMarkOutOfStock": MessageLookupByLibrary.simpleMessage(
      "Marquer en rupture",
    ),
    "waterMarkStoreBusy": MessageLookupByLibrary.simpleMessage(
      "Marquer le magasin occupé",
    ),
    "waterMarkedLeavesAppearHere": MessageLookupByLibrary.simpleMessage(
      "Les congés enregistrés apparaîtront ici",
    ),
    "waterMaxGreaterThanMin": MessageLookupByLibrary.simpleMessage(
      "Le maximum doit être supérieur au minimum",
    ),
    "waterMaximumDistance": MessageLookupByLibrary.simpleMessage(
      "Distance maximale",
    ),
    "waterMessages": MessageLookupByLibrary.simpleMessage("Messages"),
    "waterMinimumDistance": MessageLookupByLibrary.simpleMessage(
      "Distance minimale",
    ),
    "waterMonth": MessageLookupByLibrary.simpleMessage("Mois"),
    "waterMonthly": MessageLookupByLibrary.simpleMessage("Mensuel"),
    "waterMore": MessageLookupByLibrary.simpleMessage("Plus"),
    "waterMoreProducts": m112,
    "waterMorning": MessageLookupByLibrary.simpleMessage("Matin"),
    "waterNewBadge": MessageLookupByLibrary.simpleMessage("NOUVEAU"),
    "waterNewOrders": MessageLookupByLibrary.simpleMessage(
      "Nouvelles commandes",
    ),
    "waterNextDelivery": MessageLookupByLibrary.simpleMessage(
      "Prochaine livraison",
    ),
    "waterNoContactDetails": MessageLookupByLibrary.simpleMessage(
      "Aucune coordonnée disponible",
    ),
    "waterNoDeliveriesThisDay": MessageLookupByLibrary.simpleMessage(
      "Aucune livraison ce jour-là.",
    ),
    "waterNoDeliveriesYet": MessageLookupByLibrary.simpleMessage(
      "Aucune livraison pour l\'instant.",
    ),
    "waterNoLeavesFound": MessageLookupByLibrary.simpleMessage(
      "Aucun congé trouvé",
    ),
    "waterNoOrdersHere": MessageLookupByLibrary.simpleMessage(
      "Aucune commande ici",
    ),
    "waterNoPayoutsFound": MessageLookupByLibrary.simpleMessage(
      "Aucun paiement trouvé",
    ),
    "waterNoPrivacyPolicyAvailable": MessageLookupByLibrary.simpleMessage(
      "Aucune politique de confidentialité disponible",
    ),
    "waterNoProductsFound": MessageLookupByLibrary.simpleMessage(
      "Aucun produit trouvé",
    ),
    "waterNoStockHistoryFound": MessageLookupByLibrary.simpleMessage(
      "Aucun historique de stock",
    ),
    "waterNoStockRecordsYet": MessageLookupByLibrary.simpleMessage(
      "Aucun mouvement de stock enregistré pour cet article",
    ),
    "waterNoSubscriptionOrdersHere": MessageLookupByLibrary.simpleMessage(
      "Aucune commande d\'abonnement ici",
    ),
    "waterNoTermsAvailable": MessageLookupByLibrary.simpleMessage(
      "Aucune condition générale disponible",
    ),
    "waterNotAccepting": MessageLookupByLibrary.simpleMessage(
      "Commandes suspendues",
    ),
    "waterNotAvailable": MessageLookupByLibrary.simpleMessage("N/D"),
    "waterOfferPrice": MessageLookupByLibrary.simpleMessage("Prix promo"),
    "waterOffline": MessageLookupByLibrary.simpleMessage("Hors ligne"),
    "waterOneImageSelected": MessageLookupByLibrary.simpleMessage(
      "1 image sélectionnée",
    ),
    "waterOneTimeOrders": MessageLookupByLibrary.simpleMessage(
      "Commandes uniques",
    ),
    "waterOnline": MessageLookupByLibrary.simpleMessage("En ligne"),
    "waterOpen": MessageLookupByLibrary.simpleMessage("Ouvert"),
    "waterOpen24Hours": MessageLookupByLibrary.simpleMessage("Ouvert 24h/24"),
    "waterOrderCancelledSuccessfully": MessageLookupByLibrary.simpleMessage(
      "Commande annulée avec succès",
    ),
    "waterOrderDelivered": MessageLookupByLibrary.simpleMessage(
      "Commande livrée",
    ),
    "waterOrderItemsCount": m113,
    "waterOrderMarkedAsReady": MessageLookupByLibrary.simpleMessage(
      "Commande marquée comme prête",
    ),
    "waterOrderMovedToPreparing": MessageLookupByLibrary.simpleMessage(
      "Commande passée en préparation",
    ),
    "waterOrderPickedUp": MessageLookupByLibrary.simpleMessage(
      "Commande remise au client",
    ),
    "waterOrderReceived": MessageLookupByLibrary.simpleMessage(
      "Commande reçue",
    ),
    "waterOrdersAppearHere": MessageLookupByLibrary.simpleMessage(
      "Les commandes apparaîtront ici",
    ),
    "waterOther": MessageLookupByLibrary.simpleMessage("Autre"),
    "waterOtherReason": MessageLookupByLibrary.simpleMessage("Autre motif"),
    "waterOwnerIdentityProof": MessageLookupByLibrary.simpleMessage(
      "Pièce d\'identité du propriétaire",
    ),
    "waterPause": MessageLookupByLibrary.simpleMessage("Suspendre"),
    "waterPauseSubscription": MessageLookupByLibrary.simpleMessage(
      "Suspendre l\'abonnement",
    ),
    "waterPauseSubscriptionHint": MessageLookupByLibrary.simpleMessage(
      "Les prochaines livraisons seront suspendues. La commande en cours d\'aujourd\'hui n\'est pas concernée",
    ),
    "waterPaused": MessageLookupByLibrary.simpleMessage("En pause"),
    "waterPausedByLabel": MessageLookupByLibrary.simpleMessage(
      "SUSPENDU PAR :",
    ),
    "waterPausedOn": m114,
    "waterPausedOnLabel": MessageLookupByLibrary.simpleMessage("SUSPENDU LE :"),
    "waterPaymentDetails": MessageLookupByLibrary.simpleMessage(
      "Détails de paiement",
    ),
    "waterPaymentProof": MessageLookupByLibrary.simpleMessage(
      "Preuve de paiement",
    ),
    "waterPayoutAmount": MessageLookupByLibrary.simpleMessage(
      "Montant du paiement",
    ),
    "waterPayoutHistoryAppearHere": MessageLookupByLibrary.simpleMessage(
      "L\'historique des paiements apparaîtra ici",
    ),
    "waterPayoutOrdersAppearHere": MessageLookupByLibrary.simpleMessage(
      "Les commandes liées à ce paiement apparaîtront ici",
    ),
    "waterPickImagesFromGallery": MessageLookupByLibrary.simpleMessage(
      "Choisir une ou plusieurs images de la galerie",
    ),
    "waterPickedUpByCustomer": MessageLookupByLibrary.simpleMessage(
      "Retirée par le client",
    ),
    "waterPickedUpByRider": MessageLookupByLibrary.simpleMessage(
      "Récupérée par le livreur",
    ),
    "waterPlan": MessageLookupByLibrary.simpleMessage("Formule"),
    "waterPlanRangeStart": m115,
    "waterPlanRangeStartEnd": m116,
    "waterPlanSummary": MessageLookupByLibrary.simpleMessage(
      "RÉSUMÉ DE LA FORMULE",
    ),
    "waterPleaseEnterAvailableStock": MessageLookupByLibrary.simpleMessage(
      "Veuillez saisir le stock disponible",
    ),
    "waterPleaseEnterPrice": MessageLookupByLibrary.simpleMessage(
      "Veuillez saisir le prix",
    ),
    "waterPleaseEnterProductName": MessageLookupByLibrary.simpleMessage(
      "Veuillez saisir le nom du produit",
    ),
    "waterPleaseEnterSellingPrice": MessageLookupByLibrary.simpleMessage(
      "Veuillez saisir le prix de vente",
    ),
    "waterPleaseEnterValidPrice": MessageLookupByLibrary.simpleMessage(
      "Veuillez saisir un prix valide",
    ),
    "waterPleaseSelectProductImage": MessageLookupByLibrary.simpleMessage(
      "Veuillez sélectionner au moins une image du produit",
    ),
    "waterPriceExampleHint": MessageLookupByLibrary.simpleMessage("ex. 50"),
    "waterPriceUpdatedSuccessfully": MessageLookupByLibrary.simpleMessage(
      "Prix mis à jour avec succès",
    ),
    "waterPricing": MessageLookupByLibrary.simpleMessage("Tarification"),
    "waterPricingMru": MessageLookupByLibrary.simpleMessage("TARIFS (MRU)"),
    "waterPrivacySecurity": MessageLookupByLibrary.simpleMessage(
      "Confidentialité et sécurité",
    ),
    "waterProductAddedSuccessfully": MessageLookupByLibrary.simpleMessage(
      "Produit ajouté avec succès",
    ),
    "waterProductDeletedSuccessfully": MessageLookupByLibrary.simpleMessage(
      "Produit supprimé avec succès",
    ),
    "waterProductDescription": MessageLookupByLibrary.simpleMessage(
      "Description du produit",
    ),
    "waterProductDescriptionHint": MessageLookupByLibrary.simpleMessage(
      "Décrivez la source, le pH ou les bienfaits...",
    ),
    "waterProductDetails": MessageLookupByLibrary.simpleMessage(
      "Détails du produit",
    ),
    "waterProductImage": MessageLookupByLibrary.simpleMessage(
      "Image du produit",
    ),
    "waterProductNameEnglish": MessageLookupByLibrary.simpleMessage(
      "Nom du produit (anglais)",
    ),
    "waterProductNameHint": MessageLookupByLibrary.simpleMessage(
      "ex. Eau potable",
    ),
    "waterQuantityLabel": MessageLookupByLibrary.simpleMessage("QUANTITÉ : "),
    "waterRangeOverlaps": MessageLookupByLibrary.simpleMessage(
      "Cette tranche chevauche une tranche existante",
    ),
    "waterReadyForDispatch": MessageLookupByLibrary.simpleMessage(
      "Prête à expédier",
    ),
    "waterReadyForPickup": MessageLookupByLibrary.simpleMessage(
      "Prête à retirer",
    ),
    "waterReasonForPausing": MessageLookupByLibrary.simpleMessage(
      "Motif de la suspension",
    ),
    "waterReasonForRejecting": MessageLookupByLibrary.simpleMessage(
      "Motif du refus",
    ),
    "waterReasonLabel": MessageLookupByLibrary.simpleMessage("MOTIF :"),
    "waterRegistrationDetails": MessageLookupByLibrary.simpleMessage(
      "Détails d\'enregistrement",
    ),
    "waterRejectOrder": MessageLookupByLibrary.simpleMessage(
      "Refuser la commande",
    ),
    "waterRejectOrderHint": MessageLookupByLibrary.simpleMessage(
      "Veuillez choisir un motif. Le client sera informé en conséquence",
    ),
    "waterRemainingLabel": MessageLookupByLibrary.simpleMessage("RESTANT : "),
    "waterRequestId": MessageLookupByLibrary.simpleMessage("N° DE DEMANDE"),
    "waterResume": MessageLookupByLibrary.simpleMessage("Reprendre"),
    "waterResumeSubscription": MessageLookupByLibrary.simpleMessage(
      "Reprendre l\'abonnement",
    ),
    "waterResumeSubscriptionConfirm": MessageLookupByLibrary.simpleMessage(
      "Voulez-vous vraiment reprendre cet abonnement ?",
    ),
    "waterReturnableBottle": MessageLookupByLibrary.simpleMessage(
      "Bouteille consignée",
    ),
    "waterReturnableBottleHint": MessageLookupByLibrary.simpleMessage(
      "Activez cette option si les clients doivent rendre la bouteille vide après la livraison ou le retrait",
    ),
    "waterRevenueHeader": MessageLookupByLibrary.simpleMessage("REVENUS"),
    "waterRevenueSummary": MessageLookupByLibrary.simpleMessage(
      "Résumé des revenus",
    ),
    "waterReviewsCount": m117,
    "waterSalesPerformance": MessageLookupByLibrary.simpleMessage(
      "Performance des ventes",
    ),
    "waterSaveProduct": MessageLookupByLibrary.simpleMessage(
      "Enregistrer le produit",
    ),
    "waterScanOrEnterBarcode": MessageLookupByLibrary.simpleMessage(
      "Scanner ou saisir le code-barres",
    ),
    "waterScheduledDeliveries": m118,
    "waterSearchBySubscriptionIdName": MessageLookupByLibrary.simpleMessage(
      "Rechercher par ID d\'abonnement, nom",
    ),
    "waterSearchCustomerOrOrderHint": MessageLookupByLibrary.simpleMessage(
      "Rechercher un client ou n° de commande...",
    ),
    "waterSearchDeliveryBoy": MessageLookupByLibrary.simpleMessage(
      "Rechercher un livreur",
    ),
    "waterSearchProductsHint": MessageLookupByLibrary.simpleMessage(
      "Rechercher produits, ID",
    ),
    "waterSearchSubscription": MessageLookupByLibrary.simpleMessage(
      "Rechercher par ID d\'abonnement ou nom",
    ),
    "waterSelectFromAndToDates": MessageLookupByLibrary.simpleMessage(
      "Sélectionnez les dates de début et de fin",
    ),
    "waterSelectImageSource": MessageLookupByLibrary.simpleMessage(
      "Choisir la source de l\'image",
    ),
    "waterSelfPickup": MessageLookupByLibrary.simpleMessage(
      "Retrait sur place",
    ),
    "waterSellingPrice": MessageLookupByLibrary.simpleMessage("Prix de vente"),
    "waterSendMail": MessageLookupByLibrary.simpleMessage("Envoyer un e-mail"),
    "waterSize": MessageLookupByLibrary.simpleMessage("Taille"),
    "waterSomethingWentWrong": MessageLookupByLibrary.simpleMessage(
      "Une erreur s\'est produite. Veuillez réessayer.",
    ),
    "waterStart": MessageLookupByLibrary.simpleMessage("Début"),
    "waterStartTime": MessageLookupByLibrary.simpleMessage("Heure de début"),
    "waterStockAdded": MessageLookupByLibrary.simpleMessage("Stock ajouté"),
    "waterStockHistory": MessageLookupByLibrary.simpleMessage(
      "Historique du stock",
    ),
    "waterStockIdLabel": m119,
    "waterStockRemoved": MessageLookupByLibrary.simpleMessage("Stock retiré"),
    "waterStockUpdatedSuccessfully": MessageLookupByLibrary.simpleMessage(
      "Stock mis à jour avec succès",
    ),
    "waterStorage": MessageLookupByLibrary.simpleMessage("Stockage"),
    "waterStoreAvailability": MessageLookupByLibrary.simpleMessage(
      "Disponibilité du magasin",
    ),
    "waterStoreDetails": MessageLookupByLibrary.simpleMessage(
      "Détails du magasin",
    ),
    "waterStoreProfile": MessageLookupByLibrary.simpleMessage(
      "Profil du magasin",
    ),
    "waterStoreStatusOpen": MessageLookupByLibrary.simpleMessage(
      "Statut du magasin (ouvert)",
    ),
    "waterSubscriptionAcceptedSuccessfully":
        MessageLookupByLibrary.simpleMessage("Abonnement accepté avec succès"),
    "waterSubscriptionAmount": MessageLookupByLibrary.simpleMessage(
      "Montant de l\'abonnement",
    ),
    "waterSubscriptionCalendar": MessageLookupByLibrary.simpleMessage(
      "Calendrier des abonnements",
    ),
    "waterSubscriptionDetails": MessageLookupByLibrary.simpleMessage(
      "Détails de l\'abonnement",
    ),
    "waterSubscriptionOrders": MessageLookupByLibrary.simpleMessage(
      "Commandes d\'abonnement",
    ),
    "waterSubscriptionPausedSuccessfully": MessageLookupByLibrary.simpleMessage(
      "Abonnement suspendu avec succès",
    ),
    "waterSubscriptionRejectedSuccessfully":
        MessageLookupByLibrary.simpleMessage("Abonnement refusé avec succès"),
    "waterSubscriptionResumedSuccessfully":
        MessageLookupByLibrary.simpleMessage("Abonnement repris avec succès"),
    "waterSubscriptionSavings": MessageLookupByLibrary.simpleMessage(
      "Économies d\'abonnement",
    ),
    "waterSupportLegal": MessageLookupByLibrary.simpleMessage(
      "Assistance et mentions légales",
    ),
    "waterTakeAPhoto": MessageLookupByLibrary.simpleMessage(
      "Prendre une photo",
    ),
    "waterTapToUploadImage": MessageLookupByLibrary.simpleMessage(
      "Appuyez pour ajouter une image",
    ),
    "waterTemporaryStoreClosure": MessageLookupByLibrary.simpleMessage(
      "Fermeture temporaire du magasin",
    ),
    "waterTimeSlot": MessageLookupByLibrary.simpleMessage("Créneau"),
    "waterTinNifNumber": MessageLookupByLibrary.simpleMessage("Numéro NIF"),
    "waterToDateAfterFromDate": MessageLookupByLibrary.simpleMessage(
      "La date de fin doit être postérieure à la date de début",
    ),
    "waterTodayTimings": m120,
    "waterTomorrow": MessageLookupByLibrary.simpleMessage("Demain"),
    "waterTotalHeader": MessageLookupByLibrary.simpleMessage("TOTAL"),
    "waterTotalPaid": MessageLookupByLibrary.simpleMessage("Total payé"),
    "waterTotalSoldAllTime": MessageLookupByLibrary.simpleMessage(
      "Total vendu (depuis le début)",
    ),
    "waterTryAnotherStatusFilter": MessageLookupByLibrary.simpleMessage(
      "Essayez un autre filtre de statut ci-dessus",
    ),
    "waterUnitType": MessageLookupByLibrary.simpleMessage("Type d\'unité"),
    "waterUpcomingDeliveries": MessageLookupByLibrary.simpleMessage(
      "PROCHAINES LIVRAISONS",
    ),
    "waterUpdateStock": MessageLookupByLibrary.simpleMessage(
      "Modifier le stock",
    ),
    "waterValidUpto": MessageLookupByLibrary.simpleMessage("Valable jusqu\'au"),
    "waterVoiceMessage": MessageLookupByLibrary.simpleMessage("Message vocal"),
    "waterWaitingForDeliveryPartner": MessageLookupByLibrary.simpleMessage(
      "Prête : en attente d’un livreur",
    ),
    "waterWallet": MessageLookupByLibrary.simpleMessage("Portefeuille"),
    "waterWaterSupplyIssue": MessageLookupByLibrary.simpleMessage(
      "Problème d\'approvisionnement en eau",
    ),
    "waterWeek": MessageLookupByLibrary.simpleMessage("Semaine"),
    "waterWeekly": MessageLookupByLibrary.simpleMessage("Hebdomadaire"),
    "waterWeeklyPlanner": MessageLookupByLibrary.simpleMessage(
      "PLANNING HEBDOMADAIRE",
    ),
    "waterWeeklySchedule": MessageLookupByLibrary.simpleMessage(
      "Planning hebdomadaire",
    ),
    "waterWelcomeToShop": m121,
    "waterWorkingHoursUpdated": MessageLookupByLibrary.simpleMessage(
      "Horaires mis à jour avec succès",
    ),
    "waterYou": MessageLookupByLibrary.simpleMessage("Vous"),
    "wednesday": MessageLookupByLibrary.simpleMessage("Mercredi"),
    "welcomeTo": MessageLookupByLibrary.simpleMessage("Bienvenue chez"),
    "welcomeToSaimpexVendor": MessageLookupByLibrary.simpleMessage(
      "Bienvenue sur Saimpex Vendeur !",
    ),
    "wellBeBackSoon": MessageLookupByLibrary.simpleMessage(
      "Nous serons de retour bientôt",
    ),
    "weveSentAVerificationCodeToYourWhatsapp":
        MessageLookupByLibrary.simpleMessage(
          "Nous avons envoyé un code de vérification à votre WhatsApp",
        ),
    "wfAddDeliveryPartner": MessageLookupByLibrary.simpleMessage(
      "Ajouter un partenaire de livraison",
    ),
    "wfDeliveryPartners": MessageLookupByLibrary.simpleMessage(
      "Partenaires de livraison",
    ),
    "wfSearchDeliveryPartner": MessageLookupByLibrary.simpleMessage(
      "Rechercher un partenaire de livraison",
    ),
    "whatDoYouNeedToday": MessageLookupByLibrary.simpleMessage(
      "De quoi avez-vous besoin aujourd’hui ?",
    ),
    "whatsYourName": MessageLookupByLibrary.simpleMessage(
      "Quel est votre nom ?",
    ),
    "withThisCode": MessageLookupByLibrary.simpleMessage("% avec ce code"),
    "workHours": MessageLookupByLibrary.simpleMessage("Heures de travail"),
    "workingHours": MessageLookupByLibrary.simpleMessage("Heures de travail"),
    "yes": MessageLookupByLibrary.simpleMessage("Oui"),
    "yesLabel": MessageLookupByLibrary.simpleMessage("Oui"),
    "yesterday": MessageLookupByLibrary.simpleMessage("Hier"),
    "youAreLoggedOutSuccessfully": MessageLookupByLibrary.simpleMessage(
      "Vous vous êtes déconnecté avec succès",
    ),
    "youCannotDeleteThisItemFromHereToCheckoutMinimum":
        MessageLookupByLibrary.simpleMessage(
          "Vous ne pouvez pas supprimer cet article d’ici. Au moins un produit est requis pour passer à la caisse",
        ),
    "youMightAlsoLike": MessageLookupByLibrary.simpleMessage(
      "Vous pourriez aussi aimer",
    ),
    "youSaved": MessageLookupByLibrary.simpleMessage("Vous avez économisé"),
    "yourCartHasDishesFrom": MessageLookupByLibrary.simpleMessage(
      "Votre panier contient des articles de",
    ),
    "yourCartIsEmpty": MessageLookupByLibrary.simpleMessage(
      "Votre panier est vide",
    ),
    "yourOrderHasBeenDelivered": MessageLookupByLibrary.simpleMessage(
      "Votre commande a été livrée",
    ),
    "yourOrderHasBeenPickedUpForDelivery": MessageLookupByLibrary.simpleMessage(
      "Votre commande a été récupérée pour la livraison",
    ),
    "yourOrderHasBeenReceived": MessageLookupByLibrary.simpleMessage(
      "Votre commande a été reçue",
    ),
    "yourOrders": MessageLookupByLibrary.simpleMessage("Vos commandes"),
    "yourTrustedFoodGroceryDeliveryPartner": MessageLookupByLibrary.simpleMessage(
      "Votre partenaire de confiance pour la livraison de nourriture et d’épicerie",
    ),
    "zestyChickenBurger": MessageLookupByLibrary.simpleMessage(
      "Zesty Chicken Burger",
    ),
    "zone": MessageLookupByLibrary.simpleMessage("Zone"),
  };
}
