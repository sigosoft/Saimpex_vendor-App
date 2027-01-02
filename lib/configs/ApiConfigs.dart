class ApiConfigs {
  /// Server choice at build time, so nobody edits this file for a release:
  ///   flutter build apk --release                           -> staging (default)
  ///   flutter build apk --release --dart-define=SAIMPEX_ENV=dev
  ///   flutter build apk --release --dart-define=SAIMPEX_ENV=live
  /// Staging is the default because testing moved there (India-based test
  /// stores and locations, 21 Dec 2026), as in the delivery app.
  /// The old `--dart-define=SAIMPEX_LIVE=true` still means live.
  static const String _env = String.fromEnvironment(
    'SAIMPEX_ENV',
    defaultValue: 'staging',
  );
  static const bool _liveFlag = bool.fromEnvironment('SAIMPEX_LIVE');

  static const String _liveHost = "https://api.saimpexenterprise.com";
  static const String _stagingHost = "https://staging.saimpexenterprise.com";
  static const String _devHost = "https://dev.saimpexenterprise.com";

  /// Which server this build talks to: staging, dev or live.
  static String get env => _liveFlag ? 'live' : _env;

  static bool get isLive => env == 'live';

  static String get host {
    switch (env) {
      case 'live':
        return _liveHost;
      case 'staging':
        return _stagingHost;
      case 'dev':
        return _devHost;
      default:
        throw StateError(
          "SAIMPEX_ENV must be 'staging', 'dev' or 'live', got '$_env'",
        );
    }
  }

  static String BASE_URL = "$host/api/vendorapp/";

  // Base image URL, same server as BASE_URL.
  static String IMAGE_URL = "$host/storage/";

  /// Android package name for Play Store link
  static const String androidPackageName = "saimpex.vendor";

  /// iOS App Store ID (numeric). Replace with your app's ID from App Store Connect when published.
  static const String iosAppStoreId = "123456789";
}

class ApiEndPoints {
  static String updateFcmToken = "updateFcmToken";
  static String login = "login";
  /// POST {language: en|fr|ar}: the language of this vendor's pushes.
  static String updateLanguage = "updateLanguage";
  static String settings = "settings";
  static String vendorappSettings = "vendorappSettings";
  static String home = "home";

  static String restaurantOrderDetails = "restaurantOrderDetail";
  /// The order's invoice as a PDF, every vendor type (`paper` = 58 or 80).
  static String orderInvoice = "orderInvoice";
  static String preorders = "preorders";
  /// GET ?order_id=: the batch trip an order is delivered in, else null.
  static String orderBatch = "orderBatch";
  static String groceryOrderDetails = "groceryOrderDetail";
  static String profile = "profile";
  static String deliveryBoys = "deliveryBoys";
  static String logout = "logout";
  static String dashboard = "dashboard";
  static String deleteAccount = "deleteAccount";
  static String profileSendOtp = "profile/sendOtp";
  static String profileUpdate = "profile/update";
  static String markLeave = "markLeave";
  static String unmarkLeave = "unmarkLeave";
  static String ratingsReviews = "ratingsReviews";
  static String groceryMenus = "groceryMenus";
  static String addGroceryMenu = "addGroceryMenu";
  static String groceryMenuItems = "groceryMenuItems";
  static String addGroceryMenuItem = "addGroceryMenuItem";
  static String restaurantMenus = "restaurantMenus";
  static String restaurantMenuItems = "restaurantMenuItems";

  static String acceptGroceryOrder = "acceptGroceryOrder";
  static String cancelGroceryOrder = "cancelGroceryOrder";
  static String prepareGroceryOrder = "prepareGroceryOrder";
  static String markAsReadyGroceryOrder = "markAsReadyGroceryOrder";
  static String acceptRestaurantOrder = "acceptRestaurantOrder";
  static String cancelRestaurantOrder = "cancelRestaurantOrder";
  static String prepareRestaurantOrder = "prepareRestaurantOrder";
  static String markAsReadyRestaurantOrder = "markAsReadyRestaurantOrder";
  static String markSelfPickupCompleted = "markSelfPickupCompleted";
  static String getTermsandConditions = "getTermsandConditions";
  static String getPrivacyPolicy = "getPrivacyPolicy";
  static String getContact = "getContact";
  static String getAbout = "getAbout";
  // Messages from SAIMPEX about an order (API doc §6.37, task V17).
  static String supportMessages = "supportMessages";
  static String replySupportMessage = "replySupportMessage";
  static String allConversations = "chat/allConversations";
  static String getConversation = "chat/getConversation";
  static String sendMessage = "chat/sendMessage";
  // Chat with the order's driver (backend DriverChatController, 18 Dec).
  static String orderChat = "orderChat";
  static String orderChatSend = "orderChat/send";
  static String customerSearch = "customers/search";
  static String totalUnreadMessagesCount = "chat/totalUnreadMessagesCount";
  static String markAsRead = "chat/markAsRead";
  // Hide a conversation for the vendor (API doc §6.43, V18).
  static String deleteConversation = "chat/deleteConversation";
  static String getRestaurantCategories = "getRestaurantCategories";
  static String menuCategories = "menuCategories";
  static String addMenuCategory = "addMenuCategory";
  static String updateMenuCategory = "updateMenuCategory";
  static String updateMenuCategoryStatus = "updateMenuCategoryStatus";
  static String deleteMenuCategory = "deleteMenuCategory";
  static String getRestaurantMenuDetails = "restaurantMenuDetails";
  static String addRestaurantMenu = "addRestaurantMenu";
  static String getRestaurantTags = "getRestaurantTags";
  static String menuTags = "menuTags";
  static String addMenuTag = "addMenuTag";
  static String updateMenuTag = "updateMenuTag";
  static String updateMenuTagStatus = "updateMenuTagStatus";
  static String deleteMenuTag = "deleteMenuTag";
  static String getNotifications = "notifications";
  static String deleteRestaurantMenu = "deleteRestaurantMenu";
  static String updateRestaurantMenuEdit = "updateRestaurantMenu";
  static String addRestaurantMenuItem = "addRestaurantMenuItem";
  static String getRestaurantMenus = "getRestaurantMenus";
  static String getRestaurantAttributes = "getRestaurantAttributes";
  static String getRestaurantMenuItemDetails = "restaurantMenuItemDetail";
  static String deleteRestaurantMenuItem = "deleteRestaurantMenuItem";
  // Catalog restaurant items (the ones Add Item creates) are deleted by menu
  // id here; deleteRestaurantMenuItem only knows the old per-portion rows.
  static String deleteRestaurantCatalogItem = "deleteRestaurantCatalogItem";
  static String receivedPayouts = "receivedPayouts";
  static String resturantReport = "resturantReport";
  static String restaurantReportDownload = "restaurantReportDownload";
  static String downloadRestaurantCatalogTemplate =
      "downloadRestaurantCatalogTemplate";
  static String importRestaurantMenuItems = "downloadRestaurantCatalogTemplate";
  static String importRestaurantCatalogItems = "importRestaurantCatalogItems";
  static String updateRestaurantMenuItem = "updateRestaurantMenuItem";
  static String exportMenuItems = "exportMenuItems";
  static String uploadMenuItems = "importRestaurantMenuItems";
  static String restaurantMenuItemStockLogs = "restaurantMenuItemStockLogs";
  static String updateRestaurantMenuItemStock = "updateRestaurantItemStock";
  // Catalog restaurants keep one stock per menu (restaurant_menus.stock),
  // which orders and customers use. Body/query: menu_id (backend
  // RestaurantCatalogItemController::updateStock / stockLogs).
  static String updateRestaurantMenuStock = "updateRestaurantMenuStock";
  static String restaurantMenuStockLogs = "restaurantMenuStockLogs";
  static String restaurantCatalogItems = "restaurantCatalogItems";
  static String addRestaurantCatalogItem = "addRestaurantCatalogItem";
  static String restaurantCatalogItemDetail =
      "vendor/restaurantCatalogItemDetail";
  static String restaurantCatalogItemDetailAlt = "restaurantCatalogItemDetail";
  static String updateRestaurantCatalogItem = "updateRestaurantCatalogItem";
  static String updateRestaurantCatalogItemStatus =
      "updateRestaurantCatalogItemStatus";
  static String updateRestaurantCatalogItemStatusAlt =
      "vendor/updateRestaurantCatalogItemStatus";

  static String earningsSummary = "earnings/summary";
  static String earningsOrders = "earnings/orders";
  static String earningsPayoutHistory = "earnings/payoutHistory";
  static String earningsPayoutDetail = "earnings/payoutDetail";
  static String earningsBalanceAdjustments = "earnings/balanceAdjustments";

  // grocery api endpoints

  static String getGroceryMenuDetails = "groceryMenuDetails";
  static String importGroceryMenuItems = "importGroceryMenuItems";
  static String uploadGroceryMenuBulkImport = "uploadGroceryBulkMenu";
  static String downloadGroceryBulkTemplate = "downloadGroceryBulkTemplate";
  static String getGroceryCategories = "getGroceryCategories";
  static String getGroceryTags = "getGroceryTags";
  static String getGroceryMenus = "getAllGroceryMenus";
  static String getGroceryAttributes = "getGroceryAttributes";
  static String groceryReport = "groceryReport";
  static String groceryReportDownload = "groceryReportDownload";
  static String baskets = "baskets";
  static String basketDetail = "basketDetail";
  static String basketRedeemedCustomers = "basketRedeemedCustomers";
  static String deleteGroceryMenu = "deleteGroceryMenu";
  static String updateGroceryMenuEdit = "updateGroceryMenu";
  static String deleteGroceryMenuItem = "deleteGroceryMenuItem";
  static String getGroceryMenuItemDetails = "groceryMenuItemDetail";
  static String updateGroceryMenuItem = "updateGroceryMenuItem";
  static String uploadRestaurantImages = "uploadRestaurantMenuImages";
  static String uploadGroceryImages = "uploadGroceryMenuImages";
  static String uploadWorkingHours = "updateWorkingHours";
  static String updateItemStatus = "updateItemAvailabilityStatus";
  static String updateGroceryItemStatus = "updateGroceryItemAvailabilityStatus";
  static String groceryMenuItemStockLogs = "groceryMenuItemStockLogs";
  static String updateGrocerytItemStock = "updateGrocerytItemStock";
  static String updateAutoAcceptOrders = "updateAutoAcceptMode";
  static String updateBusyMode = "updateBusyMode";
  static String updateCouponStatus = "updateCouponStatus";
  static String coupons = "coupons";
  static String addCoupon = "addCoupon";
  static String updateCoupon = "updateCoupon";
  static String deleteCoupon = "deleteCoupon";
  /// Photo enhancement: Photoroom background cut-out, then Cloudinary crop and
  /// light (backend FOOD_PHOTO_PIPELINE_ENABLED). Replaces "openai-image-enhance".
  static String imageEnhance = "image-enhance/food-photo-pipeline";
  /// Photoroom cut-out + Cloudinary crop/relight. Returns `data.enhanced_url`.
  static String foodPhotoEnhance = "image-enhance/food-photo-pipeline";

  /// Improve a photo and keep its background (uploads it; the app builds the improved link).
  static String imageImprove = "image-enhance/improve";
  static String getDeliveryBoys = "deliveryBoys";
  static String AddDeliveryBoy = "addDeliveryBoy";
  static String UpdateDeliveryBoy = "updateDeliveryBoy";
  static String getCountryCodes = "getCountryCodes";
  static String MarkLeave = "markLeave";
  static String UnmarkLeave = "unmarkLeave";
  static String BusinessSettings = "businessSettings";
  // Business Settings writes (API: BusinessSettingsController).
  static String updateStoreAvailability = "updateStoreAvailability";
  static String updateExpressDelivery = "updateExpressDelivery";
  static String addDeliveryDistance = "addDeliveryDistance";
  static String updateDeliveryDistance = "updateDeliveryDistance";
  static String deleteDeliveryDistance = "deleteDeliveryDistance";
  static String getRatingReview = "ratingsReviews";

  // Pharmacy api endpoints

  static String pharmacyTermsandConditions = "getTermsandConditions";
  static String pharmacyProfile = "profile";
  static String pharmacyHelpSupport = "getContact";
  static String pharmacyPrivacyPolicy = "getPrivacyPolicy";
  static String pharmacyLogout = "logout";
  static String pharmacyCoupons = "coupons";
  static String pharmacyAddCoupons = "addCoupon";
  static String pharmacyUpdateCoupon = "updateCoupon";
  static String pharmacyUpdateCouponStatus = "updateCouponStatus";
  static String pharmacyDeleteCoupon = "deleteCoupon";
  static String pharmacyDeliveryBoys = "deliveryBoys";
  static String pharmacyAddDeliveryBoys = "addDeliveryBoy";
  static String pharmacyUpdateDeliveryBoy = "updateDeliveryBoy";
  static String pharmacyUpdateWorkingHours = "updateWorkingHours";
  static String pharmacyBusinessSettings = "businessSettings";
  static String pharmacyMarkLeave = "markLeave";
  static String pharmacyUnmarkLeave = "unmarkLeave";
  static String pharmacyEarningsSummary = "earnings/summary";
  static String pharmacyEarningsOrders = "earnings/orders";
  static String pharmacyEarningsPendingOrderPayment =
      "earnings/pendingOrderPayments";
  static String pharmacyEarningsPayoutHistory = "earnings/payoutHistory";
  static String pharmacyEarningsPayoutDetails = "earnings/payoutDetail";
  static String pharmacyReceivedPayouts = "receivedPayouts";
  static String pharmacyNotifications = "notifications";
  static String pharmacyHome = "home";
  static String pharmacyPrescriptions = "pharmacyPrescriptions";
  static String pharmacyOrders = "pharmacyOrders";
  static String pharmacyOrderDetail = "pharmacyOrderDetail";
  static String pharmacyPrescriptionDetails = "pharmacyPrescriptionDetails";
  static String acceptPharmacyOrder = "acceptPharmacyOrder";
  static String cancelPharmacyOrder = "cancelPharmacyOrder";
  static String preparePharmacyOrder = "preparePharmacyOrder";
  static String markAsReadyPharmacyOrder = "markAsReadyPharmacyOrder";
  static String reviewPharmacyPrescription = "reviewPharmacyPrescription";
  static String markPharmacyPrescriptionReviewed =
      "markPharmacyPrescriptionReviewed";
  static String rejectPharmacyPrescription = "rejectPharmacyPrescription";
  static String submitPharmacyPrescriptionQuote =
      "submitPharmacyPrescriptionQuote";
  static String pharmacyMenuItems = "pharmacyMenuItems";
  static String updatePharmacyItemStock = "updatePharmacyItemStock";
  static String pharmacyMenuItemDetail = "pharmacyMenuItemDetail";
  // Product: generic name etc. (API §6.36).
  static String pharmacyMenuDetails = "pharmacyMenuDetails";
  static String pharmacyProductFields = "pharmacyProductFields";
  // Generic equivalent search across pharmacies (API doc §6.55, #130).
  static String pharmacyGenericSearch = "pharmacyGenericSearch";
  // Hide / unhide a product; read-only order rules (API doc §6.21, §6.22).
  static String updateProductVisibility = "updateProductVisibility";
  static String orderRules = "orderRules";
  // Push on/off; activity feed (API doc §6.42, §6.44, V18).
  static String notificationPreference = "notification/preference";
  static String activityNotifications = "activityNotifications";
  static String readActivityNotifications = "readActivityNotifications";
  // New category requests for Admin approval (task V8).
  static String pharmacyCategoryRequests = "pharmacyCategoryRequests";
  static String requestPharmacyCategory = "requestPharmacyCategory";
  static String waterCategoryRequests = "waterCategoryRequests";
  static String requestWaterCategory = "requestWaterCategory";
  static String updatePharmacyItemAvailabilityStatus =
      "updatePharmacyItemAvailabilityStatus";
  static String updatePharmacyMenuItem = "updatePharmacyMenuItem";
  static String getPharmacyCategories = "getPharmacyCategories";
  static String getPharmacyAttributes = "getPharmacyAttributes";
  static String addPharmacyMenuItem = "addPharmacyMenuItem";
  static String deletePharmacyMenuItem = "deletePharmacyMenuItem";
  static String deliveryBoyDetail = "deliveryBoyDetail";
  static String deleteDeliveryBoy = "deleteDeliveryBoy";

  /////Water Api Endpoints

  static String getWaterOrderDetail = "waterOrderDetail";
  static String getWaterOrders = "waterOrders";
  static String AcceptWaterOrder = "acceptWaterOrder";
  static String PrepareWaterOrder = "prepareWaterOrder";
  static String MarkAsReadyWaterOrder = "markAsReadyWaterOrder";
  static String CancelWaterOrder = "cancelWaterOrder";
  static String getWaterMenuItems = "waterMenuItems";
  static String UpdateWaterItemStock = "updateWaterItemStock";
  static String getWaterMenuItemDetail = "waterMenuItemDetail";
  static String UpdateWaterMenuItem = "updateWaterMenuItem";
  static String deleteWaterMenuItem = "deleteWaterMenuItem";
  static String addWaterMenuItem = "addWaterMenuItem";
  static String getwaterSubscriptions = "waterSubscriptions";
  static String waterSubscriptions = "waterSubscriptions";
  static String acceptWaterSubscription = "acceptWaterSubscription";
  static String rejectWaterSubscription = "rejectWaterSubscription";
  static String pauseWaterSubscription = "pauseWaterSubscription";
  static String resumeWaterSubscription = "resumeWaterSubscription";
  static String waterSubscriptionDetails = "waterSubscriptionDetails";
  // Delivery calendar and a subscription's delivery history (API doc §6.41, V18).
  static String waterDeliveryCalendar = "waterDeliveryCalendar";
  static String waterSubscriptionDeliveries = "waterSubscriptionDeliveries";

  // Service verticals (home cleaning, laundry, car wash, gas): ServiceVerticalController
  static String serviceDashboard = "serviceDashboard";
  static String serviceTypes = "serviceTypes";
  static String requestServiceType = "requestServiceType";
  // Home cleaning cleaners (API doc §6.39, task V16).
  static String serviceCleaners = "serviceCleaners";
  static String addServiceCleaner = "addServiceCleaner";
  static String updateServiceCleaner = "updateServiceCleaner";
  static String assignServiceCleaner = "assignServiceCleaner";
  static String serviceItems = "serviceItems";
  static String addServiceItem = "addServiceItem";
  static String updateServiceItem = "updateServiceItem";
  static String updateServiceItemStatus = "updateServiceItemStatus";
  static String deleteServiceItem = "deleteServiceItem";
  static String serviceBookings = "serviceBookings";
  static String serviceBookingDetail = "serviceBookingDetail";
  static String updateServiceBookingStatus = "updateServiceBookingStatus";
  static String serviceEarnings = "serviceEarnings";
  static String serviceHours = "serviceHours";
  static String saveServiceHours = "saveServiceHours";
  static String serviceAvailability = "serviceAvailability";
  static String serviceProfile = "serviceProfile";
}
