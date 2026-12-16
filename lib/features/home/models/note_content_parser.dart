class ParsedChecklistItem {
  final bool isChecked;
  final String text;

  const ParsedChecklistItem({
    required this.isChecked,
    required this.text,
  });
}

class ParsedNoteContent {
  static const String defaultChecklistTitle = 'NEXT STEPS';

  final String bodyText;
  final String checklistTitle;
  final List<ParsedChecklistItem> items;
  final bool hasChecklist;

  const ParsedNoteContent({
    required this.bodyText,
    this.checklistTitle = defaultChecklistTitle,
    this.items = const [],
    this.hasChecklist = false,
  });

  int get completedCount => items.where((item) => item.isChecked).length;

  /// Clean preview text for note cards on the home screen.
  String get previewText {
    if (bodyText.isNotEmpty) return bodyText;
    if (items.isEmpty) return '';
    return items
        .map((item) => '${item.isChecked ? '☑' : '☐'} ${item.text}')
        .join('\n');
  }
}

class NoteContentParser {
  static final RegExp checklistLineRegex =
      RegExp(r'^(?:☐|☑)(?:\s|$)', multiLine: true);
  static final RegExp _singleChecklistLineRegex = RegExp(r'^(?:☐|☑)(?:\s|$)');
  static final RegExp _sectionHeaderRegex = RegExp(r'^\[([^\[\]]+)\]$');

  static ParsedNoteContent parse(String? rawContent) {
    if (rawContent == null || rawContent.isEmpty) {
      return const ParsedNoteContent(bodyText: '');
    }

    if (!checklistLineRegex.hasMatch(rawContent)) {
      return ParsedNoteContent(bodyText: rawContent);
    }

    final lines = rawContent
        .split(RegExp(r'\r?\n'))
        .map((line) => line.replaceAll('\r', '').trimRight())
        .toList();

    final firstChecklistIndex = lines.indexWhere(
      (line) => _singleChecklistLineRegex.hasMatch(line),
    );

    if (firstChecklistIndex == -1) {
      return ParsedNoteContent(bodyText: rawContent);
    }

    String checklistTitle = ParsedNoteContent.defaultChecklistTitle;
    int bodyEndIndex = firstChecklistIndex;

    // Detect optional [SECTION HEADER] line immediately before checklist lines
    int lookbackIndex = firstChecklistIndex - 1;
    while (lookbackIndex >= 0 && lines[lookbackIndex].trim().isEmpty) {
      lookbackIndex--;
    }
    if (lookbackIndex >= 0) {
      final headerMatch =
          _sectionHeaderRegex.firstMatch(lines[lookbackIndex].trim());
      if (headerMatch != null) {
        final parsedTitle = headerMatch.group(1)?.trim() ?? '';
        if (parsedTitle.isNotEmpty) {
          checklistTitle = parsedTitle;
        }
        bodyEndIndex = lookbackIndex;
      }
    }

    final bodyLines = List<String>.from(lines.sublist(0, bodyEndIndex));
    while (bodyLines.isNotEmpty && bodyLines.last.trim().isEmpty) {
      bodyLines.removeLast();
    }

    final parsedItems = <ParsedChecklistItem>[];
    for (int i = firstChecklistIndex; i < lines.length; i++) {
      final line = lines[i];
      if (line.isEmpty) continue;
      if (line.startsWith('☑ ')) {
        parsedItems.add(
          ParsedChecklistItem(isChecked: true, text: line.substring(2)),
        );
      } else if (line == '☑') {
        parsedItems.add(const ParsedChecklistItem(isChecked: true, text: ''));
      } else if (line.startsWith('☐ ')) {
        parsedItems.add(
          ParsedChecklistItem(isChecked: false, text: line.substring(2)),
        );
      } else if (line == '☐') {
        parsedItems.add(const ParsedChecklistItem(isChecked: false, text: ''));
      } else {
        parsedItems.add(ParsedChecklistItem(isChecked: false, text: line));
      }
    }

    return ParsedNoteContent(
      bodyText: bodyLines.join('\n'),
      checklistTitle: checklistTitle,
      items: parsedItems,
      hasChecklist: true,
    );
  }

  static String serialize({
    required String bodyText,
    required bool includeChecklist,
    required String checklistTitle,
    required List<ParsedChecklistItem> items,
  }) {
    final trimmedBody = bodyText.trim();
    final nonEmptyItems =
        items.where((item) => item.text.trim().isNotEmpty).toList();

    if (!includeChecklist || nonEmptyItems.isEmpty) {
      return trimmedBody;
    }

    final normalizedTitle = checklistTitle.trim().isEmpty
        ? ParsedNoteContent.defaultChecklistTitle
        : checklistTitle.trim();

    final checklistLines = nonEmptyItems
        .map((item) => '${item.isChecked ? '☑ ' : '☐ '}${item.text.trim()}')
        .join('\n');

    if (trimmedBody.isNotEmpty) {
      return '$trimmedBody\n\n[$normalizedTitle]\n$checklistLines';
    }

    if (normalizedTitle.toUpperCase() !=
        ParsedNoteContent.defaultChecklistTitle) {
      return '[$normalizedTitle]\n$checklistLines';
    }

    return checklistLines;
  }
}
