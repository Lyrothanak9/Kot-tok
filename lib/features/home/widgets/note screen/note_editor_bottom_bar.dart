import 'package:flutter/material.dart';
import '../../../../app/theme/app_colors.dart';
import '../../providers/note_editor_provider.dart';
import '../dialog/attachment_bottom_sheet.dart';
import '../dialog/more_options_bottom_sheet.dart';

class NoteEditorBottomBar extends StatelessWidget {
  final NoteEditorProvider provider;
  final VoidCallback onAddLabelPressed;

  const NoteEditorBottomBar({
    super.key,
    required this.provider,
    required this.onAddLabelPressed,
  });

  @override
  Widget build(BuildContext context) {
    return BottomAppBar(
      color: Colors.white,
      elevation: 10,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          _buildLeftActions(context),
          IconButton(
            tooltip: 'More options',
            icon: const Icon(Icons.more_vert, color: Colors.black54),
            onPressed: () => MoreOptionsBottomSheet.show(context, provider),
          ),
        ],
      ),
    );
  }

  Widget _buildLeftActions(BuildContext context) {
    return Row(
      children: [
        IconButton(
          tooltip: 'Add attachment',
          icon: const Icon(Icons.add_box_outlined, color: Colors.black54),
          onPressed: () => AttachmentBottomSheet.show(context, provider),
        ),
        IconButton(
          tooltip: provider.isChecklistMode
              ? 'Convert checklist to text'
              : 'Add checklist',
          icon: Icon(
            provider.isChecklistMode
                ? Icons.check_box
                : Icons.check_box_outlined,
            color:
                provider.isChecklistMode ? AppColors.primary : Colors.black54,
          ),
          onPressed: provider.toggleChecklistMode,
        ),
        IconButton(
          tooltip: 'Color',
          icon: const Icon(Icons.palette_outlined, color: Colors.black54),
          onPressed: () => _showColorComingSoon(context),
        ),

      ],
    );
  }

  void _showColorComingSoon(BuildContext context) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        const SnackBar(
          content: Text('Note colors are coming soon.'),
          duration: Duration(seconds: 2),
        ),
      );
  }
}