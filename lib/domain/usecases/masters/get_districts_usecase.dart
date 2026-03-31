import 'package:dartz/dartz.dart';
import '../../../core/errors/failures.dart';
import '../../entities/entities.dart';
import '../../repositories/membership_repository.dart';

// Individual master use case files (barrel-exported from usecases.dart)

class GetDistrictsUseCase {
  final MastersRepository _repository;
  GetDistrictsUseCase(this._repository);
  Future<Either<Failure, List<MasterItem>>> call() =>
      _repository.getDistricts();
}

class GetBlocksUseCase {
  final MastersRepository _repository;
  GetBlocksUseCase(this._repository);
  Future<Either<Failure, List<MasterItem>>> call(String districtId) =>
      _repository.getBlocks(districtId: districtId);
}

class GetGramPanchayatsUseCase {
  final MastersRepository _repository;
  GetGramPanchayatsUseCase(this._repository);
  Future<Either<Failure, List<MasterItem>>> call(String blockId) =>
      _repository.getGramPanchayats(blockId: blockId);
}

class GetSocietiesUseCase {
  final MastersRepository _repository;
  GetSocietiesUseCase(this._repository);
  Future<Either<Failure, List<MasterItem>>> call({
    required String blockId,
    required String categoryId,
    required String typeId,
  }) => _repository.getSocieties(
    blockId: blockId,
    categoryId: categoryId,
    typeId: typeId,
  );
}

class GetSocietyCategoriesUseCase {
  final MastersRepository _repository;
  GetSocietyCategoriesUseCase(this._repository);
  Future<Either<Failure, List<MasterItem>>> call() =>
      _repository.getSocietyCategories();
}

class GetSocietyTypesUseCase {
  final MastersRepository _repository;
  GetSocietyTypesUseCase(this._repository);
  Future<Either<Failure, List<MasterItem>>> call(String categoryId) =>
      _repository.getSocietyTypes(categoryId: categoryId);
}
