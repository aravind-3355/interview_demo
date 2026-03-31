import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../domain/entities/entities.dart';
import '../../../bloc/membership/membership_bloc.dart';
import '../../../widgets/widgets.dart';

/// Step 2: KYC Details.
/// Collects applicant info, DOB, gender, category, mobile, email,
/// photo upload, and Aadhaar number.
class KycDetailsStep extends StatefulWidget {
  final VoidCallback onNext;
  final VoidCallback onBack;

  const KycDetailsStep({super.key, required this.onNext, required this.onBack});

  @override
  State<KycDetailsStep> createState() => _KycDetailsStepState();
}

class _KycDetailsStepState extends State<KycDetailsStep> {
  final _formKey = GlobalKey<FormState>();

  final _nameController = TextEditingController();
  final _fatherNameController = TextEditingController();
  final _mobileController = TextEditingController();
  final _emailController = TextEditingController();
  final _aadhaarController = TextEditingController();
  final _dobController = TextEditingController();

  String? _selectedApplicantType;
  String? _selectedAge;
  String? _selectedGender;
  String? _selectedCategory;
  String? _photoPath;
  DateTime? _selectedDob;

  final _applicantTypes = ['Individual', 'Joint', 'Institution'];
  final _genders = ['Male', 'Female', 'Other'];
  final _categories = ['General', 'OBC', 'SC', 'ST', 'EWS'];

  List<String> get _ages => List.generate(83, (i) => '${i + 18}');

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: DateTime(1994),
      firstDate: DateTime(1920),
      lastDate: DateTime.now().subtract(const Duration(days: 365 * 18)),
      builder: (ctx, child) => Theme(
        data: Theme.of(ctx).copyWith(
          colorScheme: const ColorScheme.light(primary: AppColors.primary),
        ),
        child: child!,
      ),
    );
    if (picked != null) {
      setState(() {
        _selectedDob = picked;
        _dobController.text = DateFormat('dd/MM/yyyy').format(picked);
        final age = DateTime.now().year - picked.year;
        _selectedAge = '$age';
      });
    }
  }

  Future<void> _pickPhoto() async {
    final picker = ImagePicker();
    final file = await picker.pickImage(
      source: ImageSource.gallery,
      imageQuality: 80,
    );
    if (file != null) setState(() => _photoPath = file.path);
  }

  void _onNext() {
    if (!_formKey.currentState!.validate()) return;
    context.read<MembershipBloc>().add(
          KycDetailsUpdated(
            KycDetails(
              applicantType: _selectedApplicantType!,
              applicantName: _nameController.text.trim(),
              fatherSpouseName: _fatherNameController.text.trim(),
              dateOfBirth: _selectedDob!,
              age: int.parse(_selectedAge!),
              gender: _selectedGender!,
              category: _selectedCategory!,
              mobile: _mobileController.text.trim(),
              email: _emailController.text.trim(),
              photoPath: _photoPath ?? '',
              aadhaarNumber: _aadhaarController.text.trim(),
            ),
          ),
        );
    widget.onNext();
  }

  @override
  void dispose() {
    _nameController.dispose();
    _fatherNameController.dispose();
    _mobileController.dispose();
    _emailController.dispose();
    _aadhaarController.dispose();
    _dobController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Form(
      key: _formKey,
      child: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
              child: SectionCard(
                child: Column(
                  children: [
                    // Applicant Type
                    AppDropdown<String>(
                      label: AppStrings.typeOfApplicant,
                      required: true,
                      items: _applicantTypes,
                      value: _selectedApplicantType,
                      itemLabel: (i) => i,
                      onChanged: (v) => setState(() => _selectedApplicantType = v),
                      validator: (v) => v == null ? AppStrings.requiredField : null,
                    ),
                    const SizedBox(height: AppSpacing.md),

                    // Applicant Name
                    AppTextField(
                      label: AppStrings.applicantName,
                      required: true,
                      controller: _nameController,
                      hintText: 'Enter Applicant Name',
                      validator: (v) => v!.isEmpty ? AppStrings.requiredField : null,
                    ),
                    const SizedBox(height: AppSpacing.md),

                    // Father/Spouse Name
                    AppTextField(
                      label: AppStrings.fatherSpouseName,
                      required: true,
                      controller: _fatherNameController,
                      hintText: "Enter Father's/Spouse Name",
                      validator: (v) => v!.isEmpty ? AppStrings.requiredField : null,
                    ),
                    const SizedBox(height: AppSpacing.md),

                    // Date of Birth
                    AppTextField(
                      label: AppStrings.dateOfBirth,
                      required: true,
                      controller: _dobController,
                      hintText: 'dd/mm/yyyy',
                      readOnly: true,
                      onTap: _pickDate,
                      suffixIcon: const Icon(Icons.calendar_today_outlined,
                          color: AppColors.textSecondary, size: 20),
                      validator: (v) => v!.isEmpty ? AppStrings.requiredField : null,
                    ),
                    const SizedBox(height: AppSpacing.md),

                    // Age
                    AppDropdown<String>(
                      label: AppStrings.age,
                      required: true,
                      items: _ages,
                      value: _selectedAge,
                      itemLabel: (i) => i,
                      onChanged: (v) => setState(() => _selectedAge = v),
                      validator: (v) => v == null ? AppStrings.requiredField : null,
                    ),
                    const SizedBox(height: AppSpacing.md),

                    // Gender
                    AppDropdown<String>(
                      label: AppStrings.gender,
                      required: true,
                      items: _genders,
                      value: _selectedGender,
                      itemLabel: (i) => i,
                      onChanged: (v) => setState(() => _selectedGender = v),
                      validator: (v) => v == null ? AppStrings.requiredField : null,
                    ),
                    const SizedBox(height: AppSpacing.md),

                    // Category
                    AppDropdown<String>(
                      label: AppStrings.category,
                      required: true,
                      items: _categories,
                      value: _selectedCategory,
                      itemLabel: (i) => i,
                      onChanged: (v) => setState(() => _selectedCategory = v),
                      validator: (v) => v == null ? AppStrings.requiredField : null,
                    ),
                    const SizedBox(height: AppSpacing.md),

                    // Mobile
                    AppTextField(
                      label: AppStrings.mobileNumber,
                      required: true,
                      controller: _mobileController,
                      keyboardType: TextInputType.phone,
                      inputFormatters: [
                        FilteringTextInputFormatter.digitsOnly,
                        LengthLimitingTextInputFormatter(10),
                      ],
                      prefixWidget: const Text('+91  |  ', style: AppTextStyles.bodyMedium),
                      hintText: '0000000000',
                      validator: (v) {
                        if (v == null || v.isEmpty) return AppStrings.requiredField;
                        if (v.length != 10) return AppStrings.validMobileError;
                        return null;
                      },
                    ),
                    const SizedBox(height: AppSpacing.md),

                    // Email
                    AppTextField(
                      label: AppStrings.emailId,
                      required: true,
                      controller: _emailController,
                      keyboardType: TextInputType.emailAddress,
                      hintText: 'Enter Email ID',
                      validator: (v) {
                        if (v!.isEmpty) return AppStrings.requiredField;
                        if (!RegExp(r'^[\w.-]+@[\w-]+\.\w+$').hasMatch(v)) {
                          return AppStrings.invalidEmail;
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: AppSpacing.md),

                    // Photo Upload
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        RichText(
                          text: const TextSpan(children: [
                            TextSpan(text: AppStrings.photo, style: AppTextStyles.label),
                            TextSpan(
                              text: ' *',
                              style: TextStyle(
                                  color: AppColors.error,
                                  fontWeight: FontWeight.w600),
                            ),
                          ]),
                        ),
                        const SizedBox(height: 6),
                        GestureDetector(
                          onTap: _pickPhoto,
                          child: Container(
                            height: 52,
                            decoration: BoxDecoration(
                              border: Border.all(color: AppColors.border),
                              borderRadius: BorderRadius.circular(AppRadius.sm),
                              color: AppColors.surface,
                            ),
                            child: Row(
                              children: [
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 16, vertical: 14),
                                  decoration: BoxDecoration(
                                    border: const Border(
                                        right: BorderSide(color: AppColors.border)),
                                    color: AppColors.disabled,
                                    borderRadius: const BorderRadius.only(
                                      topLeft: Radius.circular(AppRadius.sm),
                                      bottomLeft: Radius.circular(AppRadius.sm),
                                    ),
                                  ),
                                  child: const Text(AppStrings.chooseFile,
                                      style: AppTextStyles.bodyMedium),
                                ),
                                const SizedBox(width: 12),
                                Text(
                                  _photoPath?.split('/').last ?? AppStrings.noFileChosen,
                                  style: AppTextStyles.body
                                      .copyWith(color: AppColors.textHint),
                                ),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(height: 4),
                        const Text(
                          AppStrings.photoNote,
                          style: TextStyle(
                              fontSize: 11,
                              color: AppColors.error,
                              fontStyle: FontStyle.italic),
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.md),

                    // Aadhaar
                    AppTextField(
                      label: AppStrings.aadhaarNumber,
                      required: true,
                      controller: _aadhaarController,
                      keyboardType: TextInputType.number,
                      inputFormatters: [
                        FilteringTextInputFormatter.digitsOnly,
                        LengthLimitingTextInputFormatter(12),
                      ],
                      hintText: 'Enter Aadhaar Number',
                      validator: (v) {
                        if (v!.isEmpty) return AppStrings.requiredField;
                        if (v.length != 12) return AppStrings.invalidAadhaar;
                        return null;
                      },
                    ),
                    const SizedBox(height: AppSpacing.sm),
                  ],
                ),
              ),
            ),
          ),
          // Bottom buttons
          Padding(
            padding: const EdgeInsets.all(AppSpacing.md),
            child: Row(
              children: [
                Expanded(
                  child: AppButton.secondary(
                    label: AppStrings.back,
                    onPressed: widget.onBack,
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: AppButton(label: AppStrings.next, onPressed: _onNext),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
