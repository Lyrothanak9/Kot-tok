import 'package:flutter/material.dart';
import '../../../../app/theme/app_colors.dart';
import '../../providers/note_editor_provider.dart';

class DeleteNoteDialog extends StatefulWidget {
  final NoteEditorProvider provider;
  final NavigatorState parentNavigator;
  final ScaffoldMessengerState parentMessenger;

  const DeleteNoteDialog({
    super.key,
    required this.provider,
    required this.parentNavigator,
    required this.parentMessenger,
  });

  static Future<void> show(BuildContext context, NoteEditorProvider provider) {
    final parentNavigator = Navigator.of(context);
    final parentMessenger = ScaffoldMessenger.of(context);
    return showDialog(
      context: context,
      builder: (dialogContext) => DeleteNoteDialog(
        provider: provider,
        parentNavigator: parentNavigator,
        parentMessenger: parentMessenger,
      ),
    );
  }

  @override
  State<DeleteNoteDialog> createState() => _DeleteNoteDialogState();
}

class _DeleteNoteDialogState extends State<DeleteNoteDialog> {
  bool _isDeleting = false;

  Future<void> _handleDelete() async {
    if (_isDeleting) return;
    setState(() => _isDeleting = true);

    final success = await widget.provider.deleteNote();
    if (!mounted) return;

    Navigator.of(context).pop();

    if (!success && widget.provider.errorMessage != null) {
      widget.parentMessenger
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            content: Text(widget.provider.errorMessage!),
            backgroundColor: AppColors.error,
          ),
        );
    } else if (success && widget.parentNavigator.canPop()) {
      widget.parentNavigator.pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final noteTitle = widget.provider.titleController.text.trim().isEmpty
        ? 'Untitled'
        : widget.provider.titleController.text.trim();

    return PopScope(
      canPop: !_isDeleting,
      child: AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        title: const Text(
          'Delete Note?',
          textAlign: TextAlign.center,
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        content: Text(
          'This action cannot be undone. The note "$noteTitle" will be permanently deleted.',
          textAlign: TextAlign.center,
          style: const TextStyle(color: Colors.black54),
        ),
        actions: [
          Column(
            children: [
              // Cancel Button
              SizedBox(
                width: double.infinity,
                height: 48,
                child: OutlinedButton(
                  style: OutlinedButton.styleFrom(
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(24),
                    ),
                    side: BorderSide(color: Colors.grey.shade300),
                  ),
                  onPressed: _isDeleting ? null : () => Navigator.pop(context),
                  child: const Text(
                    'Cancel',
                    style: TextStyle(
                      color: Colors.black87,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              // Delete Button
              SizedBox(
                width: double.infinity,
                height: 48,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primaryDark,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(24),
                    ),
                  ),
                  onPressed: _isDeleting ? null : _handleDelete,
                  child: _isDeleting
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : const Text(
                          'Delete',
                          style: TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                          ),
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