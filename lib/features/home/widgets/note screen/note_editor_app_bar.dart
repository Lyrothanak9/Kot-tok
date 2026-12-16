import 'package:flutter/material.dart';
import 'package:kot_tok/app/theme/app_colors.dart';
import '../../providers/note_editor_provider.dart';

class NoteEditorAppBar extends StatelessWidget implements PreferredSizeWidget {
  final NoteEditorProvider provider;
  final VoidCallback onBackPressed;
  final VoidCallback onSavePressed;

  const NoteEditorAppBar({
    super.key,
    required this.provider,
    required this.onBackPressed,
    required this.onSavePressed,
  });

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);

  @override
  Widget build(BuildContext context) {
    return AppBar(
      backgroundColor: Colors.white,
      elevation: 0,
      scrolledUnderElevation: 0,
      leading: IconButton(
        icon: const Icon(Icons.arrow_back, color: Colors.black54, size: 24, fontWeight: FontWeight.w600,),
        onPressed: provider.isSaving ? null : onBackPressed,
      ),
      actions: [
        IconButton(
          icon: Icon(
            provider.isPinned ? Icons.push_pin : Icons.push_pin_outlined,
            size: 24,
            fontWeight: FontWeight.w600,
            // color: AppColors.primary,
          ),
          onPressed: provider.isSaving ? null : provider.togglePin,
        ),
        IconButton(
          tooltip: 'Save',
          icon: provider.isSaving
              ? const SizedBox(
            width: 16,
            height: 16,
            child: CircularProgressIndicator(strokeWidth: 2),
          )
              : const Icon(Icons.archive_outlined, color: Colors.black54, size: 24, fontWeight: FontWeight.w600,),
          onPressed: provider.isSaving ? null : onSavePressed,
        ),
        const SizedBox(width: 8),
      ],
    );
  }
}