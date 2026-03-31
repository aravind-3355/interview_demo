import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../core/errors/failures.dart';
import '../../core/network/api_client.dart';
import '../../domain/entities/entities.dart';
import '../../domain/repositories/auth_repository.dart';
import '../../domain/repositories/membership_repository.dart';
import '../datasources/datasources.dart';
import '../models/models.dart';

// ─────────────────────────────────────────
// AUTH REPOSITORY IMPLEMENTATION
// ─────────────────────────────────────────

class AuthRepositoryImpl implements AuthRepository {
  final AuthRemoteDataSource _remoteDataSource;
  final FlutterSecureStorage _secureStorage;
  final SharedPreferences _sharedPrefs;

  AuthRepositoryImpl({
    required AuthRemoteDataSource remoteDataSource,
    required FlutterSecureStorage secureStorage,
    required SharedPreferences sharedPrefs,
  }) : _remoteDataSource = remoteDataSource,
       _secureStorage = secureStorage,
       _sharedPrefs = sharedPrefs;

  @override
  Future<Either<Failure, UserSession>> login({
    required String credential,
    required String password,
    required String captcha,
  }) async {
    try {
      final session = await _remoteDataSource.login(
        credential: credential,
        password: password,
        captcha: captcha,
      );
      await _persistSession(session);
      return Right(session);
    } on DioException catch (e) {
      return Left(DioErrorMapper.map(e));
    } catch (_) {
      return const Left(UnexpectedFailure());
    }
  }

  @override
  Future<Either<Failure, bool>> sendOtp({required String mobile}) async {
    try {
      final result = await _remoteDataSource.sendOtp(mobile: mobile);
      return Right(result);
    } on DioException catch (e) {
      return Left(DioErrorMapper.map(e));
    } catch (_) {
      return const Left(UnexpectedFailure());
    }
  }

  @override
  Future<Either<Failure, UserSession>> verifyOtp({
    required String mobile,
    required String otp,
  }) async {
    try {
      final session = await _remoteDataSource.verifyOtp(
        mobile: mobile,
        otp: otp,
      );
      await _persistSession(session);
      return Right(session);
    } on DioException catch (e) {
      return Left(DioErrorMapper.map(e));
    } catch (_) {
      return const Left(UnexpectedFailure());
    }
  }

  @override
  Future<Either<Failure, bool>> logout() async {
    await _secureStorage.deleteAll();
    await _sharedPrefs.clear();
    return const Right(true);
  }

  Future<void> _persistSession(UserSessionModel session) async {
    // await _secureStorage.write(key: StorageKeys.authToken, value: session.accessToken);
    // await _secureStorage.write(key: StorageKeys.refreshToken, value: session.refreshToken);
    // await _sharedPrefs.setString(StorageKeys.userId, session.userId);
    // await _sharedPrefs.setString(StorageKeys.userMobile, session.mobile);
  }
}

// ─────────────────────────────────────────
// MEMBERSHIP REPOSITORY IMPLEMENTATION
// ─────────────────────────────────────────

class MembershipRepositoryImpl implements MembershipRepository {
  final MembershipRemoteDataSource _remoteDataSource;
  MembershipRepositoryImpl({
    required MembershipRemoteDataSource remoteDataSource,
  }) : _remoteDataSource = remoteDataSource;

  @override
  Future<Either<Failure, String>> submitMembership(
    MembershipEnrollment enrollment,
  ) async {
    try {
      final data = _enrollmentToJson(enrollment);
      final enrollmentId = await _remoteDataSource.submitMembership(data);
      return Right(enrollmentId);
    } on DioException catch (e) {
      return Left(DioErrorMapper.map(e));
    } catch (_) {
      return const Left(UnexpectedFailure());
    }
  }

  @override
  Future<Either<Failure, UploadedDocument>> uploadDocument(
    UploadedDocument document,
  ) async {
    try {
      final result = await _remoteDataSource.uploadDocument(
        documentName: document.documentName,
        documentNumber: document.documentNumber,
        filePath: document.filePath,
      );
      return Right(result);
    } on DioException catch (e) {
      return Left(DioErrorMapper.map(e));
    } catch (_) {
      return const Left(UnexpectedFailure());
    }
  }

  @override
  Future<Either<Failure, bool>> confirmRegistration({
    required String enrollmentId,
  }) async {
    try {
      final result = await _remoteDataSource.confirmRegistration(
        enrollmentId: enrollmentId,
      );
      return Right(result);
    } on DioException catch (e) {
      return Left(DioErrorMapper.map(e));
    } catch (_) {
      return const Left(UnexpectedFailure());
    }
  }

  @override
  Future<Either<Failure, MembershipEnrollment>> getPreview({
    required String enrollmentId,
  }) async {
    // Placeholder - implement with actual API
    return const Left(UnexpectedFailure());
  }

  Map<String, dynamic> _enrollmentToJson(MembershipEnrollment e) {
    return {
      'society_details': SocietyDetailsModel.fromEntity(
        e.societyDetails,
      ).toJson(),
      'kyc_details': KycDetailsModel.fromEntity(e.kycDetails).toJson(),
      'permanent_address': AddressModel.fromEntity(e.permanentAddress).toJson(),
      'current_address': AddressModel.fromEntity(e.currentAddress).toJson(),
      'documents': e.documents
          .map((d) => UploadedDocumentModel.fromEntity(d).toJson())
          .toList(),
    };
  }
}

// ─────────────────────────────────────────
// MASTERS REPOSITORY IMPLEMENTATION
// ─────────────────────────────────────────

class MastersRepositoryImpl implements MastersRepository {
  final MastersRemoteDataSource _remoteDataSource;
  MastersRepositoryImpl({required MastersRemoteDataSource remoteDataSource})
    : _remoteDataSource = remoteDataSource;

  Future<Either<Failure, List<MasterItem>>> _fetch(
    Future<List<MasterItemModel>> Function() call,
  ) async {
    try {
      final result = await call();
      return Right(result);
    } on DioException catch (e) {
      return Left(DioErrorMapper.map(e));
    } catch (_) {
      return const Left(UnexpectedFailure());
    }
  }

  @override
  Future<Either<Failure, List<MasterItem>>> getDistricts() =>
      _fetch(_remoteDataSource.getDistricts);

  @override
  Future<Either<Failure, List<MasterItem>>> getBlocks({
    required String districtId,
  }) => _fetch(() => _remoteDataSource.getBlocks(districtId: districtId));

  @override
  Future<Either<Failure, List<MasterItem>>> getGramPanchayats({
    required String blockId,
  }) => _fetch(() => _remoteDataSource.getGramPanchayats(blockId: blockId));

  @override
  Future<Either<Failure, List<MasterItem>>> getSocieties({
    required String blockId,
    required String categoryId,
    required String typeId,
  }) => _fetch(
    () => _remoteDataSource.getSocieties(
      blockId: blockId,
      categoryId: categoryId,
      typeId: typeId,
    ),
  );

  @override
  Future<Either<Failure, List<MasterItem>>> getSocietyCategories() =>
      _fetch(_remoteDataSource.getSocietyCategories);

  @override
  Future<Either<Failure, List<MasterItem>>> getSocietyTypes({
    required String categoryId,
  }) => _fetch(() => _remoteDataSource.getSocietyTypes(categoryId: categoryId));
}
