import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../domain/entities/entities.dart';
import '../../../bloc/membership/membership_bloc.dart';
import '../../../bloc/masters/masters_bloc.dart';
import '../../../widgets/widgets.dart';

/// Step 3: Permanent and current address.
/// Includes "Same as Permanent Address" checkbox to auto-fill current address.
class AddressDetailsStep extends StatefulWidget {
  final VoidCallback onNext;
  final VoidCallback onBack;

  const AddressDetailsStep({super.key, required this.onNext, required this.onBack});

  @override
  State<AddressDetailsStep> createState() => _AddressDetailsStepState();
}

class _AddressDetailsStepState extends State<AddressDetailsStep> {
  final _formKey = GlobalKey<FormState>();
  bool _sameAsPermanent = false;

  // Permanent address state
  MasterItem? _permDistrict;
  MasterItem? _permBlock;
  MasterItem? _permGramPanchayat;
  final _permPinController = TextEditingController();
  final _permStreetController = TextEditingController();

  // Current address state
  MasterItem? _currDistrict;
  MasterItem? _currBlock;
  MasterItem? _currGramPanchayat;
  final _currPinController = TextEditingController();
  final _currStreetController = TextEditingController();

  // Master data local copies
  List<MasterItem> _permBlocks = [];
  List<MasterItem> _permGPs = [];
  List<MasterItem> _currBlocks = [];
  List<MasterItem> _currGPs = [];

  void _onSameAsPermanentChanged(bool? value) {
    setState(() {
      _sameAsPermanent = value ?? false;
      if (_sameAsPermanent) {
        _currDistrict = _permDistrict;
        _currBlock = _permBlock;
        _currGramPanchayat = _permGramPanchayat;
        _currPinController.text = _permPinController.text;
        _currStreetController.text = _permStreetController.text;
        _currBlocks = _permBlocks;
        _currGPs = _permGPs;
      }
    });
  }

  void _onNext() {
    if (!_formKey.currentState!.validate()) return;
    context.read<MembershipBloc>().add(
          AddressDetailsUpdated(
            permanentAddress: Address(
              districtId: _permDistrict!.id,
              blockId: _permBlock!.id,
              gramPanchayatId: _permGramPanchayat!.id,
              pinCode: _permPinController.text.trim(),
              streetLandmark: _permStreetController.text.trim(),
            ),
            currentAddress: Address(
              districtId: _currDistrict!.id,
              blockId: _currBlock!.id,
              gramPanchayatId: _currGramPanchayat!.id,
              pinCode: _currPinController.text.trim(),
              streetLandmark: _currStreetController.text.trim(),
            ),
          ),
        );
    widget.onNext();
  }

  @override
  void initState() {
    super.initState();
    context.read<MastersBloc>().add(LoadDistricts());
  }

  @override
  void dispose() {
    _permPinController.dispose();
    _permStreetController.dispose();
    _currPinController.dispose();
    _currStreetController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<MastersBloc, MastersState>(
      builder: (context, mastersState) {
        final masters = mastersState is MastersLoaded ? mastersState : const MastersLoaded();

        return Form(
          key: _formKey,
          child: Column(
            children: [
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
                  child: Column(
                    children: [
                      // Permanent Address Card
                      SectionCard(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(AppStrings.permanentAddress,
                                style: AppTextStyles.sectionTitle),
                            const SizedBox(height: AppSpacing.md),
                            _AddressForm(
                              districts: masters.districts,
                              selectedDistrict: _permDistrict,
                              blocks: _permBlocks,
                              selectedBlock: _permBlock,
                              gramPanchayats: _permGPs,
                              selectedGramPanchayat: _permGramPanchayat,
                              pinController: _permPinController,
                              streetController: _permStreetController,
                              onDistrictChanged: (v) {
                                setState(() {
                                  _permDistrict = v;
                                  _permBlock = null;
                                  _permGramPanchayat = null;
                                });
                                if (v != null) {
                                  context.read<MastersBloc>().add(LoadBlocks(v.id));
                                }
                              },
                              onBlockChanged: (v) {
                                setState(() {
                                  _permBlock = v;
                                  _permGramPanchayat = null;
                                });
                                if (v != null) {
                                  context.read<MastersBloc>().add(LoadGramPanchayats(v.id));
                                }
                              },
                              onGPChanged: (v) => setState(() => _permGramPanchayat = v),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: AppSpacing.md),

                      // Current Address Card
                      SectionCard(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(AppStrings.currentAddress,
                                style: AppTextStyles.sectionTitle.copyWith(
                                    color: AppColors.accent)),
                            const SizedBox(height: AppSpacing.sm),
                            Row(
                              children: [
                                Checkbox(
                                  value: _sameAsPermanent,
                                  onChanged: _onSameAsPermanentChanged,
                                  activeColor: AppColors.primary,
                                  materialTapTargetSize:
                                      MaterialTapTargetSize.shrinkWrap,
                                ),
                                const Text(AppStrings.sameAsPermanent,
                                    style: AppTextStyles.label),
                              ],
                            ),
                            const SizedBox(height: AppSpacing.md),
                            _AddressForm(
                              districts: masters.districts,
                              selectedDistrict: _currDistrict,
                              blocks: _currBlocks,
                              selectedBlock: _currBlock,
                              gramPanchayats: _currGPs,
                              selectedGramPanchayat: _currGramPanchayat,
                              pinController: _currPinController,
                              streetController: _currStreetController,
                              enabled: !_sameAsPermanent,
                              onDistrictChanged: (v) {
                                if (_sameAsPermanent) return;
                                setState(() {
                                  _currDistrict = v;
                                  _currBlock = null;
                                  _currGramPanchayat = null;
                                });
                              },
                              onBlockChanged: (v) {
                                if (_sameAsPermanent) return;
                                setState(() {
                                  _currBlock = v;
                                  _currGramPanchayat = null;
                                });
                              },
                              onGPChanged: (v) {
                                if (_sameAsPermanent) return;
                                setState(() => _currGramPanchayat = v);
                              },
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: AppSpacing.md),
                    ],
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(AppSpacing.md),
                child: Row(
                  children: [
                    Expanded(
                      child: AppButton.secondary(
                          label: AppStrings.back, onPressed: widget.onBack),
                    ),
                    const SizedBox(width: AppSpacing.sm),
                    Expanded(
                      child:
                          AppButton(label: AppStrings.next, onPressed: _onNext),
                    ),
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

/// Reusable address sub-form (used for both permanent and current).
class _AddressForm extends StatelessWidget {
  final List<MasterItem> districts;
  final MasterItem? selectedDistrict;
  final List<MasterItem> blocks;
  final MasterItem? selectedBlock;
  final List<MasterItem> gramPanchayats;
  final MasterItem? selectedGramPanchayat;
  final TextEditingController pinController;
  final TextEditingController streetController;
  final void Function(MasterItem?) onDistrictChanged;
  final void Function(MasterItem?) onBlockChanged;
  final void Function(MasterItem?) onGPChanged;
  final bool enabled;

  const _AddressForm({
    required this.districts,
    required this.selectedDistrict,
    required this.blocks,
    required this.selectedBlock,
    required this.gramPanchayats,
    required this.selectedGramPanchayat,
    required this.pinController,
    required this.streetController,
    required this.onDistrictChanged,
    required this.onBlockChanged,
    required this.onGPChanged,
    this.enabled = true,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        AppDropdown<MasterItem>(
          label: AppStrings.district,
          required: true,
          items: districts,
          value: selectedDistrict,
          itemLabel: (i) => i.name,
          enabled: enabled,
          onChanged: onDistrictChanged,
          validator: (v) => v == null ? AppStrings.requiredField : null,
        ),
        const SizedBox(height: AppSpacing.md),
        AppDropdown<MasterItem>(
          label: AppStrings.block,
          required: true,
          items: blocks,
          value: selectedBlock,
          itemLabel: (i) => i.name,
          enabled: enabled && selectedDistrict != null,
          onChanged: onBlockChanged,
          validator: (v) => v == null ? AppStrings.requiredField : null,
        ),
        const SizedBox(height: AppSpacing.md),
        AppDropdown<MasterItem>(
          label: AppStrings.gramPanchayat,
          required: true,
          items: gramPanchayats,
          value: selectedGramPanchayat,
          itemLabel: (i) => i.name,
          enabled: enabled && selectedBlock != null,
          onChanged: onGPChanged,
          validator: (v) => v == null ? AppStrings.requiredField : null,
        ),
        const SizedBox(height: AppSpacing.md),
        AppTextField(
          label: AppStrings.pinCode,
          required: true,
          controller: pinController,
          keyboardType: TextInputType.number,
          hintText: 'Enter Pin Code',
          readOnly: !enabled,
          inputFormatters: [
            FilteringTextInputFormatter.digitsOnly,
            LengthLimitingTextInputFormatter(6),
          ],
          validator: (v) {
            if (v!.isEmpty) return AppStrings.requiredField;
            if (v.length != 6) return AppStrings.invalidPinCode;
            return null;
          },
        ),
        const SizedBox(height: AppSpacing.md),
        AppTextField(
          label: AppStrings.streetLandmark,
          required: true,
          controller: streetController,
          hintText: 'Enter Street/Landmark',
          maxLines: 3,
          readOnly: !enabled,
          validator: (v) => v!.isEmpty ? AppStrings.requiredField : null,
        ),
      ],
    );
  }
}
