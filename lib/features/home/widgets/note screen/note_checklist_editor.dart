import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../../../app/theme/app_colors.dart';
import '../../providers/note_editor_provider.dart';

class NoteChecklistHeaderBar extends StatelessWidget {
  final NoteEditorProvider provider;

  const NoteChecklistHeaderBar({super.key, required this.provider});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8.0),
      child: Row(
        children: [
          Expanded(child: _buildProgressIndicator()),
          const SizedBox(width: 8),
          _buildOptionsMenu(),
        ],
      ),
    );
  }

  Widget _buildProgressIndicator() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          '${provider.completedCount} / ${provider.totalCount} completed',
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w500,
            color: Colors.grey.shade600,
          ),
        ),
        const SizedBox(height: 4),
        ClipRRect(
          borderRadius: BorderRadius.circular(4),
          child: LinearProgressIndicator(
            value: provider.checklistProgress,
            minHeight: 4,
            backgroundColor: Colors.grey.shade200,
            valueColor:
            const AlwaysStoppedAnimation<Color>(AppColors.primary),
          ),
        ),
      ],
    );
  }

  Widget _buildOptionsMenu() {
    return PopupMenuButton<String>(
      tooltip: 'Checklist options',
      icon: Icon(Icons.tune, size: 20, color: Colors.grey.shade700),
      onSelected: (value) {
        switch (value) {
          case 'toggle_all':
            provider.toggleAllChecklistItems();
            break;
          case 'delete_checked':
            provider.deleteCheckedItems();
            break;
          case 'plain_text':
            provider.toggleChecklistMode();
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
                    ? Icons.check_box_outline_blank
                    : Icons.done_all,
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
                  color: Colors.redAccent,
                ),
                SizedBox(width: 10),
                Text(
                  'Delete checked items',
                  style: TextStyle(color: Colors.redAccent),
                ),
              ],
            ),
          ),
        const PopupMenuItem(
          value: 'plain_text',
          child: Row(
            children: [
              Icon(Icons.notes_outlined, size: 18),
              SizedBox(width: 10),
              Text('Hide checkboxes'),
            ],
          ),
        ),
      ],
    );
  }
}

class NoteChecklistContent extends StatelessWidget {
  final NoteEditorProvider provider;

  const NoteChecklistContent({super.key, required this.provider});

  @override
  Widget build(BuildContext context) {
    final unchecked = provider.uncheckedItems;
    final checked = provider.checkedItems;

    return CustomScrollView(
      slivers: [
        _buildUncheckedSliver(unchecked),
        _buildAddItemButton(),
        if (checked.isNotEmpty) ...[
          _buildCheckedHeader(checked.length),
          if (provider.showCheckedItems) _buildCheckedSliver(checked),
        ],
        const SliverToBoxAdapter(child: SizedBox(height: 24)),
      ],
    );
  }

  Widget _buildUncheckedSliver(List<ChecklistItem> unchecked) {
    return SliverReorderableList(
      itemCount: unchecked.length,
      onReorderItem: provider.reorderUncheckedItem,
      proxyDecorator: (child, index, animation) {
        return Material(
          elevation: 3,
          color: Colors.white,
          borderRadius: BorderRadius.circular(8),
          child: child,
        );
      },
      itemBuilder: (context, index) {
        final item = unchecked[index];
        final realIndex = provider.checklistItems.indexOf(item);
        return NoteChecklistRow(
          key: ObjectKey(item),
          item: item,
          realIndex: realIndex,
          reorderIndex: index,
          provider: provider,
          canReorder: true,
        );
      },
    );
  }

  Widget _buildAddItemButton() {
    return SliverToBoxAdapter(
      child: InkWell(
        onTap: provider.addChecklistItem,
        borderRadius: BorderRadius.circular(8),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 8.0),
          child: Row(
            children: [
              const SizedBox(width: 24),
              const SizedBox(
                width: 40,
                height: 36,
                child: Icon(Icons.add, color: Colors.grey, size: 22),
              ),
              Text(
                'List item',
                style: TextStyle(fontSize: 16, color: Colors.grey.shade600),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildCheckedHeader(int count) {
    return SliverToBoxAdapter(
      child: Padding(
        padding: const EdgeInsets.only(top: 12.0, bottom: 4.0),
        child: Column(
          children: [
            Divider(height: 1, color: Colors.grey.shade300),
            InkWell(
              onTap: provider.toggleShowCheckedItems,
              borderRadius: BorderRadius.circular(8),
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 8.0),
                child: Row(
                  children: [
                    Icon(
                      provider.showCheckedItems
                          ? Icons.keyboard_arrow_down
                          : Icons.keyboard_arrow_right,
                      color: Colors.grey.shade600,
                      size: 20,
                    ),
                    const SizedBox(width: 6),
                    Text(
                      '$count checked ${count == 1 ? 'item' : 'items'}',
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w500,
                        color: Colors.grey.shade600,
                      ),
                    ),
                    const Spacer(),
                    TextButton(
                      onPressed: provider.deleteCheckedItems,
                      style: TextButton.styleFrom(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 4,
                        ),
                        minimumSize: Size.zero,
                        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      ),
                      child: const Text(
                        'Clear',
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.redAccent,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCheckedSliver(List<ChecklistItem> checked) {
    return SliverList(
      delegate: SliverChildBuilderDelegate(
            (context, index) {
          final item = checked[index];
          final realIndex = provider.checklistItems.indexOf(item);
          return NoteChecklistRow(
            key: ObjectKey(item),
            item: item,
            realIndex: realIndex,
            provider: provider,
            canReorder: false,
          );
        },
        childCount: checked.length,
      ),
    );
  }
}

class NoteChecklistRow extends StatefulWidget {
  final ChecklistItem item;
  final int realIndex;
  final int? reorderIndex;
  final NoteEditorProvider provider;
  final bool canReorder;

  const NoteChecklistRow({
    super.key,
    required this.item,
    required this.realIndex,
    required this.provider,
    required this.canReorder,
    this.reorderIndex,
  });

  @override
  State<NoteChecklistRow> createState() => _NoteChecklistRowState();
}

class _NoteChecklistRowState extends State<NoteChecklistRow> {
  @override
  void initState() {
    super.initState();
    _attachKeyHandler();
  }

  @override
  void didUpdateWidget(covariant NoteChecklistRow oldWidget) {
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
    return Container(
      decoration: BoxDecoration(
        border: Border(
          bottom: BorderSide(color: Colors.grey.shade100, width: 1),
        ),
      ),
      padding: const EdgeInsets.symmetric(vertical: 2.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildDragHandle(),
          _buildCheckbox(),
          Expanded(child: _buildTextField()),
          _buildDeleteButton(),
        ],
      ),
    );
  }

  Widget _buildDragHandle() {
    if (widget.canReorder && widget.reorderIndex != null) {
      return ReorderableDragStartListener(
        index: widget.reorderIndex!,
        child: Padding(
          padding: const EdgeInsets.only(top: 12.0, right: 2.0),
          child: Icon(
            Icons.drag_indicator,
            size: 18,
            color: Colors.grey.shade400,
          ),
        ),
      );
    }
    return const SizedBox(width: 20);
  }

  Widget _buildCheckbox() {
    return Padding(
      padding: const EdgeInsets.only(top: 2.0),
      child: Checkbox(
        value: widget.item.isChecked,
        onChanged: (val) =>
            widget.provider.toggleChecklistItem(widget.realIndex, val),
        activeColor: AppColors.primary,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
        visualDensity: VisualDensity.compact,
      ),
    );
  }

  Widget _buildTextField() {
    final isChecked = widget.item.isChecked;
    return TextField(
      controller: widget.item.controller,
      focusNode: widget.item.focusNode,
      maxLines: null,
      keyboardType: TextInputType.multiline,
      textInputAction: TextInputAction.newline,
      style: TextStyle(
        fontSize: 16,
        height: 1.4,
        decoration: isChecked ? TextDecoration.lineThrough : null,
        decorationColor: Colors.grey,
        color: isChecked ? Colors.grey : Colors.black87,
      ),
      decoration: const InputDecoration(
        hintText: 'List item',
        hintStyle: TextStyle(color: Colors.black26),
        filled: false,
        border: InputBorder.none,
        focusedBorder: InputBorder.none,
        enabledBorder: InputBorder.none,
        isDense: true,
        contentPadding: EdgeInsets.symmetric(vertical: 10),
      ),
      onEditingComplete: () =>
          widget.provider.handleItemSubmitted(widget.realIndex),
      onChanged: (val) {
        if (val.contains('\n')) {
          widget.provider.handlePasteOrMultiline(widget.realIndex, val);
        }
      },
    );
  }

  Widget _buildDeleteButton() {
    return IconButton(
      tooltip: 'Delete item',
      icon: Icon(Icons.close, color: Colors.grey.shade500, size: 19),
      splashRadius: 18,
      visualDensity: VisualDensity.compact,
      padding: const EdgeInsets.only(top: 10),
      constraints: const BoxConstraints(minWidth: 32, minHeight: 32),
      onPressed: () =>
          widget.provider.removeChecklistItemWithFocus(widget.realIndex),
    );
  }
}