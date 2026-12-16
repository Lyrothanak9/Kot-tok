import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../../../app/theme/app_colors.dart';
import '../../models/note_content_parser.dart';
import '../../providers/note_editor_provider.dart';

/// Embedded rounded checklist card ("NEXT STEPS") that lives right below the
/// note body text inside [NoteEditorScreen].
class NoteChecklistCard extends StatelessWidget {
  final NoteEditorProvider provider;

  const NoteChecklistCard({
    super.key,
    required this.provider,
  });

  @override
  Widget build(BuildContext context) {
    final unchecked = provider.uncheckedItems;
    final checked = provider.checkedItems;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(16, 14, 10, 10),
      decoration: BoxDecoration(
        color: const Color(0xCAF3F4F6),
        borderRadius: BorderRadius.circular(18),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          _buildHeader(),
          const SizedBox(height: 6),
          if (unchecked.isNotEmpty) _buildUncheckedList(unchecked),
          if (checked.isNotEmpty && provider.showCheckedItems)
            ...checked.map((item) {
              final realIndex = provider.checklistItems.indexOf(item);
              return _ChecklistCardRow(
                key: ObjectKey(item),
                item: item,
                realIndex: realIndex,
                provider: provider,
              );
            }),
          const SizedBox(height: 2),
          _buildAddItemButton(),
        ],
      ),
    );
  }

  Widget _buildHeader() {
    return Row(
      children: [
        Expanded(
          child: TextField(
            controller: provider.checklistTitleController,
            textCapitalization: TextCapitalization.characters,
            maxLines: 1,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              letterSpacing: 0.7,
              color: Colors.grey.shade600,
            ),
            decoration: InputDecoration(
              hintText: ParsedNoteContent.defaultChecklistTitle,
              hintStyle: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                letterSpacing: 0.7,
                color: Colors.grey.shade400,
              ),
              filled: false,
              border: InputBorder.none,
              focusedBorder: InputBorder.none,
              enabledBorder: InputBorder.none,
              isDense: true,
              contentPadding: EdgeInsets.zero,
            ),
          ),
        ),
        if (provider.completedCount > 0)
          Padding(
            padding: const EdgeInsets.only(right: 4),
            child: Text(
              '${provider.completedCount}/${provider.totalCount}',
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w600,
                color: Colors.grey.shade500,
              ),
            ),
          ),
        _buildOptionsMenu(),
      ],
    );
  }

  Widget _buildOptionsMenu() {
    return PopupMenuButton<String>(
      tooltip: 'Checklist options',
      padding: EdgeInsets.zero,
      icon: Icon(Icons.more_horiz, size: 18, color: Colors.grey.shade500),
      constraints: const BoxConstraints(minWidth: 28, minHeight: 28),
      onSelected: (value) {
        switch (value) {
          case 'toggle_all':
            provider.toggleAllChecklistItems();
            break;
          case 'delete_checked':
            provider.deleteCheckedItems();
            break;
          case 'convert_text':
            provider.toggleChecklistMode();
            break;
          case 'remove_checklist':
            provider.removeChecklistSection();
            break;
        }
      },
      itemBuilder: (context) => [
        PopupMenuItem(
          value: 'toggle_all',
          child: Row(
            children: [
              Icon(
                provider.allItemsChecked
                    ? Icons.radio_button_unchecked
                    : Icons.check_circle_outline,
                size: 18,
              ),
              const SizedBox(width: 10),
              Text(
                provider.allItemsChecked
                    ? 'Uncheck all items'
                    : 'Check all items',
              ),
            ],
          ),
        ),
        if (provider.completedCount > 0)
          const PopupMenuItem(
            value: 'delete_checked',
            child: Row(
              children: [
                Icon(
                  Icons.delete_sweep_outlined,
                  size: 18,
                  color: AppColors.error,
                ),
                SizedBox(width: 10),
                Text(
                  'Delete checked items',
                  style: TextStyle(color: AppColors.error),
                ),
              ],
            ),
          ),
        const PopupMenuItem(
          value: 'convert_text',
          child: Row(
            children: [
              Icon(Icons.notes_outlined, size: 18),
              SizedBox(width: 10),
              Text('Convert to plain text'),
            ],
          ),
        ),
        const PopupMenuItem(
          value: 'remove_checklist',
          child: Row(
            children: [
              Icon(
                Icons.close_rounded,
                size: 18,
                color: AppColors.error,
              ),
              SizedBox(width: 10),
              Text(
                'Remove checklist',
                style: TextStyle(color: AppColors.error),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildUncheckedList(List<ChecklistItem> unchecked) {
    return ReorderableListView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      buildDefaultDragHandles: false,
      itemCount: unchecked.length,
      onReorderItem: provider.reorderUncheckedItem,
      proxyDecorator: (child, index, animation) {
        return Material(
          elevation: 2,
          color: const Color(0xFFF3F4F6),
          borderRadius: BorderRadius.circular(12),
          child: child,
        );
      },
      itemBuilder: (context, index) {
        final item = unchecked[index];
        final realIndex = provider.checklistItems.indexOf(item);
        return ReorderableDelayedDragStartListener(
          key: ObjectKey(item),
          index: index,
          child: _ChecklistCardRow(
            item: item,
            realIndex: realIndex,
            provider: provider,
          ),
        );
      },
    );
  }

  Widget _buildAddItemButton() {
    return InkWell(
      onTap: provider.addChecklistItem,
      borderRadius: BorderRadius.circular(10),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 6.0, horizontal: 2.0),
        child: Row(
          children: [
            Icon(Icons.add_rounded, color: Colors.grey.shade500, size: 18),
            const SizedBox(width: 10),
            Text(
              'List item',
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w500,
                color: Colors.grey.shade500,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ChecklistCardRow extends StatefulWidget {
  final ChecklistItem item;
  final int realIndex;
  final NoteEditorProvider provider;

  const _ChecklistCardRow({
    super.key,
    required this.item,
    required this.realIndex,
    required this.provider,
  });

  @override
  State<_ChecklistCardRow> createState() => _ChecklistCardRowState();
}

class _ChecklistCardRowState extends State<_ChecklistCardRow> {
  @override
  void initState() {
    super.initState();
    _attachKeyHandler();
  }

  @override
  void didUpdateWidget(covariant _ChecklistCardRow oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.item != widget.item ||
        oldWidget.realIndex != widget.realIndex ||
        oldWidget.provider != widget.provider) {
      _attachKeyHandler();
    }
  }

  void _attachKeyHandler() {
    widget.item.focusNode.onKeyEvent = (node, event) {
      if (event is KeyDownEvent &&
          event.logicalKey == LogicalKeyboardKey.backspace) {
        final selection = widget.item.controller.selection;
        final isComposing = widget.item.controller.value.composing.isValid &&
            !widget.item.controller.value.composing.isCollapsed;
        if (!isComposing &&
            selection.isCollapsed &&
            selection.baseOffset == 0) {
          widget.provider.handleBackspaceAtStart(widget.realIndex);
          return KeyEventResult.handled;
        }
      }
      return KeyEventResult.ignored;
    };
  }

  @override
  Widget build(BuildContext context) {
    final isChecked = widget.item.isChecked;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(top: 3.0),
            child: Transform.scale(
              scale: 1.05,
              child: Checkbox(
                value: isChecked,
                onChanged: (val) =>
                    widget.provider.toggleChecklistItem(widget.realIndex, val),
                shape: const CircleBorder(),
                activeColor: AppColors.primary,
                checkColor: Colors.white,
                side: BorderSide(color: Colors.grey.shade400, width: 1.5),
                visualDensity: VisualDensity.compact,
                materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
              ),
            ),
          ),
          const SizedBox(width: 6),
          Expanded(
            child: TextField(
              controller: widget.item.controller,
              focusNode: widget.item.focusNode,
              maxLines: null,
              keyboardType: TextInputType.multiline,
              textInputAction: TextInputAction.newline,
              style: TextStyle(
                fontSize: 15,
                height: 1.4,
                decoration: isChecked ? TextDecoration.lineThrough : null,
                decorationColor: Colors.grey.shade500,
                color: isChecked ? Colors.grey.shade500 : AppColors.textPrimary,
              ),
              decoration: const InputDecoration(
                hintText: 'List item',
                hintStyle: TextStyle(color: Colors.black26),
                filled: false,
                border: InputBorder.none,
                focusedBorder: InputBorder.none,
                enabledBorder: InputBorder.none,
                isDense: true,
                contentPadding: EdgeInsets.symmetric(vertical: 8),
              ),
              onEditingComplete: () =>
                  widget.provider.handleItemSubmitted(widget.realIndex),
              onChanged: (val) {
                if (val.contains('\n')) {
                  widget.provider.handlePasteOrMultiline(widget.realIndex, val);
                }
              },
            ),
          ),
          IconButton(
            tooltip: 'Delete item',
            icon: Icon(Icons.close_rounded, color: Colors.grey.shade400, size: 17),
            splashRadius: 16,
            visualDensity: VisualDensity.compact,
            padding: const EdgeInsets.only(top: 8),
            constraints: const BoxConstraints(minWidth: 28, minHeight: 28),
            onPressed: () =>
                widget.provider.removeChecklistItemWithFocus(widget.realIndex),
          ),
        ],
      ),
    );
  }
}
