import 'package:flutter/material.dart';
import '../../../app/theme/app_colors.dart';
import '../models/note_content_parser.dart';
import '../models/note_model.dart';

class RecentNoteCard extends StatelessWidget {
  final NoteModel note;
  final VoidCallback onTap;
  final bool isGrid;
  final String? categoryName;

  const RecentNoteCard({
    super.key,
    required this.note,
    required this.onTap,
    this.isGrid = false,
    this.categoryName,
  });

  static const List<String> _months = [
    'Jan',
    'Feb',
    'Mar',
    'Apr',
    'May',
    'Jun',
    'Jul',
    'Aug',
    'Sep',
    'Oct',
    'Nov',
    'Dec',
  ];

  String _formatDate(DateTime date) {
    final month = _months[date.month - 1];
    return 'Updated $month ${date.day}, ${date.year}';
  }

  String? _resolveBadgeLabel() {
    final trimmedCategory = categoryName?.trim();
    if (trimmedCategory != null && trimmedCategory.isNotEmpty) {
      return trimmedCategory;
    }
    if (note.imageUrls.isNotEmpty) {
      return 'Image';
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final displayDate = note.updatedAt ?? note.createdAt;
    final title = note.title.trim();
    final parsed = NoteContentParser.parse(note.content);
    final imageUrls = note.imageUrls;
    final badgeLabel = _resolveBadgeLabel();

    final contentBody = Padding(
      padding: EdgeInsets.all(isGrid ? 12 : 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: isGrid ? MainAxisSize.max : MainAxisSize.min,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Expanded(
                child: Text(
                  title.isEmpty ? 'Untitled' : title,
                  style: TextStyle(
                    fontWeight: FontWeight.w700,
                    fontSize: isGrid ? 15 : 16.5,
                    letterSpacing: -0.2,
                    color: AppColors.textPrimary,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              if (badgeLabel != null) ...[
                const SizedBox(width: 8),
                _NoteTagPill(
                  label: badgeLabel,
                  isImageTag: categoryName == null && imageUrls.isNotEmpty,
                ),
              ],
            ],
          ),
          SizedBox(height: isGrid ? 6 : 8),
          if (isGrid)
            Expanded(child: _buildPreviewContent(parsed, imageUrls.isNotEmpty))
          else
            _buildPreviewContent(parsed, imageUrls.isNotEmpty),
          SizedBox(height: isGrid ? 8 : 12),
          Text(
            _formatDate(displayDate),
            style: TextStyle(
              fontSize: isGrid ? 11 : 12,
              color: Colors.grey.shade600,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );

    return Container(
      margin: isGrid ? EdgeInsets.zero : const EdgeInsets.only(bottom: 14),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFFE8EAEF)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 12,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: isGrid ? MainAxisSize.max : MainAxisSize.min,
            children: [
              if (imageUrls.isNotEmpty)
                SizedBox(
                  height: isGrid ? 86 : 172,
                  width: double.infinity,
                  child: Image.network(
                    imageUrls.first,
                    fit: BoxFit.cover,
                    errorBuilder: (_, _, _) => Container(
                      color: Colors.grey.shade200,
                      child: const Icon(
                        Icons.broken_image_outlined,
                        color: Colors.grey,
                      ),
                    ),
                  ),
                ),
              if (isGrid) Expanded(child: contentBody) else contentBody,
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildPreviewContent(ParsedNoteContent parsed, bool hasImage) {
    final hasBody = parsed.bodyText.trim().isNotEmpty;
    final hasChecklistItems = parsed.hasChecklist && parsed.items.isNotEmpty;

    if (!hasBody && !hasChecklistItems) {
      return Text(
        'Empty note',
        style: TextStyle(
          fontSize: isGrid ? 13 : 14,
          color: AppColors.textPrimary.withValues(alpha: 0.35),
        ),
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
      );
    }

    // Pure checklist note: show circular checklist items directly like the sample
    if (!hasBody && hasChecklistItems) {
      final maxItems = isGrid ? (hasImage ? 1 : 3) : 3;
      return _ChecklistPreviewList(
        items: parsed.items,
        maxItems: maxItems,
        compact: isGrid,
      );
    }

    // Plain note or combined note (body + checklist)
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          parsed.bodyText.trim(),
          style: TextStyle(
            fontSize: isGrid ? 13 : 14,
            height: 1.45,
            color: AppColors.textSecondary,
          ),
          maxLines: isGrid ? (hasImage ? 2 : 3) : 2,
          overflow: TextOverflow.ellipsis,
        ),
        if (hasChecklistItems && !isGrid) ...[
          const SizedBox(height: 10),
          _ChecklistPreviewList(
            items: parsed.items,
            maxItems: 2,
            compact: false,
          ),
        ],
      ],
    );
  }
}

class PinnedNoteCard extends StatelessWidget {
  final NoteModel note;
  final VoidCallback onTap;
  final bool isGrid;
  final String? categoryName;

  const PinnedNoteCard({
    super.key,
    required this.note,
    required this.onTap,
    this.isGrid = false,
    this.categoryName,
  });

  String _formatDate(DateTime date) {
    final month = RecentNoteCard._months[date.month - 1];
    return 'Updated $month ${date.day}, ${date.year}';
  }

  String? _resolveBadgeLabel() {
    final trimmedCategory = categoryName?.trim();
    if (trimmedCategory != null && trimmedCategory.isNotEmpty) {
      return trimmedCategory;
    }
    if (note.imageUrls.isNotEmpty) {
      return 'Image';
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final displayDate = note.updatedAt ?? note.createdAt;
    final title = note.title.trim();
    final parsed = NoteContentParser.parse(note.content);
    final imageUrls = note.imageUrls;
    final badgeLabel = _resolveBadgeLabel();

    final contentBody = Padding(
      padding: EdgeInsets.all(isGrid ? 12 : 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: isGrid ? MainAxisSize.max : MainAxisSize.min,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Expanded(
                child: Text(
                  title.isEmpty ? 'Untitled' : title,
                  style: TextStyle(
                    fontWeight: FontWeight.w700,
                    fontSize: isGrid ? 15 : 16.5,
                    letterSpacing: -0.2,
                    color: AppColors.textPrimary,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              if (badgeLabel != null && !isGrid) ...[
                const SizedBox(width: 8),
                _NoteTagPill(
                  label: badgeLabel,
                  isImageTag: categoryName == null && imageUrls.isNotEmpty,
                ),
              ],
              const SizedBox(width: 6),
              const Icon(
                Icons.push_pin,
                size: 20,
                color: AppColors.textSecondary,
              ),
            ],
          ),
          SizedBox(height: isGrid ? 6 : 8),
          if (isGrid)
            Expanded(child: _buildPreviewContent(parsed, imageUrls.isNotEmpty))
          else
            _buildPreviewContent(parsed, imageUrls.isNotEmpty),
          if (badgeLabel != null && isGrid) ...[
            const SizedBox(height: 6),
            _NoteTagPill(
              label: badgeLabel,
              isImageTag: categoryName == null && imageUrls.isNotEmpty,
            ),
          ],
          SizedBox(height: isGrid ? 6 : 12),
          Text(
            _formatDate(displayDate),
            style: TextStyle(
              fontSize: isGrid ? 11 : 12,
              color: Colors.grey.shade600,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );

    return Container(
      margin: isGrid ? EdgeInsets.zero : const EdgeInsets.only(bottom: 14),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFFE8EAEF)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 12,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: isGrid ? MainAxisSize.max : MainAxisSize.min,
            children: [
              if (imageUrls.isNotEmpty)
                SizedBox(
                  height: isGrid ? 86 : 172,
                  width: double.infinity,
                  child: Image.network(
                    imageUrls.first,
                    fit: BoxFit.cover,
                    errorBuilder: (_, _, _) => Container(
                      color: Colors.grey.shade200,
                      child: const Icon(
                        Icons.broken_image_outlined,
                        color: Colors.grey,
                      ),
                    ),
                  ),
                ),
              if (isGrid) Expanded(child: contentBody) else contentBody,
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildPreviewContent(ParsedNoteContent parsed, bool hasImage) {
    final hasBody = parsed.bodyText.trim().isNotEmpty;
    final hasChecklistItems = parsed.hasChecklist && parsed.items.isNotEmpty;

    if (!hasBody && !hasChecklistItems) {
      return Text(
        'Empty note',
        style: TextStyle(
          fontSize: isGrid ? 13 : 14,
          color: AppColors.textPrimary.withValues(alpha: 0.35),
        ),
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
      );
    }

    if (!hasBody && hasChecklistItems) {
      final maxItems = isGrid ? (hasImage ? 1 : 3) : 3;
      return _ChecklistPreviewList(
        items: parsed.items,
        maxItems: maxItems,
        compact: isGrid,
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          parsed.bodyText.trim(),
          style: TextStyle(
            fontSize: isGrid ? 13 : 14,
            height: 1.45,
            color: AppColors.textSecondary,
          ),
          maxLines: isGrid ? (hasImage ? 2 : 3) : 2,
          overflow: TextOverflow.ellipsis,
        ),
        if (hasChecklistItems && !isGrid) ...[
          const SizedBox(height: 10),
          _ChecklistPreviewList(
            items: parsed.items,
            maxItems: 2,
            compact: false,
          ),
        ],
      ],
    );
  }
}

class _ChecklistPreviewList extends StatelessWidget {
  final List<ParsedChecklistItem> items;
  final int maxItems;
  final bool compact;

  const _ChecklistPreviewList({
    required this.items,
    required this.maxItems,
    required this.compact,
  });

  @override
  Widget build(BuildContext context) {
    final visibleItems = items.take(maxItems).toList();
    final remainingCount = items.length - visibleItems.length;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        for (int i = 0; i < visibleItems.length; i++) ...[
          if (i > 0) SizedBox(height: compact ? 4 : 6),
          Row(
            children: [
              _CircleCheckIndicator(
                isChecked: visibleItems[i].isChecked,
                size: compact ? 14 : 16,
              ),
              SizedBox(width: compact ? 7 : 9),
              Expanded(
                child: Text(
                  visibleItems[i].text,
                  style: TextStyle(
                    fontSize: compact ? 13 : 14,
                    height: 1.3,
                    color: visibleItems[i].isChecked
                        ? Colors.grey.shade500
                        : AppColors.textPrimary,
                    decoration: visibleItems[i].isChecked
                        ? TextDecoration.lineThrough
                        : null,
                    decorationColor: Colors.grey.shade500,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
        ],
        if (remainingCount > 0 && !compact) ...[
          const SizedBox(height: 5),
          Padding(
            padding: const EdgeInsets.only(left: 25),
            child: Text(
              '+$remainingCount more',
              style: TextStyle(
                fontSize: 12,
                color: Colors.grey.shade500,
              ),
            ),
          ),
        ],
      ],
    );
  }
}

class _CircleCheckIndicator extends StatelessWidget {
  final bool isChecked;
  final double size;

  const _CircleCheckIndicator({
    required this.isChecked,
    required this.size,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: isChecked ? AppColors.primary : Colors.transparent,
        border: Border.all(
          color: isChecked ? AppColors.primary : Colors.grey.shade400,
          width: 1.4,
        ),
      ),
      child: isChecked
          ? Icon(
              Icons.check_rounded,
              size: size * 0.68,
              color: Colors.white,
            )
          : null,
    );
  }
}

class _NoteTagPill extends StatelessWidget {
  final String label;
  final bool isImageTag;

  const _NoteTagPill({
    required this.label,
    this.isImageTag = false,
  });

  static const List<(Color bg, Color fg)> _palette = [
    (Color(0xFFE0F7F4), Color(0xFF0F766E)), // Soft teal (e.g. Product)
    (Color(0xFFF1F3F5), Color(0xFF4B5563)), // Soft neutral (e.g. Personal)
    (Color(0xFFEDE9FE), Color(0xFF5B21B6)), // Soft violet (e.g. Image/Design)
    (Color(0xFFEFF6FF), Color(0xFF1D4ED8)), // Soft blue
    (Color(0xFFFEF3C7), Color(0xFFB45309)), // Soft amber
  ];

  (Color, Color) _resolveColors() {
    if (isImageTag) {
      return const (Color(0xFFEDE9FE), Color(0xFF5B21B6));
    }
    final normalized = label.toLowerCase();
    if (normalized == 'personal') {
      return const (Color(0xFFF1F3F5), Color(0xFF4B5563));
    }
    if (normalized == 'product' || normalized == 'work') {
      return const (Color(0xFFE0F7F4), Color(0xFF0F766E));
    }
    if (normalized == 'image' || normalized == 'design') {
      return const (Color(0xFFEDE9FE), Color(0xFF5B21B6));
    }
    final hash = normalized.codeUnits.fold<int>(0, (a, b) => a + b);
    return _palette[hash % _palette.length];
  }

  @override
  Widget build(BuildContext context) {
    final (bgColor, textColor) = _resolveColors();
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 11.5,
          fontWeight: FontWeight.w600,
          color: textColor,
          height: 1.1,
        ),
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
      ),
    );
  }
}
