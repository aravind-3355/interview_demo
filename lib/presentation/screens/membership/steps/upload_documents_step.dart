import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:image_picker/image_picker.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../domain/entities/entities.dart';
import '../../../bloc/membership/membership_bloc.dart';
import '../../../widgets/widgets.dart';

/// Step 4: Upload supporting documents.
/// Supports adding multiple documents with name, number, and file.
/// Each document card can be deleted (except the first one).
class UploadDocumentsStep extends StatefulWidget {
  final VoidCallback onNext;
  final VoidCallback onBack;

  const UploadDocumentsStep({super.key, required this.onNext, required this.onBack});

  @override
  State<UploadDocumentsStep> createState() => _UploadDocumentsStepState();
}

class _UploadDocumentsStepState extends State<UploadDocumentsStep> {
  final List<_DocumentForm> _forms = [_DocumentForm()];

  final _documentNames = [
    'Aadhaar Card',
    'PAN Card',
    'Voter ID',
    'Passport',
    'Driving License',
    'Ration Card',
    'Bank Passbook',
  ];

  void _addDocument() {
    setState(() => _forms.add(_DocumentForm()));
  }

  void _removeDocument(int index) {
    setState(() => _forms.removeAt(index));
  }

  Future<void> _pickFile(int index) async {
    final picker = ImagePicker();
    final file = await picker.pickImage(source: ImageSource.gallery, imageQuality: 80);
    if (file != null) {
      setState(() => _forms[index].filePath = file.path);
    }
  }

  void _onNext() {
    // Validate all forms
    for (final form in _forms) {
      if (form.selectedName == null || form.filePath == null) {
        showErrorSnackBar(context, 'Please complete all document fields');
        return;
      }
    }

    // Add each document to bloc
    for (final form in _forms) {
      context.read<MembershipBloc>().add(
            DocumentAdded(
              UploadedDocument(
                documentName: form.selectedName!,
                documentNumber: form.numberController.text.trim(),
                filePath: form.filePath!,
              ),
            ),
          );
    }
    widget.onNext();
  }

  @override
  void dispose() {
    for (final form in _forms) {
      form.numberController.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
            child: Column(
              children: [
                // Document cards
                ...List.generate(_forms.length, (index) {
                  final form = _forms[index];
                  return Padding(
                    padding: const EdgeInsets.only(bottom: AppSpacing.md),
                    child: _DocumentCard(
                      index: index,
                      form: form,
                      documentNames: _documentNames,
                      canDelete: index > 0,
                      onDelete: () => _removeDocument(index),
                      onPickFile: () => _pickFile(index),
                      onNameChanged: (v) => setState(() => form.selectedName = v),
                    ),
                  );
                }),

                // Add Document button
                GestureDetector(
                  onTap: _addDocument,
                  child: Container(
                    width: double.infinity,
                    height: 52,
                    decoration: BoxDecoration(
                      color: AppColors.disabled.withOpacity(0.5),
                      borderRadius: BorderRadius.circular(AppRadius.md),
                      border: Border.all(color: AppColors.border),
                    ),
                    child: const Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.add, color: AppColors.primary, size: 20),
                        SizedBox(width: AppSpacing.xs),
                        Text(
                          AppStrings.addDocument,
                          style: TextStyle(
                            color: AppColors.primary,
                            fontWeight: FontWeight.w600,
                            fontSize: 14,
                          ),
                        ),
                      ],
                    ),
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
                child: AppButton(label: AppStrings.next, onPressed: _onNext),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

/// Mutable form data for a single document.
class _DocumentForm {
  String? selectedName;
  final TextEditingController numberController = TextEditingController();
  String? filePath;
}

/// Card UI for a single document input.
class _DocumentCard extends StatelessWidget {
  final int index;
  final _DocumentForm form;
  final List<String> documentNames;
  final bool canDelete;
  final VoidCallback onDelete;
  final VoidCallback onPickFile;
  final void Function(String?) onNameChanged;

  const _DocumentCard({
    required this.index,
    required this.form,
    required this.documentNames,
    required this.canDelete,
    required this.onDelete,
    required this.onPickFile,
    required this.onNameChanged,
  });

  @override
  Widget build(BuildContext context) {
    return SectionCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header row
          Row(
            children: [
              Text(
                '${AppStrings.document} ${String.fromCharCode(48 + index + 1).padLeft(2, '0')}',
                style: AppTextStyles.sectionTitle,
              ),
              const Spacer(),
              if (canDelete)
                GestureDetector(
                  onTap: onDelete,
                  child: Container(
                    padding: const EdgeInsets.all(6),
                    decoration: BoxDecoration(
                      color: AppColors.error.withOpacity(0.1),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(Icons.delete_outline,
                        color: AppColors.error, size: 18),
                  ),
                ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),

          // Document Name dropdown
          AppDropdown<String>(
            label: AppStrings.documentName,
            items: documentNames,
            value: form.selectedName,
            itemLabel: (i) => i,
            hintText: 'Select Document Name',
            onChanged: onNameChanged,
          ),
          const SizedBox(height: AppSpacing.md),

          // Document Number
          AppTextField(
            label: AppStrings.documentNumber,
            controller: form.numberController,
            hintText: 'Enter Number',
          ),
          const SizedBox(height: AppSpacing.md),

          // File picker
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(AppStrings.emailId, style: AppTextStyles.label), // label from designs
              const SizedBox(height: 6),
              GestureDetector(
                onTap: onPickFile,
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
                      Expanded(
                        child: Text(
                          form.filePath?.split('/').last ?? AppStrings.noFileChosen,
                          style: AppTextStyles.body.copyWith(color: AppColors.textHint),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
