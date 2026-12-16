import 'package:flutter/material.dart';
import '../../../../app/theme/app_colors.dart';
import '../../providers/category_provider.dart';
import '../../providers/note_editor_provider.dart';

class NoteLabelsSection extends StatelessWidget {
  final NoteEditorProvider provider;
  final CategoryProvider categoryProvider;
  final VoidCallback onAddLabelPressed;

  const NoteLabelsSection({
    super.key,
    required this.provider,
    required this.categoryProvider,
    required this.onAddLabelPressed,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 12.0),
      width: double.infinity,
      child: Wrap(
        spacing: 8.0,
        runSpacing: 8.0,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          if (categoryProvider.isLoading)
            const SizedBox(
              height: 20,
              width: 20,
              child: CircularProgressIndicator(strokeWidth: 2),
            )
          else
            ...categoryProvider.categories.map(_buildCategoryChip),
          _buildAddLabelChip(),
        ],
      ),
    );
  }

  Widget _buildCategoryChip(dynamic category) {
    final isSelected = provider.categoryId == category.id;

    return FilterChip(
      avatar: isSelected
          ? null
          : const Icon(
        Icons.label_outline,
        size: 14,
        color: AppColors.onSurfaceVariant,
      ),
      label: Text(
        category.name,
        style: TextStyle(
          fontSize: 12,
          fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
          color: isSelected ? Colors.white : AppColors.onSurface,
        ),
      ),
      selected: isSelected,
      showCheckmark: false,
      backgroundColor: Colors.grey.shade100,
      selectedColor: AppColors.secondary,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(
          color: isSelected ? AppColors.secondary : Colors.grey.shade300,
        ),
      ),
      onSelected: (bool selected) {
        provider.setCategory(selected ? category.id : null);
      },
    );
  }

  Widget _buildAddLabelChip() {
    return ActionChip(
      avatar: const Icon(Icons.add, size: 14, color: AppColors.primary),
      label: const Text(
        'Add label',
        style: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w500,
          color: AppColors.primary,
        ),
      ),
      backgroundColor: Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: Colors.grey.shade300),
      ),
      onPressed: onAddLabelPressed,
    );
  }
}