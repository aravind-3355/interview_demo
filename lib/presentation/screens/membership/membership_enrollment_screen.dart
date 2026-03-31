import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../core/constants/app_constants.dart';
import '../../bloc/membership/membership_bloc.dart';
import '../../bloc/masters/masters_bloc.dart';
import '../../widgets/widgets.dart';
import 'steps/society_details_step.dart';
import 'steps/kyc_details_step.dart';
import 'steps/address_details_step.dart';
import 'steps/upload_documents_step.dart';
import 'steps/confirmation_step.dart';

/// Root screen for membership enrollment.
/// Manages a 5-step multi-page form:
///   0: Society Details
///   1: KYC Details
///   2: Address Details
///   3: Upload Documents
///   4: Confirmation Registration
class MembershipEnrollmentScreen extends StatefulWidget {
  static const routeName = '/membership-enrollment';
  const MembershipEnrollmentScreen({super.key});

  @override
  State<MembershipEnrollmentScreen> createState() =>
      _MembershipEnrollmentScreenState();
}

class _MembershipEnrollmentScreenState extends State<MembershipEnrollmentScreen> {
  final PageController _pageController = PageController();

  static const _steps = [
    AppStrings.societyDetails,
    AppStrings.kycDetails,
    AppStrings.addressDetails,
    AppStrings.uploadDocuments,
    AppStrings.confirmRegistration,
  ];

  int _currentStep = 0;

  void _goToStep(int step) {
    setState(() => _currentStep = step);
    _pageController.animateToPage(
      step,
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeInOut,
    );
  }

  void _nextStep() => _goToStep((_currentStep + 1).clamp(0, _steps.length - 1));
  void _prevStep() => _goToStep((_currentStep - 1).clamp(0, _steps.length - 1));

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<MembershipBloc, MembershipState>(
      listener: (context, state) {
        if (state is MembershipFailureState) {
          showErrorSnackBar(context, state.message);
        } else if (state is MembershipFormState) {
          // Sync step from bloc state when needed
          if (state.currentStep != _currentStep && state.currentStep < _steps.length) {
            _goToStep(state.currentStep);
          }
        }
      },
      child: Scaffold(
        backgroundColor: AppColors.background,
        appBar: AppBar(
          backgroundColor: AppColors.background,
          elevation: 0,
          leading: IconButton(
            icon: const Icon(Icons.arrow_back_ios, color: AppColors.textPrimary, size: 20),
            onPressed: () {
              if (_currentStep == 0) {
                Navigator.of(context).pop();
              } else {
                _prevStep();
              }
            },
          ),
          title: const Text(
            'Membership Enrolment Details',
            style: AppTextStyles.heading3,
          ),
          actions: [
            if (_currentStep == 0)
              IconButton(
                icon: const Icon(Icons.edit_outlined, color: AppColors.textPrimary),
                onPressed: () {},
              ),
          ],
        ),
        body: Column(
          children: [
            const SizedBox(height: AppSpacing.sm),
            // Step Tab Bar
            StepTabBar(steps: _steps, currentStep: _currentStep),
            const SizedBox(height: AppSpacing.md),
            // Step Pages
            Expanded(
              child: PageView(
                controller: _pageController,
                physics: const NeverScrollableScrollPhysics(),
                children: [
                  SocietyDetailsStep(onNext: _nextStep),
                  KycDetailsStep(onNext: _nextStep, onBack: _prevStep),
                  AddressDetailsStep(onNext: _nextStep, onBack: _prevStep),
                  UploadDocumentsStep(onNext: _nextStep, onBack: _prevStep),
                  ConfirmationStep(onBack: _prevStep),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
