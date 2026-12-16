import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../Navigation/provider/bottom_app_bar_provider.dart';
import '../providers/category_provider.dart';
import '../providers/home_provider.dart';
import '../screens/note_editor_screen.dart';
import 'note_card.dart';

class RecentNotesList extends StatelessWidget {
  const RecentNotesList({super.key});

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

    if (provider.isLoading) {
      return const SizedBox.shrink();
    }

    final query = provider.searchQuery.trim();
    if (provider.recentNotes.isEmpty) {
      if (query.isNotEmpty) {
        if (provider.pinnedNotes.isNotEmpty) {
          return const SizedBox.shrink();
        }
        return Center(
          child: Padding(
            padding: const EdgeInsets.all(24.0),
            child: Text(
              'No notes matching "$query"',
              style: const TextStyle(color: Colors.grey),
            ),
          ),
        );
      }
      if (provider.pinnedNotes.isNotEmpty) {
        return const SizedBox.shrink();
      }
      return const Center(
        child: Padding(
          padding: EdgeInsets.all(24.0),
          child: Text(
            "No recent notes found. Create your first note!",
            style: TextStyle(color: Colors.grey),
          ),
        ),
      );
    }

    final count = provider.recentNotes.length;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'RECENT NOTES',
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
            itemCount: provider.recentNotes.length,
            itemBuilder: (context, index) {
              final note = provider.recentNotes[index];
              return RecentNoteCard(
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
            itemCount: provider.recentNotes.length,
            itemBuilder: (context, index) {
              final note = provider.recentNotes[index];
              return RecentNoteCard(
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
      ],
    );
  }
}
