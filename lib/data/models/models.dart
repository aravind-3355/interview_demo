import '../../domain/entities/entities.dart';

// ─────────────────────────────────────────
// AUTH MODELS
// ─────────────────────────────────────────

/// DTO for login/OTP verify API response.
class UserSessionModel extends UserSession {
  const UserSessionModel({
    // required super.userId,
    // required super.mobile,
    // required super.accessToken,
    // required super.refreshToken,
    required super.isSuccess,
  });

  factory UserSessionModel.fromJson(Map<String, dynamic> json) {
    return UserSessionModel(
      // userId: json['user_id'] as String,
      // mobile: json['mobile'] as String,
      // accessToken: json['access_token'] as String,
      // refreshToken: json['refresh_token'] as String,
      isSuccess: json['isSuccess'],
    );
  }

  Map<String, dynamic> toJson() => {
    // 'user_id': userId,
    // 'mobile': mobile,
    // 'access_token': accessToken,
    // 'refresh_token': refreshToken,
    'isSuccess': isSuccess,
  };
}

// ─────────────────────────────────────────
// MASTER ITEM MODEL
// ─────────────────────────────────────────

class MasterItemModel extends MasterItem {
  const MasterItemModel({required super.id, required super.name});

  factory MasterItemModel.fromJson(Map<String, dynamic> json) {
    return MasterItemModel(
      id: json['id']?.toString() ?? '',
      name: json['name'] as String? ?? '',
    );
  }

  Map<String, dynamic> toJson() => {'id': id, 'name': name};
}

// ─────────────────────────────────────────
// SOCIETY DETAILS MODEL
// ─────────────────────────────────────────

class SocietyDetailsModel extends SocietyDetails {
  const SocietyDetailsModel({
    required super.operationLocation,
    required super.districtId,
    required super.blockId,
    required super.societyCategoryId,
    required super.societyTypeId,
    required super.societyId,
  });

  factory SocietyDetailsModel.fromEntity(SocietyDetails entity) {
    return SocietyDetailsModel(
      operationLocation: entity.operationLocation,
      districtId: entity.districtId,
      blockId: entity.blockId,
      societyCategoryId: entity.societyCategoryId,
      societyTypeId: entity.societyTypeId,
      societyId: entity.societyId,
    );
  }

  Map<String, dynamic> toJson() => {
    'operation_location': operationLocation,
    'district_id': districtId,
    'block_id': blockId,
    'society_category_id': societyCategoryId,
    'society_type_id': societyTypeId,
    'society_id': societyId,
  };
}

// ─────────────────────────────────────────
// KYC DETAILS MODEL
// ─────────────────────────────────────────

class KycDetailsModel extends KycDetails {
  const KycDetailsModel({
    required super.applicantType,
    required super.applicantName,
    required super.fatherSpouseName,
    required super.dateOfBirth,
    required super.age,
    required super.gender,
    required super.category,
    required super.mobile,
    required super.email,
    required super.photoPath,
    required super.aadhaarNumber,
  });

  factory KycDetailsModel.fromEntity(KycDetails entity) {
    return KycDetailsModel(
      applicantType: entity.applicantType,
      applicantName: entity.applicantName,
      fatherSpouseName: entity.fatherSpouseName,
      dateOfBirth: entity.dateOfBirth,
      age: entity.age,
      gender: entity.gender,
      category: entity.category,
      mobile: entity.mobile,
      email: entity.email,
      photoPath: entity.photoPath,
      aadhaarNumber: entity.aadhaarNumber,
    );
  }

  Map<String, dynamic> toJson() => {
    'applicant_type': applicantType,
    'applicant_name': applicantName,
    'father_spouse_name': fatherSpouseName,
    'date_of_birth':
        '${dateOfBirth.day.toString().padLeft(2, '0')}/${dateOfBirth.month.toString().padLeft(2, '0')}/${dateOfBirth.year}',
    'age': age,
    'gender': gender,
    'category': category,
    'mobile': mobile,
    'email': email,
    'aadhaar_number': aadhaarNumber,
  };
}

// ─────────────────────────────────────────
// ADDRESS MODEL
// ─────────────────────────────────────────

class AddressModel extends Address {
  const AddressModel({
    required super.districtId,
    required super.blockId,
    required super.gramPanchayatId,
    required super.pinCode,
    required super.streetLandmark,
  });

  factory AddressModel.fromEntity(Address entity) {
    return AddressModel(
      districtId: entity.districtId,
      blockId: entity.blockId,
      gramPanchayatId: entity.gramPanchayatId,
      pinCode: entity.pinCode,
      streetLandmark: entity.streetLandmark,
    );
  }

  factory AddressModel.fromJson(Map<String, dynamic> json) {
    return AddressModel(
      districtId: json['district_id'] as String,
      blockId: json['block_id'] as String,
      gramPanchayatId: json['gram_panchayat_id'] as String,
      pinCode: json['pin_code'] as String,
      streetLandmark: json['street_landmark'] as String,
    );
  }

  Map<String, dynamic> toJson() => {
    'district_id': districtId,
    'block_id': blockId,
    'gram_panchayat_id': gramPanchayatId,
    'pin_code': pinCode,
    'street_landmark': streetLandmark,
  };
}

// ─────────────────────────────────────────
// UPLOADED DOCUMENT MODEL
// ─────────────────────────────────────────

class UploadedDocumentModel extends UploadedDocument {
  const UploadedDocumentModel({
    super.id,
    required super.documentName,
    required super.documentNumber,
    required super.filePath,
    super.uploadedUrl,
  });

  factory UploadedDocumentModel.fromJson(Map<String, dynamic> json) {
    return UploadedDocumentModel(
      id: json['id'] as String?,
      documentName: json['document_name'] as String,
      documentNumber: json['document_number'] as String,
      filePath: json['file_path'] as String? ?? '',
      uploadedUrl: json['uploaded_url'] as String?,
    );
  }

  factory UploadedDocumentModel.fromEntity(UploadedDocument entity) {
    return UploadedDocumentModel(
      id: entity.id,
      documentName: entity.documentName,
      documentNumber: entity.documentNumber,
      filePath: entity.filePath,
      uploadedUrl: entity.uploadedUrl,
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'document_name': documentName,
    'document_number': documentNumber,
    'file_path': filePath,
    'uploaded_url': uploadedUrl,
  };
}
