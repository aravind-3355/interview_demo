import 'package:dio/dio.dart';
import '../../core/constants/app_constants.dart';
import '../models/models.dart';

// ─────────────────────────────────────────
// AUTH REMOTE DATA SOURCE
// ─────────────────────────────────────────

abstract class AuthRemoteDataSource {
  Future<UserSessionModel> login({
    required String credential,
    required String password,
    required String captcha,
  });

  Future<bool> sendOtp({required String mobile});

  Future<UserSessionModel> verifyOtp({
    required String mobile,
    required String otp,
  });
}

class AuthRemoteDataSourceImpl implements AuthRemoteDataSource {
  final Dio _dio;
  AuthRemoteDataSourceImpl({required Dio dio}) : _dio = dio;

  @override
  Future<UserSessionModel> login({
    required String credential,
    required String password,
    required String captcha,
  }) async {
    final response = await _dio.post(
      ApiConstants.login,
      data: {
        'credential': credential,
        'password': password,
        'captcha': captcha,
      },
    );
    return UserSessionModel.fromJson(response.data as Map<String, dynamic>);
  }

  @override
  Future<bool> sendOtp({required String mobile}) async {
    await _dio.post(ApiConstants.sendOtp, data: {'mobile': mobile});
    return true;
  }

  @override
  Future<UserSessionModel> verifyOtp({
    required String mobile,
    required String otp,
  }) async {
    final response = await _dio.post(
      ApiConstants.verifyOtp,
      data: {'mobile': mobile, 'otp': otp},
    );
    // print("res$response");
    return UserSessionModel.fromJson(response.data as Map<String, dynamic>);
  }
}

// ─────────────────────────────────────────
// MEMBERSHIP REMOTE DATA SOURCE
// ─────────────────────────────────────────

abstract class MembershipRemoteDataSource {
  Future<String> submitMembership(Map<String, dynamic> data);
  Future<UploadedDocumentModel> uploadDocument({
    required String documentName,
    required String documentNumber,
    required String filePath,
  });
  Future<bool> confirmRegistration({required String enrollmentId});
}

class MembershipRemoteDataSourceImpl implements MembershipRemoteDataSource {
  final Dio _dio;
  MembershipRemoteDataSourceImpl({required Dio dio}) : _dio = dio;

  @override
  Future<String> submitMembership(Map<String, dynamic> data) async {
    final response = await _dio.post(ApiConstants.register, data: data);
    return response.data['enrollment_id'] as String;
  }

  @override
  Future<UploadedDocumentModel> uploadDocument({
    required String documentName,
    required String documentNumber,
    required String filePath,
  }) async {
    final formData = FormData.fromMap({
      'document_name': documentName,
      'document_number': documentNumber,
      'file': await MultipartFile.fromFile(filePath),
    });
    final response = await _dio.post(
      ApiConstants.uploadDocument,
      data: formData,
    );
    return UploadedDocumentModel.fromJson(
      response.data as Map<String, dynamic>,
    );
  }

  @override
  Future<bool> confirmRegistration({required String enrollmentId}) async {
    await _dio.post(
      ApiConstants.confirmRegistration,
      data: {'enrollment_id': enrollmentId},
    );
    return true;
  }
}

// ─────────────────────────────────────────
// MASTERS REMOTE DATA SOURCE
// ─────────────────────────────────────────

abstract class MastersRemoteDataSource {
  Future<List<MasterItemModel>> getDistricts();
  Future<List<MasterItemModel>> getBlocks({required String districtId});
  Future<List<MasterItemModel>> getGramPanchayats({required String blockId});
  Future<List<MasterItemModel>> getSocieties({
    required String blockId,
    required String categoryId,
    required String typeId,
  });
  Future<List<MasterItemModel>> getSocietyCategories();
  Future<List<MasterItemModel>> getSocietyTypes({required String categoryId});
}

class MastersRemoteDataSourceImpl implements MastersRemoteDataSource {
  final Dio _dio;
  MastersRemoteDataSourceImpl({required Dio dio}) : _dio = dio;

  List<MasterItemModel> _parseList(Response response) {
    final data = response.data as List;
    return data
        .map((e) => MasterItemModel.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  @override
  Future<List<MasterItemModel>> getDistricts() async {
    final response = await _dio.get(ApiConstants.districts);
    return _parseList(response);
  }

  @override
  Future<List<MasterItemModel>> getBlocks({required String districtId}) async {
    final response = await _dio.get(
      ApiConstants.blocks,
      queryParameters: {'district_id': districtId},
    );
    return _parseList(response);
  }

  @override
  Future<List<MasterItemModel>> getGramPanchayats({
    required String blockId,
  }) async {
    final response = await _dio.get(
      ApiConstants.gramPanchayats,
      queryParameters: {'block_id': blockId},
    );
    return _parseList(response);
  }

  @override
  Future<List<MasterItemModel>> getSocieties({
    required String blockId,
    required String categoryId,
    required String typeId,
  }) async {
    final response = await _dio.get(
      ApiConstants.societies,
      queryParameters: {
        'block_id': blockId,
        'category_id': categoryId,
        'type_id': typeId,
      },
    );
    return _parseList(response);
  }

  @override
  Future<List<MasterItemModel>> getSocietyCategories() async {
    final response = await _dio.get(ApiConstants.societyCategories);
    return _parseList(response);
  }

  @override
  Future<List<MasterItemModel>> getSocietyTypes({
    required String categoryId,
  }) async {
    final response = await _dio.get(
      ApiConstants.societyTypes,
      queryParameters: {'category_id': categoryId},
    );
    return _parseList(response);
  }
}
