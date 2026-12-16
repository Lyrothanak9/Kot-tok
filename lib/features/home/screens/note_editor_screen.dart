import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../app/theme/app_colors.dart';
import '../models/note_model.dart';
import '../providers/category_provider.dart';
import '../providers/note_editor_provider.dart';
import '../widgets/dialog/create_label_dialog.dart';
import '../widgets/note screen/note_checklist_card.dart';
import '../widgets/note screen/note_editor_app_bar.dart';
import '../widgets/note screen/note_editor_bottom_bar.dart';
import '../widgets/note screen/note_image_gallery.dart';
import '../widgets/note screen/note_labels_section.dart';

class NoteEditorScreen extends StatelessWidget {
  final NoteModel? note;
  final bool isChecklist;
  final bool openImagePicker;

  const NoteEditorScreen({
    super.key,
    this.note,
    this.isChecklist = false,
    this.openImagePicker = false,
  });

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) {
        final provider =
            NoteEditorProvider()..init(note, isChecklistMode: isChecklist);
        if (openImagePicker) {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            provider.pickImage();
          });
        }
        return provider;
      },
      child: const _NoteEditorContent(),
    );
  }
}

class _NoteEditorContent extends StatelessWidget {
  const _NoteEditorContent();

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<NoteEditorProvider>();
    final categoryProvider = context.watch<CategoryProvider>();

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) async {
        if (didPop || provider.isSaving) return;
        await _saveAndExit(context, provider);
      },
      child: Scaffold(
        backgroundColor: Colors.white,
        appBar: NoteEditorAppBar(
          provider: provider,
          onBackPressed: () => _saveAndExit(context, provider),
          onSavePressed: () => _handleManualSave(context, provider),
        ),
        body: _buildBody(context, provider, categoryProvider),
        bottomNavigationBar: NoteEditorBottomBar(
          provider: provider,
          onAddLabelPressed: () =>
              _showAddLabelDialog(context, categoryProvider, provider),
        ),
      ),
    );
  }

  Widget _buildBody(
    BuildContext context,
    NoteEditorProvider provider,
    CategoryProvider categoryProvider,
  ) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20.0),
      child: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  NoteImageGallery(provider: provider),
                  _buildTitleField(provider),
                  Divider(height: 1, color: Colors.grey.shade200),
                  const SizedBox(height: 10),
                  _buildPlainNoteEditor(provider),
                  if (provider.isChecklistMode) ...[
                    const SizedBox(height: 20),
                    NoteChecklistCard(provider: provider),
                  ],
                  const SizedBox(height: 24),
                ],
              ),
            ),
          ),
          NoteLabelsSection(
            provider: provider,
            categoryProvider: categoryProvider,
            onAddLabelPressed: () =>
                _showAddLabelDialog(context, categoryProvider, provider),
          ),
        ],
      ),
    );
  }

  Widget _buildTitleField(NoteEditorProvider provider) {
    return TextField(
      controller: provider.titleController,
      maxLines: null,
      textInputAction: TextInputAction.next,
      style: const TextStyle(
        fontSize: 22,
        fontWeight: FontWeight.w700,
        color: AppColors.textPrimary,
      ),
      decoration: const InputDecoration(
        hintText: 'Title',
        hintStyle: TextStyle(color: Colors.black38),
        filled: false,
        border: InputBorder.none,
        focusedBorder: InputBorder.none,
        enabledBorder: InputBorder.none,
      ),
    );
  }

  Widget _buildPlainNoteEditor(NoteEditorProvider provider) {
    return TextField(
      controller: provider.contentController,
      maxLines: null,
      minLines: provider.isChecklistMode ? 2 : 6,
      keyboardType: TextInputType.multiline,
      style: const TextStyle(
        fontSize: 16,
        height: 1.5,
        color: Colors.black87,
      ),
      decoration: const InputDecoration(
        hintText: 'Start writing your note...',
        hintStyle: TextStyle(color: Colors.black38),
        filled: false,
        border: InputBorder.none,
        focusedBorder: InputBorder.none,
        enabledBorder: InputBorder.none,
        contentPadding: EdgeInsets.zero,
      ),
    );
  }

  Future<void> _saveAndExit(
    BuildContext context,
    NoteEditorProvider provider,
  ) async {
    final navigator = Navigator.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final success = await provider.saveNote();
    if (!context.mounted) return;

    if (success || provider.errorMessage == null) {
      navigator.pop();
    } else {
      messenger
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            content: Text(provider.errorMessage!),
            backgroundColor: Colors.red,
            action: SnackBarAction(
              label: 'Discard',
              textColor: Colors.white,
              onPressed: () {
                if (navigator.canPop()) navigator.pop();
              },
            ),
          ),
        );
    }
  }

  Future<void> _handleManualSave(
    BuildContext context,
    NoteEditorProvider provider,
  ) async {
    final success = await provider.saveNote();
    if (!context.mounted) return;

    if (provider.errorMessage != null) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            content: Text(provider.errorMessage!),
            backgroundColor: Colors.red,
          ),
        );
    }
    if (success) {
      Navigator.pop(context);
    }
  }

  void _showAddLabelDialog(
    BuildContext context,
    CategoryProvider categoryProvider,
    NoteEditorProvider provider,
  ) {
    CreateLabelDialog.show(
      context,
      categoryProvider: categoryProvider,
      onCategoryCreated: (newCategory) {
        provider.setCategory(newCategory.id);
      },
    );
  }
}
