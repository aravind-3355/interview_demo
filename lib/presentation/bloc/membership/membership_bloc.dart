import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../domain/entities/entities.dart';
import '../../../domain/usecases/usecases.dart';

// ─────────────────────────────────────────
// EVENTS
// ─────────────────────────────────────────

abstract class MembershipEvent extends Equatable {
  const MembershipEvent();
  @override
  List<Object?> get props => [];
}

class SocietyDetailsUpdated extends MembershipEvent {
  final SocietyDetails details;
  const SocietyDetailsUpdated(this.details);
  @override
  List<Object?> get props => [details];
}

class KycDetailsUpdated extends MembershipEvent {
  final KycDetails details;
  const KycDetailsUpdated(this.details);
  @override
  List<Object?> get props => [details];
}

class AddressDetailsUpdated extends MembershipEvent {
  final Address permanentAddress;
  final Address currentAddress;
  const AddressDetailsUpdated({
    required this.permanentAddress,
    required this.currentAddress,
  });
  @override
  List<Object?> get props => [permanentAddress, currentAddress];
}

class DocumentAdded extends MembershipEvent {
  final UploadedDocument document;
  const DocumentAdded(this.document);
  @override
  List<Object?> get props => [document];
}

class DocumentRemoved extends MembershipEvent {
  final int index;
  const DocumentRemoved(this.index);
  @override
  List<Object?> get props => [index];
}

class DocumentUploadRequested extends MembershipEvent {
  final UploadedDocument document;
  final int index;
  const DocumentUploadRequested({required this.document, required this.index});
  @override
  List<Object?> get props => [document, index];
}

class MembershipSubmitRequested extends MembershipEvent {}

class ConfirmRegistrationRequested extends MembershipEvent {
  final String enrollmentId;
  const ConfirmRegistrationRequested({required this.enrollmentId});
  @override
  List<Object?> get props => [enrollmentId];
}

class MembershipReset extends MembershipEvent {}

// ─────────────────────────────────────────
// STATES
// ─────────────────────────────────────────

abstract class MembershipState extends Equatable {
  const MembershipState();
  @override
  List<Object?> get props => [];
}

class MembershipInitial extends MembershipState {}

class MembershipLoading extends MembershipState {}

/// Holds the in-progress form data across all steps.
class MembershipFormState extends MembershipState {
  final SocietyDetails? societyDetails;
  final KycDetails? kycDetails;
  final Address? permanentAddress;
  final Address? currentAddress;
  final List<UploadedDocument> documents;
  final int currentStep;

  const MembershipFormState({
    this.societyDetails,
    this.kycDetails,
    this.permanentAddress,
    this.currentAddress,
    this.documents = const [],
    this.currentStep = 0,
  });

  MembershipFormState copyWith({
    SocietyDetails? societyDetails,
    KycDetails? kycDetails,
    Address? permanentAddress,
    Address? currentAddress,
    List<UploadedDocument>? documents,
    int? currentStep,
  }) {
    return MembershipFormState(
      societyDetails: societyDetails ?? this.societyDetails,
      kycDetails: kycDetails ?? this.kycDetails,
      permanentAddress: permanentAddress ?? this.permanentAddress,
      currentAddress: currentAddress ?? this.currentAddress,
      documents: documents ?? this.documents,
      currentStep: currentStep ?? this.currentStep,
    );
  }

  @override
  List<Object?> get props => [
        societyDetails,
        kycDetails,
        permanentAddress,
        currentAddress,
        documents,
        currentStep,
      ];
}

/// Enrollment successfully submitted; holds the enrollment ID for confirmation.
class MembershipSubmitted extends MembershipState {
  final String enrollmentId;
  const MembershipSubmitted({required this.enrollmentId});
  @override
  List<Object?> get props => [enrollmentId];
}

/// Document upload progress for a specific index.
class DocumentUploading extends MembershipFormState {
  final int uploadingIndex;
  const DocumentUploading({
    required super.documents,
    required this.uploadingIndex,
    super.societyDetails,
    super.kycDetails,
    super.permanentAddress,
    super.currentAddress,
    super.currentStep,
  });
  @override
  List<Object?> get props => [...super.props, uploadingIndex];
}

class MembershipConfirmed extends MembershipState {}

class MembershipFailureState extends MembershipState {
  final String message;
  const MembershipFailureState({required this.message});
  @override
  List<Object?> get props => [message];
}

// ─────────────────────────────────────────
// BLOC
// ─────────────────────────────────────────

/// Manages the multi-step membership enrollment form.
/// Steps: Society Details → KYC → Address → Upload Docs → Confirm
class MembershipBloc extends Bloc<MembershipEvent, MembershipState> {
  final SubmitMembershipUseCase _submitMembershipUseCase;
  final UploadDocumentUseCase _uploadDocumentUseCase;
  final ConfirmRegistrationUseCase _confirmRegistrationUseCase;

  MembershipBloc({
    required SubmitMembershipUseCase submitMembershipUseCase,
    required UploadDocumentUseCase uploadDocumentUseCase,
    required ConfirmRegistrationUseCase confirmRegistrationUseCase,
  })  : _submitMembershipUseCase = submitMembershipUseCase,
        _uploadDocumentUseCase = uploadDocumentUseCase,
        _confirmRegistrationUseCase = confirmRegistrationUseCase,
        super(const MembershipFormState()) {
    on<SocietyDetailsUpdated>(_onSocietyDetailsUpdated);
    on<KycDetailsUpdated>(_onKycDetailsUpdated);
    on<AddressDetailsUpdated>(_onAddressDetailsUpdated);
    on<DocumentAdded>(_onDocumentAdded);
    on<DocumentRemoved>(_onDocumentRemoved);
    on<DocumentUploadRequested>(_onDocumentUploadRequested);
    on<MembershipSubmitRequested>(_onMembershipSubmitRequested);
    on<ConfirmRegistrationRequested>(_onConfirmRegistrationRequested);
    on<MembershipReset>((_,emit) => emit(const MembershipFormState()));
  }

  MembershipFormState get _currentForm =>
      state is MembershipFormState ? state as MembershipFormState : const MembershipFormState();

  void _onSocietyDetailsUpdated(SocietyDetailsUpdated event, Emitter<MembershipState> emit) {
    emit(_currentForm.copyWith(societyDetails: event.details, currentStep: 1));
  }

  void _onKycDetailsUpdated(KycDetailsUpdated event, Emitter<MembershipState> emit) {
    emit(_currentForm.copyWith(kycDetails: event.details, currentStep: 2));
  }

  void _onAddressDetailsUpdated(AddressDetailsUpdated event, Emitter<MembershipState> emit) {
    emit(_currentForm.copyWith(
      permanentAddress: event.permanentAddress,
      currentAddress: event.currentAddress,
      currentStep: 3,
    ));
  }

  void _onDocumentAdded(DocumentAdded event, Emitter<MembershipState> emit) {
    final docs = List<UploadedDocument>.from(_currentForm.documents)..add(event.document);
    emit(_currentForm.copyWith(documents: docs));
  }

  void _onDocumentRemoved(DocumentRemoved event, Emitter<MembershipState> emit) {
    final docs = List<UploadedDocument>.from(_currentForm.documents)..removeAt(event.index);
    emit(_currentForm.copyWith(documents: docs));
  }

  Future<void> _onDocumentUploadRequested(
    DocumentUploadRequested event,
    Emitter<MembershipState> emit,
  ) async {
    final form = _currentForm;
    emit(DocumentUploading(
      documents: form.documents,
      uploadingIndex: event.index,
      societyDetails: form.societyDetails,
      kycDetails: form.kycDetails,
      permanentAddress: form.permanentAddress,
      currentAddress: form.currentAddress,
      currentStep: form.currentStep,
    ));

    final result = await _uploadDocumentUseCase(event.document);
    result.fold(
      (failure) => emit(MembershipFailureState(message: failure.message)),
      (uploaded) {
        final docs = List<UploadedDocument>.from(form.documents);
        docs[event.index] = uploaded;
        emit(form.copyWith(documents: docs));
      },
    );
  }

  Future<void> _onMembershipSubmitRequested(
    MembershipSubmitRequested event,
    Emitter<MembershipState> emit,
  ) async {
    final form = _currentForm;
    if (form.societyDetails == null ||
        form.kycDetails == null ||
        form.permanentAddress == null ||
        form.currentAddress == null) {
      emit(const MembershipFailureState(message: 'Please complete all steps before submitting.'));
      return;
    }

    emit(MembershipLoading());
    final enrollment = MembershipEnrollment(
      societyDetails: form.societyDetails!,
      kycDetails: form.kycDetails!,
      permanentAddress: form.permanentAddress!,
      currentAddress: form.currentAddress!,
      documents: form.documents,
    );

    final result = await _submitMembershipUseCase(enrollment);
    result.fold(
      (failure) => emit(MembershipFailureState(message: failure.message)),
      (enrollmentId) => emit(MembershipSubmitted(enrollmentId: enrollmentId)),
    );
  }

  Future<void> _onConfirmRegistrationRequested(
    ConfirmRegistrationRequested event,
    Emitter<MembershipState> emit,
  ) async {
    emit(MembershipLoading());
    final result = await _confirmRegistrationUseCase(
      ConfirmParams(enrollmentId: event.enrollmentId),
    );
    result.fold(
      (failure) => emit(MembershipFailureState(message: failure.message)),
      (_) => emit(MembershipConfirmed()),
    );
  }
}
