import 'package:dartz/dartz.dart';
import '../../core/errors/failures.dart';
import '../entities/entities.dart';

/// Contract for membership enrollment operations.
abstract class MembershipRepository {
  /// Submits the full membership enrollment form.
  Future<Either<Failure, String>> submitMembership(
    MembershipEnrollment enrollment,
  );

  /// Uploads a single document file. Returns the uploaded document URL.
  Future<Either<Failure, UploadedDocument>> uploadDocument(
    UploadedDocument document,
  );

  /// Confirms the enrollment after OTP verification.
  Future<Either<Failure, bool>> confirmRegistration({
    required String enrollmentId,
  });

  /// Fetches the preview/summary of the enrollment.
  Future<Either<Failure, MembershipEnrollment>> getPreview({
    required String enrollmentId,
  });
}

/// Contract for master data (dropdowns).
abstract class MastersRepository {
  Future<Either<Failure, List<MasterItem>>> getDistricts();
  Future<Either<Failure, List<MasterItem>>> getBlocks({
    required String districtId,
  });
  Future<Either<Failure, List<MasterItem>>> getGramPanchayats({
    required String blockId,
  });
  Future<Either<Failure, List<MasterItem>>> getSocieties({
    required String blockId,
    required String categoryId,
    required String typeId,
  });
  Future<Either<Failure, List<MasterItem>>> getSocietyCategories();
  Future<Either<Failure, List<MasterItem>>> getSocietyTypes({
    required String categoryId,
  });
}
