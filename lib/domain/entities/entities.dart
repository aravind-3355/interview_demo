import 'package:equatable/equatable.dart';

// ─────────────────────────────────────────
// AUTH ENTITIES
// ─────────────────────────────────────────

/// Authenticated user session.
class UserSession extends Equatable {
  // final String userId;
  // final String mobile;
  // final String accessToken;
  // final String refreshToken;
  final bool isSuccess;

  const UserSession({
    // required this.userId,
    // required this.mobile,
    // required this.accessToken,
    // required this.refreshToken,
    required this.isSuccess,
  });

  // @override
  // List<Object?> get props => [userId, mobile, accessToken, refreshToken];
  @override
  List<Object?> get props => [isSuccess];
}

// ─────────────────────────────────────────
// MASTER DATA ENTITIES
// ─────────────────────────────────────────

/// Generic key-value master item (district, block, etc.)
class MasterItem extends Equatable {
  final String id;
  final String name;

  const MasterItem({required this.id, required this.name});

  @override
  List<Object?> get props => [id, name];
}

// ─────────────────────────────────────────
// MEMBERSHIP ENTITIES
// ─────────────────────────────────────────

/// Society information selected in Step 1.
class SocietyDetails extends Equatable {
  final String operationLocation;
  final String districtId;
  final String blockId;
  final String societyCategoryId;
  final String societyTypeId;
  final String societyId;

  const SocietyDetails({
    required this.operationLocation,
    required this.districtId,
    required this.blockId,
    required this.societyCategoryId,
    required this.societyTypeId,
    required this.societyId,
  });

  @override
  List<Object?> get props => [
    operationLocation,
    districtId,
    blockId,
    societyCategoryId,
    societyTypeId,
    societyId,
  ];
}

/// KYC information entered in Step 2.
class KycDetails extends Equatable {
  final String applicantType;
  final String applicantName;
  final String fatherSpouseName;
  final DateTime dateOfBirth;
  final int age;
  final String gender;
  final String category;
  final String mobile;
  final String email;
  final String photoPath; // local file path before upload
  final String aadhaarNumber;

  const KycDetails({
    required this.applicantType,
    required this.applicantName,
    required this.fatherSpouseName,
    required this.dateOfBirth,
    required this.age,
    required this.gender,
    required this.category,
    required this.mobile,
    required this.email,
    required this.photoPath,
    required this.aadhaarNumber,
  });

  @override
  List<Object?> get props => [
    applicantType,
    applicantName,
    fatherSpouseName,
    dateOfBirth,
    age,
    gender,
    category,
    mobile,
    email,
    photoPath,
    aadhaarNumber,
  ];
}

/// Address (used for both permanent and current).
class Address extends Equatable {
  final String districtId;
  final String blockId;
  final String gramPanchayatId;
  final String pinCode;
  final String streetLandmark;

  const Address({
    required this.districtId,
    required this.blockId,
    required this.gramPanchayatId,
    required this.pinCode,
    required this.streetLandmark,
  });

  @override
  List<Object?> get props => [
    districtId,
    blockId,
    gramPanchayatId,
    pinCode,
    streetLandmark,
  ];
}

/// Uploaded document with file path and metadata.
class UploadedDocument extends Equatable {
  final String? id; // null until uploaded
  final String documentName;
  final String documentNumber;
  final String filePath; // local path
  final String? uploadedUrl; // remote URL after upload

  const UploadedDocument({
    this.id,
    required this.documentName,
    required this.documentNumber,
    required this.filePath,
    this.uploadedUrl,
  });

  UploadedDocument copyWith({
    String? id,
    String? documentName,
    String? documentNumber,
    String? filePath,
    String? uploadedUrl,
  }) {
    return UploadedDocument(
      id: id ?? this.id,
      documentName: documentName ?? this.documentName,
      documentNumber: documentNumber ?? this.documentNumber,
      filePath: filePath ?? this.filePath,
      uploadedUrl: uploadedUrl ?? this.uploadedUrl,
    );
  }

  @override
  List<Object?> get props => [
    id,
    documentName,
    documentNumber,
    filePath,
    uploadedUrl,
  ];
}

/// Complete membership enrollment form.
class MembershipEnrollment extends Equatable {
  final SocietyDetails societyDetails;
  final KycDetails kycDetails;
  final Address permanentAddress;
  final Address currentAddress;
  final List<UploadedDocument> documents;

  const MembershipEnrollment({
    required this.societyDetails,
    required this.kycDetails,
    required this.permanentAddress,
    required this.currentAddress,
    required this.documents,
  });

  @override
  List<Object?> get props => [
    societyDetails,
    kycDetails,
    permanentAddress,
    currentAddress,
    documents,
  ];
}
