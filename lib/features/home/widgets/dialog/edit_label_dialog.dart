import 'package:flutter/material.dart';
import '../../../../app/theme/app_colors.dart';
import '../../models/category_model.dart';
import '../../providers/category_provider.dart';

class EditLabelDialog extends StatefulWidget {
  final CategoryProvider categoryProvider;
  final CategoryModel category; // Passes the existing category to edit
  final ValueChanged<CategoryModel>? onCategoryUpdated;

  const EditLabelDialog({
    super.key,
    required this.categoryProvider,
    required this.category,
    this.onCategoryUpdated,
  });

  static Future<CategoryModel?> show(
      BuildContext context, {
        required CategoryProvider categoryProvider,
        required CategoryModel category,
        ValueChanged<CategoryModel>? onCategoryUpdated,
      }) {
    return showDialog<CategoryModel>(
      context: context,
      builder: (dialogContext) => EditLabelDialog(
        categoryProvider: categoryProvider,
        category: category,
        onCategoryUpdated: onCategoryUpdated,
      ),
    );
  }

  @override
  State<EditLabelDialog> createState() => _EditLabelDialogState();
}

class _EditLabelDialogState extends State<EditLabelDialog> {
  late final TextEditingController _labelController;
  bool _isSaving = false;
  String? _errorText;

  @override
  void initState() {
    super.initState();
    // Pre-fill the text field with the current category name
    _labelController = TextEditingController(text: widget.category.name);
  }

  @override
  void dispose() {
    _labelController.dispose();
    super.dispose();
  }

  Future<void> _handleUpdate() async {
    if (_isSaving) return;
    final newName = _labelController.text.trim();

    if (newName.isEmpty) {
      setState(() => _errorText = 'Label name cannot be empty');
      return;
    }

    // If the name hasn't changed, just close the dialog without saving
    if (newName == widget.category.name) {
      Navigator.pop(context);
      return;
    }

    setState(() {
      _isSaving = true;
      _errorText = null;
    });

    final updatedCategory =
        await widget.categoryProvider.updateCategory(widget.category.id, newName);
    if (!mounted) return;

    if (updatedCategory != null) {
      Navigator.pop(context, updatedCategory);
      widget.onCategoryUpdated?.call(updatedCategory);
    } else {
      setState(() {
        _isSaving = false;
        _errorText =
            widget.categoryProvider.errorMessage ?? 'Failed to update label';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      title: const Text(
        'Edit Label',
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
        onSubmitted: (_) => _handleUpdate(),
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
          onPressed: _isSaving ? null : _handleUpdate,
          child: _isSaving
              ? const SizedBox(
                  width: 16,
                  height: 16,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: Colors.white,
                  ),
                )
              : const Text('Save'),
        ),
      ],
    );
  }
}