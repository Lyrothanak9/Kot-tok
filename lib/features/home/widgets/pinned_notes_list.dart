import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../Navigation/provider/bottom_app_bar_provider.dart';
import '../providers/category_provider.dart';
import '../providers/home_provider.dart';
import '../screens/note_editor_screen.dart';
import 'note_card.dart';

class PinnedNotesList extends StatelessWidget {
  const PinnedNotesList({super.key});

  CategoryProvider? _maybeWatchCategoryProvider(BuildContext context) {
    try {
      return context.watch<CategoryProvider>();
    } on ProviderNotFoundException {
      return null;
    }
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<HomeProvider>();
    final isGridView = context.watch<BottomAppBarProvider>().isGridView;
    final categoryProvider = _maybeWatchCategoryProvider(context);
    final categoryNameById = {
      for (final category in categoryProvider?.categories ?? const [])
        category.id: category.name,
    };

    if (provider.isLoading || provider.pinnedNotes.isEmpty) {
      return const SizedBox.shrink();
    }

    final count = provider.pinnedNotes.length;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'PINNED',
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                letterSpacing: 0.6,
                color: Colors.grey.shade600,
              ),
            ),
            Text(
              '$count ${count == 1 ? 'item' : 'items'}',
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w500,
                color: Colors.grey.shade500,
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        if (isGridView)
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
              childAspectRatio: 0.85,
            ),
            itemCount: provider.pinnedNotes.length,
            itemBuilder: (context, index) {
              final note = provider.pinnedNotes[index];
              return PinnedNoteCard(
                note: note,
                isGrid: true,
                categoryName: note.categoryId != null
                    ? categoryNameById[note.categoryId]
                    : null,
                onTap: () async {
                  await Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => NoteEditorScreen(note: note),
                    ),
                  );
                  if (context.mounted) {
                    context.read<HomeProvider>().refresh();
                  }
                },
              );
            },
          )
        else
          ListView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: provider.pinnedNotes.length,
            itemBuilder: (context, index) {
              final note = provider.pinnedNotes[index];
              return PinnedNoteCard(
                note: note,
                categoryName: note.categoryId != null
                    ? categoryNameById[note.categoryId]
                    : null,
                onTap: () async {
                  await Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => NoteEditorScreen(note: note),
                    ),
                  );
                  if (context.mounted) {
                    context.read<HomeProvider>().refresh();
                  }
                },
              );
            },
          ),
        const SizedBox(height: 20),
      ],
    );
  }
}
