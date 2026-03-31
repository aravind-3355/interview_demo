import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../domain/entities/entities.dart';
import '../../../bloc/membership/membership_bloc.dart';
import '../../../bloc/masters/masters_bloc.dart';
import '../../../widgets/widgets.dart';

/// Step 1 of membership enrollment.
/// Collects society details: operation location, district, block,
/// society category, type, and name.
class SocietyDetailsStep extends StatefulWidget {
  final VoidCallback onNext;

  const SocietyDetailsStep({super.key, required this.onNext});

  @override
  State<SocietyDetailsStep> createState() => _SocietyDetailsStepState();
}

class _SocietyDetailsStepState extends State<SocietyDetailsStep> {
  final _formKey = GlobalKey<FormState>();

  // Selected values
  MasterItem? _selectedLocation;
  MasterItem? _selectedDistrict;
  MasterItem? _selectedBlock;
  MasterItem? _selectedCategory;
  MasterItem? _selectedType;
  MasterItem? _selectedSociety;

  // Static operation locations
  final _locations = [
    const MasterItem(id: 'urban', name: 'Urban'),
    const MasterItem(id: 'rural', name: 'Rural'),
  ];

  void _onDistrictChanged(MasterItem? item) {
    setState(() {
      _selectedDistrict = item;
      _selectedBlock = null;
      _selectedSociety = null;
    });
    if (item != null) {
      context.read<MastersBloc>().add(LoadBlocks(item.id));
    }
  }

  void _onBlockChanged(MasterItem? item) {
    setState(() {
      _selectedBlock = item;
      _selectedSociety = null;
    });
    if (item != null && _selectedCategory != null && _selectedType != null) {
      context.read<MastersBloc>().add(LoadSocieties(
            blockId: item.id,
            categoryId: _selectedCategory!.id,
            typeId: _selectedType!.id,
          ));
    }
  }

  void _onNext() {
    if (!_formKey.currentState!.validate()) return;
    context.read<MembershipBloc>().add(
          SocietyDetailsUpdated(
            SocietyDetails(
              operationLocation: _selectedLocation!.name,
              districtId: _selectedDistrict!.id,
              blockId: _selectedBlock!.id,
              societyCategoryId: _selectedCategory!.id,
              societyTypeId: _selectedType!.id,
              societyId: _selectedSociety!.id,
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
                  child: SectionCard(
                    child: Column(
                      children: [
                        AppDropdown<MasterItem>(
                          label: AppStrings.operationLocation,
                          required: true,
                          items: _locations,
                          value: _selectedLocation,
                          itemLabel: (i) => i.name,
                          onChanged: (v) => setState(() => _selectedLocation = v),
                          validator: (v) => v == null ? AppStrings.requiredField : null,
                        ),
                        const SizedBox(height: AppSpacing.md),
                        AppDropdown<MasterItem>(
                          label: AppStrings.district,
                          required: true,
                          items: masters.districts,
                          value: _selectedDistrict,
                          itemLabel: (i) => i.name,
                          onChanged: _onDistrictChanged,
                          validator: (v) => v == null ? AppStrings.requiredField : null,
                        ),
                        const SizedBox(height: AppSpacing.md),
                        AppDropdown<MasterItem>(
                          label: AppStrings.block,
                          required: true,
                          items: masters.blocks,
                          value: _selectedBlock,
                          itemLabel: (i) => i.name,
                          enabled: _selectedDistrict != null,
                          onChanged: _onBlockChanged,
                          validator: (v) => v == null ? AppStrings.requiredField : null,
                        ),
                        const SizedBox(height: AppSpacing.md),
                        AppDropdown<MasterItem>(
                          label: AppStrings.societyCategory,
                          required: true,
                          items: masters.societyCategories,
                          value: _selectedCategory,
                          itemLabel: (i) => i.name,
                          onChanged: (v) => setState(() => _selectedCategory = v),
                          validator: (v) => v == null ? AppStrings.requiredField : null,
                        ),
                        const SizedBox(height: AppSpacing.md),
                        AppDropdown<MasterItem>(
                          label: AppStrings.societyType,
                          required: true,
                          items: masters.societyTypes,
                          value: _selectedType,
                          itemLabel: (i) => i.name,
                          onChanged: (v) => setState(() => _selectedType = v),
                          validator: (v) => v == null ? AppStrings.requiredField : null,
                        ),
                        const SizedBox(height: AppSpacing.md),
                        AppDropdown<MasterItem>(
                          label: AppStrings.societyName,
                          required: true,
                          items: masters.societies,
                          value: _selectedSociety,
                          itemLabel: (i) => i.name,
                          enabled: _selectedBlock != null,
                          onChanged: (v) => setState(() => _selectedSociety = v),
                          validator: (v) => v == null ? AppStrings.requiredField : null,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              // Bottom action
              Padding(
                padding: const EdgeInsets.all(AppSpacing.md),
                child: AppButton(label: AppStrings.next, onPressed: _onNext),
              ),
            ],
          ),
        );
      },
    );
  }
}
