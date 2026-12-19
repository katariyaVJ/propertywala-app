class ApiConstants {
  ApiConstants._();

  // Production Railway Backend URL
  static String get baseUrl {
    return "https://propertywala-api-production.up.railway.app/api/v1";
  }

  // Auth Module (Direct Mobile + Password Flow, Strictly No OTP)
  static const String register = "/auth/register";
  static const String login = "/auth/login";
  static const String profile = "/auth/profile";
  static const String refreshToken = "/auth/refresh-token";
  static const String logout = "/auth/logout";

  // Properties Module
  static const String properties = "/properties";
  static String propertyByCode(String code) => "/properties/by-code/$code";
  static String propertyDetails(int id) => "/properties/$id";
  static const String uploadImage = "/properties/upload-image";
  static const String myListings = "/properties/my/listings";
  static const String myProperties = "/properties/my/listings";
  static String deleteProperty(int id) => "/properties/$id";
  static String toggleSaveProperty(int id) => "/properties/$id/save";

  // Bank Auctions & Seized Vehicles
  static const String bankAuctions = "/bank-auctions";
  static const String seizedVehicles = "/bank-auctions/vehicles";
  static String bankAuctionDetails(int id) => "/bank-auctions/$id";

  // In-App Buyer Lead Engine
  static const String leads = "/leads";
  static const String contactSeller = "/leads/contact-seller";
  static const String mySellerLeads = "/leads/my-seller-leads";
  static String propertyLeads(int id) => "/leads/property/$id";

  // Saved / Bookmarks
  static const String saved = "/saved";
  static String toggleSaved(int propertyId) => "/saved/toggle/$propertyId";

  // Pro Memberships & Unlocks
  static const String proPlans = "/pro/plans";
  static const String proStatus = "/pro/status";
  static const String createOrder = "/pro/create-order";
  static const String verifyPayment = "/pro/verify-payment";
  static const String unlockContact = "/pro/unlock-contact";
  static String unlockPropertyContact(int propertyId) => "/pro/unlock/$propertyId";

  // Professional Services (Lawyer, Banker, Interior)
  static const String services = "/services";
  static const String professionals = "/services/professionals";
  static String professionalsByCategory(String category) => "/services/professionals/$category";
  static const String registerProfessional = "/services/register";
  static const String myServiceRequests = "/services/my-requests";
  static const String requestCallback = "/services/request-callback";

  // Discovery & Configuration
  static const String cities = "/discovery/cities";
  static const String newProjects = "/discovery/new-projects";
  static const String systemConfig = "/system/config";

  // Notifications & Moderation
  static const String notifications = "/notifications";
  static const String markNotificationsRead = "/notifications/mark-all-read";
  static const String clearNotifications = "/notifications/clear-all";
  static const String reportProperty = "/moderation/report-property";
  static const String appFeedback = "/system/app-feedback";
}

