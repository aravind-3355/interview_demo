import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../domain/entities/entities.dart';
import '../../../domain/usecases/masters/get_districts_usecase.dart';

// ─────────────────────────────────────────
// EVENTS
// ─────────────────────────────────────────

abstract class MastersEvent extends Equatable {
  const MastersEvent();
  @override
  List<Object?> get props => [];
}

class LoadDistricts extends MastersEvent {}

class LoadBlocks extends MastersEvent {
  final String districtId;
  const LoadBlocks(this.districtId);
  @override
  List<Object?> get props => [districtId];
}

class LoadGramPanchayats extends MastersEvent {
  final String blockId;
  const LoadGramPanchayats(this.blockId);
  @override
  List<Object?> get props => [blockId];
}

class LoadSocieties extends MastersEvent {
  final String blockId;
  final String categoryId;
  final String typeId;
  const LoadSocieties({required this.blockId, required this.categoryId, required this.typeId});
  @override
  List<Object?> get props => [blockId, categoryId, typeId];
}

// ─────────────────────────────────────────
// STATES
// ─────────────────────────────────────────

abstract class MastersState extends Equatable {
  const MastersState();
  @override
  List<Object?> get props => [];
}

class MastersInitial extends MastersState {}

class MastersLoading extends MastersState {}

/// Holds all loaded master data lists.
class MastersLoaded extends MastersState {
  final List<MasterItem> districts;
  final List<MasterItem> blocks;
  final List<MasterItem> gramPanchayats;
  final List<MasterItem> societies;
  final List<MasterItem> societyCategories;
  final List<MasterItem> societyTypes;

  const MastersLoaded({
    this.districts = const [],
    this.blocks = const [],
    this.gramPanchayats = const [],
    this.societies = const [],
    this.societyCategories = const [],
    this.societyTypes = const [],
  });

  MastersLoaded copyWith({
    List<MasterItem>? districts,
    List<MasterItem>? blocks,
    List<MasterItem>? gramPanchayats,
    List<MasterItem>? societies,
    List<MasterItem>? societyCategories,
    List<MasterItem>? societyTypes,
  }) {
    return MastersLoaded(
      districts: districts ?? this.districts,
      blocks: blocks ?? this.blocks,
      gramPanchayats: gramPanchayats ?? this.gramPanchayats,
      societies: societies ?? this.societies,
      societyCategories: societyCategories ?? this.societyCategories,
      societyTypes: societyTypes ?? this.societyTypes,
    );
  }

  @override
  List<Object?> get props => [districts, blocks, gramPanchayats, societies, societyCategories, societyTypes];
}

class MastersError extends MastersState {
  final String message;
  const MastersError(this.message);
  @override
  List<Object?> get props => [message];
}

// ─────────────────────────────────────────
// BLOC
// ─────────────────────────────────────────

/// Fetches and caches master/dropdown data (districts, blocks, etc.)
class MastersBloc extends Bloc<MastersEvent, MastersState> {
  final GetDistrictsUseCase _getDistrictsUseCase;
  final GetBlocksUseCase _getBlocksUseCase;
  final GetGramPanchayatsUseCase _getGramPanchayatsUseCase;
  final GetSocietiesUseCase _getSocietiesUseCase;

  MastersBloc({
    required GetDistrictsUseCase getDistrictsUseCase,
    required GetBlocksUseCase getBlocksUseCase,
    required GetGramPanchayatsUseCase getGramPanchayatsUseCase,
    required GetSocietiesUseCase getSocietiesUseCase,
  })  : _getDistrictsUseCase = getDistrictsUseCase,
        _getBlocksUseCase = getBlocksUseCase,
        _getGramPanchayatsUseCase = getGramPanchayatsUseCase,
        _getSocietiesUseCase = getSocietiesUseCase,
        super(MastersInitial()) {
    on<LoadDistricts>(_onLoadDistricts);
    on<LoadBlocks>(_onLoadBlocks);
    on<LoadGramPanchayats>(_onLoadGramPanchayats);
    on<LoadSocieties>(_onLoadSocieties);
  }

  MastersLoaded get _current =>
      state is MastersLoaded ? state as MastersLoaded : const MastersLoaded();

  Future<void> _onLoadDistricts(LoadDistricts event, Emitter<MastersState> emit) async {
    emit(MastersLoading());
    final result = await _getDistrictsUseCase();
    result.fold(
      (f) => emit(MastersError(f.message)),
      (data) => emit(_current.copyWith(districts: data)),
    );
  }

  Future<void> _onLoadBlocks(LoadBlocks event, Emitter<MastersState> emit) async {
    final result = await _getBlocksUseCase(event.districtId);
    result.fold(
      (f) => emit(MastersError(f.message)),
      (data) => emit(_current.copyWith(blocks: data, gramPanchayats: [], societies: [])),
    );
  }

  Future<void> _onLoadGramPanchayats(LoadGramPanchayats event, Emitter<MastersState> emit) async {
    final result = await _getGramPanchayatsUseCase(event.blockId);
    result.fold(
      (f) => emit(MastersError(f.message)),
      (data) => emit(_current.copyWith(gramPanchayats: data)),
    );
  }

  Future<void> _onLoadSocieties(LoadSocieties event, Emitter<MastersState> emit) async {
    final result = await _getSocietiesUseCase(
      blockId: event.blockId,
      categoryId: event.categoryId,
      typeId: event.typeId,
    );
    result.fold(
      (f) => emit(MastersError(f.message)),
      (data) => emit(_current.copyWith(societies: data)),
    );
  }
}
