import 'package:flutter/material.dart';
import '../../../../app/theme/app_colors.dart';
import '../../models/category_model.dart';
import '../../providers/category_provider.dart';

class CreateLabelDialog extends StatefulWidget {
  final CategoryProvider categoryProvider;
  final ValueChanged<CategoryModel>? onCategoryCreated;

  const CreateLabelDialog({
    super.key,
    required this.categoryProvider,
    this.onCategoryCreated,
  });

  static Future<CategoryModel?> show(
    BuildContext context, {
    required CategoryProvider categoryProvider,
    ValueChanged<CategoryModel>? onCategoryCreated,
  }) {
    return showDialog<CategoryModel>(
      context: context,
      builder: (dialogContext) => CreateLabelDialog(
        categoryProvider: categoryProvider,
        onCategoryCreated: onCategoryCreated,
      ),
    );
  }

  @override
  State<CreateLabelDialog> createState() => _CreateLabelDialogState();
}

class _CreateLabelDialogState extends State<CreateLabelDialog> {
  final TextEditingController _labelController = TextEditingController();
  bool _isSaving = false;
  String? _errorText;

  @override
  void dispose() {
    _labelController.dispose();
    super.dispose();
  }

  Future<void> _handleCreate() async {
    if (_isSaving) return;
    final name = _labelController.text.trim();
    if (name.isEmpty) {
      setState(() => _errorText = 'Label name cannot be empty');
      return;
    }

    setState(() {
      _isSaving = true;
      _errorText = null;
    });

    final newCategory = await widget.categoryProvider.addCategory(name);
    if (!mounted) return;

    if (newCategory != null) {
      Navigator.pop(context, newCategory);
      widget.onCategoryCreated?.call(newCategory);
    } else {
      setState(() {
        _isSaving = false;
        _errorText =
            widget.categoryProvider.errorMessage ?? 'Failed to create label';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      title: const Text(
        'Create New Label',
        style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
      ),
      content: TextField(
        controller: _labelController,
        autofocus: true,
        enabled: !_isSaving,
        textCapitalization: TextCapitalization.sentences,
        decoration: InputDecoration(
          hintText: 'Enter label name',
          hintStyle: const TextStyle(color: Colors.grey),
          errorText: _errorText,
          filled: false,
          border: const UnderlineInputBorder(),
          enabledBorder: const UnderlineInputBorder(
            borderSide: BorderSide(color: Colors.grey),
          ),
          focusedBorder: const UnderlineInputBorder(
            borderSide: BorderSide(color: AppColors.primary, width: 2),
          ),
        ),
        onChanged: (_) {
          if (_errorText != null) setState(() => _errorText = null);
        },
        onSubmitted: (_) => _handleCreate(),
      ),
      actions: [
        TextButton(
          onPressed: _isSaving ? null : () => Navigator.pop(context),
          child: const Text('Cancel', style: TextStyle(color: Colors.black54)),
        ),
        ElevatedButton(
          style: ElevatedButton.styleFrom(
            backgroundColor: AppColors.primary,
            foregroundColor: Colors.white,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(20),
            ),
          ),
          onPressed: _isSaving ? null : _handleCreate,
          child: _isSaving
              ? const SizedBox(
                  width: 16,
                  height: 16,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: Colors.white,
                  ),
                )
              : const Text('Create'),
        ),
      ],
    );
  }
}
