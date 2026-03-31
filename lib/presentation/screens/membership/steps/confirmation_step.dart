import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../bloc/membership/membership_bloc.dart';
import '../../../widgets/widgets.dart';

/// Step 5: Confirmation Registration.
/// Shows OTP-verified status with Preview and Confirm actions.
/// Also includes the full preview detail view (from the design's summary screen).
class ConfirmationStep extends StatefulWidget {
  final VoidCallback onBack;

  const ConfirmationStep({super.key, required this.onBack});

  @override
  State<ConfirmationStep> createState() => _ConfirmationStepState();
}

class _ConfirmationStepState extends State<ConfirmationStep> {
  bool _showPreview = false;

  @override
  Widget build(BuildContext context) {
    return BlocListener<MembershipBloc, MembershipState>(
      listener: (context, state) {
        if (state is MembershipConfirmed) {
          showSuccessDialog(
            context,
            title: 'Registration Confirmed!',
            subtitle: 'Your membership application has been submitted.',
          );
        } else if (state is MembershipFailureState) {
          showErrorSnackBar(context, state.message);
        } else if (state is MembershipSubmitted) {
          // Move to confirm step
        }
      },
      child: _showPreview ? _PreviewView(onBack: () => setState(() => _showPreview = false)) : _ConfirmView(
        onPreview: () => setState(() => _showPreview = true),
        onBack: widget.onBack,
      ),
    );
  }
}

/// The confirmation card view (OTP verified checkmark).
class _ConfirmView extends StatelessWidget {
  final VoidCallback onPreview;
  final VoidCallback onBack;

  const _ConfirmView({required this.onPreview, required this.onBack});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<MembershipBloc, MembershipState>(
      builder: (context, state) {
        final isLoading = state is MembershipLoading;

        return Padding(
          padding: const EdgeInsets.all(AppSpacing.md),
          child: Column(
            children: [
              SectionCard(
                child: Column(
                  children: [
                    const SizedBox(height: AppSpacing.lg),
                    // Animated checkmark
                    TweenAnimationBuilder<double>(
                      tween: Tween(begin: 0.0, end: 1.0),
                      duration: const Duration(milliseconds: 700),
                      curve: Curves.elasticOut,
                      builder: (_, value, child) =>
                          Transform.scale(scale: value, child: child),
                      child: Container(
                        width: 80,
                        height: 80,
                        decoration: const BoxDecoration(
                          shape: BoxShape.circle,
                          color: Color(0xFFE8F5E9),
                        ),
                        child: Center(
                          child: Container(
                            width: 64,
                            height: 64,
                            decoration: const BoxDecoration(
                              shape: BoxShape.circle,
                              color: AppColors.success,
                            ),
                            child: const Icon(Icons.check,
                                color: Colors.white, size: 32),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: AppSpacing.lg),
                    const Text(
                      AppStrings.confirmDetails,
                      style: AppTextStyles.heading2,
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    const Text(
                      AppStrings.otpVerifiedSuccess,
                      style: TextStyle(color: AppColors.textSecondary),
                    ),
                    const SizedBox(height: AppSpacing.xl),
                    Row(
                      children: [
                        Expanded(
                          child: AppButton.secondary(
                            label: AppStrings.preview,
                            onPressed: onPreview,
                          ),
                        ),
                        const SizedBox(width: AppSpacing.sm),
                        Expanded(
                          child: AppButton(
                            label: AppStrings.confirm,
                            isLoading: isLoading,
                            onPressed: isLoading
                                ? null
                                : () {
                                    context.read<MembershipBloc>().add(
                                          MembershipSubmitRequested(),
                                        );
                                  },
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.sm),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

/// Full preview / review of all submitted data.
class _PreviewView extends StatelessWidget {
  final VoidCallback onBack;

  const _PreviewView({required this.onBack});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<MembershipBloc, MembershipState>(
      builder: (context, state) {
        final form = state is MembershipFormState ? state : null;

        return Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // ── Society Details ──────────────────────────
                    if (form?.societyDetails != null) ...[
                      _SectionHeader(AppStrings.societyDetails),
                      SectionCard(
                        child: Column(
                          children: [
                            _PreviewGrid(items: [
                              _Item('Operation Location',
                                  form!.societyDetails!.operationLocation),
                              _Item('District', form.societyDetails!.districtId),
                              _Item('Block', form.societyDetails!.blockId),
                              _Item('Society Category',
                                  form.societyDetails!.societyCategoryId),
                              _Item('Society Type',
                                  form.societyDetails!.societyTypeId),
                              _Item('Society Name', form.societyDetails!.societyId),
                            ]),
                          ],
                        ),
                      ),
                      const SizedBox(height: AppSpacing.md),
                    ],

                    // ── KYC Details ──────────────────────────────
                    if (form?.kycDetails != null) ...[
                      _SectionHeader(AppStrings.kycDetails),
                      SectionCard(
                        child: Column(
                          children: [
                            _PreviewGrid(items: [
                              _Item('Application Type',
                                  form!.kycDetails!.applicantType),
                              _Item('Application Name',
                                  form.kycDetails!.applicantName),
                              _Item("Father's/Spouse Name",
                                  form.kycDetails!.fatherSpouseName),
                              _Item('Date of Birth',
                                  DateFormat('dd/MM/yyyy').format(form.kycDetails!.dateOfBirth)),
                              _Item('Age', '${form.kycDetails!.age}'),
                              _Item('Gender', form.kycDetails!.gender),
                              _Item('Category', form.kycDetails!.category),
                              _Item('Mobile', form.kycDetails!.mobile),
                              _Item('Email', form.kycDetails!.email),
                              _Item('Aadhaar', form.kycDetails!.aadhaarNumber),
                            ]),
                            if (form.kycDetails!.photoPath.isNotEmpty) ...[
                              const Divider(height: AppSpacing.md),
                              PreviewRow(
                                label: 'Photo',
                                value: form.kycDetails!.photoPath.split('/').last,
                                trailing: TextButton.icon(
                                  onPressed: () {},
                                  icon: const Icon(Icons.remove_red_eye_outlined,
                                      size: 16, color: AppColors.primary),
                                  label: const Text(AppStrings.view,
                                      style: TextStyle(color: AppColors.primary)),
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                      const SizedBox(height: AppSpacing.md),
                    ],

                    // ── Addresses ────────────────────────────────
                    if (form?.permanentAddress != null) ...[
                      _SectionHeader(AppStrings.permanentAddress),
                      SectionCard(
                        child: _PreviewGrid(items: [
                          _Item('District', form!.permanentAddress!.districtId),
                          _Item('Block', form.permanentAddress!.blockId),
                          _Item('Gram Panchayat',
                              form.permanentAddress!.gramPanchayatId),
                          _Item('Pin Code', form.permanentAddress!.pinCode),
                          _Item('Street/Landmark',
                              form.permanentAddress!.streetLandmark),
                        ]),
                      ),
                      const SizedBox(height: AppSpacing.md),
                    ],

                    if (form?.currentAddress != null) ...[
                      _SectionHeader(AppStrings.currentAddress),
                      SectionCard(
                        child: _PreviewGrid(items: [
                          _Item('District', form!.currentAddress!.districtId),
                          _Item('Block', form.currentAddress!.blockId),
                          _Item('Gram Panchayat',
                              form.currentAddress!.gramPanchayatId),
                          _Item('Pin Code', form.currentAddress!.pinCode),
                          _Item('Street/Landmark',
                              form.currentAddress!.streetLandmark),
                        ]),
                      ),
                      const SizedBox(height: AppSpacing.md),
                    ],

                    // ── Documents ────────────────────────────────
                    if (form != null && form.documents.isNotEmpty) ...[
                      _SectionHeader(AppStrings.uploadDocuments),
                      ...List.generate(form.documents.length, (i) {
                        final doc = form.documents[i];
                        return Padding(
                          padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                          child: SectionCard(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Document ${(i + 1).toString().padLeft(2, '0')}',
                                  style: AppTextStyles.sectionTitle,
                                ),
                                const SizedBox(height: AppSpacing.sm),
                                _PreviewGrid(items: [
                                  _Item('District', 'Khurda'),
                                  _Item('Block', 'Bhubaneswar'),
                                ]),
                                PreviewRow(
                                  label: 'Photo',
                                  value: doc.filePath.split('/').last,
                                  trailing: TextButton.icon(
                                    onPressed: () {},
                                    icon: const Icon(Icons.remove_red_eye_outlined,
                                        size: 16, color: AppColors.primary),
                                    label: const Text(AppStrings.view,
                                        style: TextStyle(color: AppColors.primary)),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        );
                      }),
                      const SizedBox(height: AppSpacing.sm),
                    ],

                    // Declaration
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: AppSpacing.md),
                      child: Text(
                        AppStrings.membershipDeclaration,
                        style: AppTextStyles.caption,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            // Bottom buttons
            Padding(
              padding: const EdgeInsets.all(AppSpacing.md),
              child: Row(
                children: [
                  Expanded(
                    child: AppButton.outline(
                        label: AppStrings.close, onPressed: onBack),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  Expanded(
                    child: AppButton(
                      label: AppStrings.confirm,
                      onPressed: () {
                        context.read<MembershipBloc>().add(MembershipSubmitRequested());
                      },
                    ),
                  ),
                ],
              ),
            ),
          ],
        );
      },
    );
  }
}

class _Item {
  final String label;
  final String value;
  const _Item(this.label, this.value);
}

class _PreviewGrid extends StatelessWidget {
  final List<_Item> items;
  const _PreviewGrid({required this.items});

  @override
  Widget build(BuildContext context) {
    return Wrap(
      children: items.map((item) {
        return SizedBox(
          width: (MediaQuery.of(context).size.width - 80) / 2,
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 6),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(item.label, style: AppTextStyles.caption),
                const SizedBox(height: 2),
                Text(item.value, style: AppTextStyles.bodyMedium),
              ],
            ),
          ),
        );
      }).toList(),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  final String title;
  const _SectionHeader(this.title);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.sm),
      child: Text(title, style: AppTextStyles.sectionTitle),
    );
  }
}
