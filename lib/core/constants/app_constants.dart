/// Application-wide constants organized by category.
library;

import 'package:flutter/material.dart';

/// ─────────────────────────────────────────
/// API CONSTANTS
/// ─────────────────────────────────────────
class ApiConstants {
  ApiConstants._();

  static const String baseUrl = 'https://rcsodisha.demoapplication.in:8092';

  // Auth
  static const String login = '/auth/login';
  static const String sendOtp = '/api/RCSActivity/CompUser/GetOTPByUser';
  static const String verifyOtp = '/api/RCSActivity/CompUser/CheckVerifyOTP';

  // Registration
  static const String register = '/membership/register';
  static const String uploadDocument = '/membership/upload-document';
  static const String confirmRegistration = '/membership/confirm';
  static const String previewRegistration = '/membership/preview';

  // Dropdowns / Masters
  static const String districts =
      '/api/RCSActivity/MobileApi/GetAllDistrictsMobileApi';
  static const String blocks = '/masters/blocks';
  static const String gramPanchayats = '/masters/gram-panchayats';
  static const String societies = '/masters/societies';
  static const String societyCategories = '/masters/society-categories';
  static const String societyTypes = '/masters/society-types';

  // Timeouts (milliseconds)
  static const int connectTimeout = 30000;
  static const int receiveTimeout = 30000;
  static const int sendTimeout = 30000;
}

/// ─────────────────────────────────────────
/// APP COLORS
/// ─────────────────────────────────────────

class AppColors {
  AppColors._();

  // Primary palette
  static const Color primary = Color(0xFF1A2E6B); // Deep navy
  static const Color primaryLight = Color(0xFF3A5099);
  static const Color accent = Color(0xFF2563EB); // Orange accent
  static const Color accentLight = Color(0xFFFFA94D);

  // Background
  static const Color background = Color(0xFFFDF5EE); // Warm cream
  static const Color surface = Color(0xFFFFFFFF);
  static const Color cardBackground = Color(0xFFFFFFFF);

  // Text
  static const Color textPrimary = Color(0xFF1A2E6B);
  static const Color textSecondary = Color(0xFF6B7280);
  static const Color textHint = Color(0xFFADB5BD);

  // Status
  static const Color success = Color(0xFF3D9B35);
  static const Color error = Color(0xFFDC2626);
  static const Color warning = Color(0xFFF59E0B);
  static const Color info = Color(0xFF3B82F6);

  // Borders
  static const Color border = Color(0xFFE5E7EB);
  static const Color borderFocus = Color(0xFF1A2E6B);

  // Stepper / Tab
  static const Color stepActive = Color(0xFFE87722);
  static const Color stepInactive = Color(0xFFD1D5DB);

  // Disabled
  static const Color disabled = Color(0xFFE5E7EB);
  static const Color disabledText = Color(0xFF9CA3AF);
}

/// ─────────────────────────────────────────
/// TEXT STYLES
/// ─────────────────────────────────────────
class AppTextStyles {
  AppTextStyles._();

  static const TextStyle heading1 = TextStyle(
    fontSize: 24,
    fontWeight: FontWeight.w700,
    color: AppColors.textPrimary,
    letterSpacing: -0.5,
  );

  static const TextStyle heading2 = TextStyle(
    fontSize: 20,
    fontWeight: FontWeight.w700,
    color: AppColors.textPrimary,
    letterSpacing: -0.3,
  );

  static const TextStyle heading3 = TextStyle(
    fontSize: 17,
    fontWeight: FontWeight.w600,
    color: AppColors.textPrimary,
  );

  static const TextStyle sectionTitle = TextStyle(
    fontSize: 15,
    fontWeight: FontWeight.w600,
    color: AppColors.primary,
  );

  static const TextStyle body = TextStyle(
    fontSize: 14,
    fontWeight: FontWeight.w400,
    color: AppColors.textPrimary,
    height: 1.5,
  );

  static const TextStyle bodyMedium = TextStyle(
    fontSize: 14,
    fontWeight: FontWeight.w500,
    color: AppColors.textPrimary,
  );

  static const TextStyle caption = TextStyle(
    fontSize: 12,
    fontWeight: FontWeight.w500,
    color: AppColors.textSecondary,
  );

  static const TextStyle label = TextStyle(
    fontSize: 13,
    fontWeight: FontWeight.w500,
    color: AppColors.textPrimary,
  );

  static const TextStyle button = TextStyle(
    fontSize: 16,
    fontWeight: FontWeight.w600,
    color: AppColors.surface,
    letterSpacing: 0.3,
  );

  static const TextStyle link = TextStyle(
    fontSize: 14,
    fontWeight: FontWeight.w600,
    color: AppColors.accent,

    // decoration: TextDecoration.underline,
  );
}

/// ─────────────────────────────────────────
/// SPACING & DIMENSIONS
/// ─────────────────────────────────────────
class AppSpacing {
  AppSpacing._();

  static const double xs = 4.0;
  static const double sm = 8.0;
  static const double md = 16.0;
  static const double lg = 24.0;
  static const double xl = 32.0;
  static const double xxl = 48.0;
}

class AppRadius {
  AppRadius._();

  static const double sm = 8.0;
  static const double md = 12.0;
  static const double lg = 16.0;
  static const double xl = 24.0;
  static const double full = 999.0;
}

/// ─────────────────────────────────────────
/// APP STRINGS
/// ─────────────────────────────────────────
class AppStrings {
  AppStrings._();

  // App
  static const String appName = 'Society Membership';

  // Splash
  static const splashTitleOdia = 'ନିବନ୍ଧକ ସମବାୟ ସମିତି ସମୂହ, ଓଡ଼ିଶା';
  static const splashTitleEnglish = 'The Registrar of Cooperative Societies';
  static const splashSubtitle =
      'Department of Cooperation, Government of Odisha';

  // Login
  static const String loginTitle = 'Login to Continue';
  static const String loginSubtitle =
      'Seamlessly manage your time and stay on top of what matters';
  static const String phoneOrEmail = 'Please Enter your Phone or Email';
  static const String password = 'Please Enter your Password';
  static const String captcha = 'Enter Captcha';
  static const String rememberMe = 'Remember me';
  static const String forgotPassword = 'Forgot Password?';
  static const String loginButton = 'Login';
  static const String createAccount = 'Create Account';
  static const String noAccount = "Didn't have an account? ";

  // Mobile Registration
  static const String mobileRegistrationTitle = 'Mobile Number Registration';
  static const String mobileSubtitle =
      'Seamlessly manage your time and stay on top of what matters';
  static const String enterMobile = 'Enter Mobile Number';
  static const String submit = 'Submit';
  static const String validMobileError = 'Please Enter a Valid 10-digit Number';

  // OTP
  static const String checkMobile = 'Check your mobile number';
  static const String enterOtp = 'Enter OTP';
  static const String otpVerify = 'OTP Verify';
  static const String resend = 'Resend';
  static const String otpSentSuccess = 'OTP Sent Successfully to Mobile No';
  static const String otpVerified = 'OTP Verified!';
  static const String otpVerifiedSuccess = 'OTP verified successfully';
  static const String otpError =
      'Please enter the OTP sent to your Mobile Number';

  // Membership Steps
  static const String societyDetails = 'Society Details';
  static const String kycDetails = 'KYC Details';
  static const String addressDetails = 'Address Details';
  static const String uploadDocuments = 'Upload Documents';
  static const String confirmRegistration = 'Confirmation Registration';

  // Society Details
  static const String operationLocation = 'Operation Location';
  static const String district = 'District';
  static const String block = 'Block';
  static const String societyCategory = 'Society Category';
  static const String societyType = 'Society Type';
  static const String societyName = 'Society Name';

  // KYC Details
  static const String typeOfApplicant = 'Type of Applicant';
  static const String applicantName = 'Applicant Name';
  static const String fatherSpouseName = "Enter Father's/Spouse Name";
  static const String dateOfBirth = 'Date of Birth';
  static const String age = 'Age';
  static const String gender = 'Gender';
  static const String category = 'Category';
  static const String mobileNumber = 'Mobile Number';
  static const String emailId = 'Email ID';
  static const String photo = 'Photo';
  static const String aadhaarNumber = 'Aadhaar Number';
  static const String photoNote = 'Only JPG/JPEG files allowed. Max size: 2MB.';

  // Address
  static const String permanentAddress = 'Permanent Address';
  static const String currentAddress = 'Current Address';
  static const String gramPanchayat = 'Gram Panchayat';
  static const String pinCode = 'Pin Code';
  static const String streetLandmark = 'Street/Landmark';
  static const String sameAsPermanent = 'Same as Permanent Address';

  // Documents
  static const String documentName = 'Document Name';
  static const String documentNumber = 'Document Number';
  static const String chooseFile = 'Choose File';
  static const String noFileChosen = 'No File Chosen';
  static const String addDocument = '+ Add Document';
  static const String document = 'Document';

  // Buttons
  static const String next = 'Next';
  static const String back = 'Back';
  static const String confirm = 'Confirm';
  static const String close = 'Close';
  static const String preview = 'Preview';
  static const String view = 'View';

  // Confirmation
  static const String confirmDetails = 'Confirm Details';
  static const String membershipDeclaration =
      'I am not disqualified to be a member of Society as per Section-16 of OCS Act, 1962 & Rules framed thereunder';

  // Errors
  static const String requiredField = 'This field is required';
  static const String invalidEmail = 'Please enter a valid email';
  static const String invalidAadhaar =
      'Please enter a valid 12-digit Aadhaar number';
  static const String invalidPinCode = 'Please enter a valid 6-digit pin code';
  static const String networkError = 'Network error. Please try again.';
  static const String serverError = 'Server error. Please try again later.';
  static const String sessionExpired = 'Session expired. Please login again.';
}

class AppSvg {
  AppSvg._();
  static const String backgroundPng = 'assets/images/bk.png';
  static const String silhouettePng = 'assets/images/sp.png';
}

/// ─────────────────────────────────────────
/// STORAGE KEYS
/// ─────────────────────────────────────────
class StorageKeys {
  StorageKeys._();

  static const String authToken = 'auth_token';
  static const String refreshToken = 'refresh_token';
  static const String userId = 'user_id';
  static const String userMobile = 'user_mobile';
  static const String rememberMe = 'remember_me';
}
