import 'package:flutter/material.dart';
import '../../providers/note_editor_provider.dart';
import 'delete_note_dialog.dart';

class MoreOptionsBottomSheet {
  static void show(BuildContext context, NoteEditorProvider provider) {
    final parentContext = context;
    showModalBottomSheet(
      context: context,
      builder: (sheetContext) {
        return SafeArea(
          child: Wrap(
            children: [
              ListTile(
                leading: const Icon(Icons.delete_outline),
                title: const Text('Delete'),
                onTap: () {
                  Navigator.pop(sheetContext);
                  if (parentContext.mounted) {
                    DeleteNoteDialog.show(parentContext, provider);
                  }
                },
              ),
            ],
          ),
        );
      },
    );
  }
}
