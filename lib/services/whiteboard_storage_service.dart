import 'dart:convert';

import 'digital_ink_types.dart';
import 'hive_db.dart';

class SavedWhiteboardSpan {
  final String text;
  final String language;
  final double fontSize;
  final int colorValue;
  final bool isBold;

  const SavedWhiteboardSpan({
    required this.text,
    required this.language,
    required this.fontSize,
    required this.colorValue,
    required this.isBold,
  });

  Map<String, dynamic> toJson() => {
        'text': text,
        'language': language,
        'fontSize': fontSize,
        'colorValue': colorValue,
        'isBold': isBold,
      };

  factory SavedWhiteboardSpan.fromJson(Map<String, dynamic> json) {
    return SavedWhiteboardSpan(
      text: (json['text'] as String?) ?? '',
      language: (json['language'] as String?) ?? 'arabiMalayalam',
      fontSize: ((json['fontSize'] as num?) ?? 38.0).toDouble(),
      colorValue: ((json['colorValue'] as num?) ?? 0xFF111827).toInt(),
      isBold: (json['isBold'] as bool?) ?? true,
    );
  }
}

class SavedWhiteboardLine {
  final String id;
  final int indentLevel;
  final String listKind;
  final int listNumber;
  final String primaryLanguage;
  final String? textAlign;
  final List<SavedWhiteboardSpan> spans;

  const SavedWhiteboardLine({
    required this.id,
    this.indentLevel = 0,
    this.listKind = 'none',
    this.listNumber = 1,
    required this.primaryLanguage,
    this.textAlign,
    this.spans = const [],
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'indentLevel': indentLevel,
        'listKind': listKind,
        'listNumber': listNumber,
        'primaryLanguage': primaryLanguage,
        if (textAlign != null) 'textAlign': textAlign,
        'spans': spans.map((s) => s.toJson()).toList(),
      };

  factory SavedWhiteboardLine.fromJson(Map<String, dynamic> json) {
    final rawSpans = (json['spans'] as List<dynamic>?) ?? const [];
    return SavedWhiteboardLine(
      id: (json['id'] as String?) ?? 'line_0',
      indentLevel: ((json['indentLevel'] as num?) ?? 0).toInt(),
      listKind: (json['listKind'] as String?) ?? 'none',
      listNumber: ((json['listNumber'] as num?) ?? 1).toInt(),
      primaryLanguage:
          (json['primaryLanguage'] as String?) ?? 'arabiMalayalam',
      textAlign: json['textAlign'] as String?,
      spans: rawSpans
          .whereType<Map>()
          .map(
            (e) => SavedWhiteboardSpan.fromJson(Map<String, dynamic>.from(e)),
          )
          .toList(),
    );
  }
}

class SavedWhiteboardStroke {
  final List<List<double>> points;
  final int colorValue;
  final double width;

  const SavedWhiteboardStroke({
    required this.points,
    required this.colorValue,
    required this.width,
  });

  Map<String, dynamic> toJson() => {
        'points': points,
        'colorValue': colorValue,
        'width': width,
      };

  factory SavedWhiteboardStroke.fromJson(Map<String, dynamic> json) {
    final rawPts = (json['points'] as List<dynamic>?) ?? const [];
    final parsed = <List<double>>[];
    for (final pt in rawPts) {
      if (pt is List && pt.length >= 2) {
        parsed.add([
          ((pt[0] as num?) ?? 0).toDouble(),
          ((pt[1] as num?) ?? 0).toDouble(),
        ]);
      }
    }
    return SavedWhiteboardStroke(
      points: parsed,
      colorValue: ((json['colorValue'] as num?) ?? 0xFF111827).toInt(),
      width: ((json['width'] as num?) ?? 3.8).toDouble(),
    );
  }
}

class SavedWhiteboardNote {
  final String id;
  final String title;
  final String activeLanguage;
  final bool darkBoard;
  final bool showGrid;
  final List<SavedWhiteboardLine> lines;
  final List<SavedWhiteboardStroke> strokes;
  final int createdAtMs;
  final int updatedAtMs;

  const SavedWhiteboardNote({
    required this.id,
    required this.title,
    required this.activeLanguage,
    required this.darkBoard,
    required this.showGrid,
    required this.lines,
    required this.strokes,
    required this.createdAtMs,
    required this.updatedAtMs,
  });

  String get previewText {
    for (final line in lines) {
      final joined = line.spans.map((s) => s.text).join().trim();
      if (joined.isNotEmpty) return joined;
    }
    return '';
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'activeLanguage': activeLanguage,
        'darkBoard': darkBoard,
        'showGrid': showGrid,
        'lines': lines.map((l) => l.toJson()).toList(),
        'strokes': strokes.map((s) => s.toJson()).toList(),
        'createdAtMs': createdAtMs,
        'updatedAtMs': updatedAtMs,
      };

  factory SavedWhiteboardNote.fromJson(Map<String, dynamic> json) {
    final rawLines = (json['lines'] as List<dynamic>?) ?? const [];
    final rawStrokes = (json['strokes'] as List<dynamic>?) ?? const [];
    final now = DateTime.now().millisecondsSinceEpoch;
    return SavedWhiteboardNote(
      id: (json['id'] as String?) ?? 'wb_$now',
      title: (json['title'] as String?) ?? 'Untitled 1',
      activeLanguage:
          (json['activeLanguage'] as String?) ?? 'arabiMalayalam',
      darkBoard: (json['darkBoard'] as bool?) ?? false,
      showGrid: (json['showGrid'] as bool?) ?? true,
      lines: rawLines
          .whereType<Map>()
          .map(
            (e) => SavedWhiteboardLine.fromJson(Map<String, dynamic>.from(e)),
          )
          .toList(),
      strokes: rawStrokes
          .whereType<Map>()
          .map(
            (e) =>
                SavedWhiteboardStroke.fromJson(Map<String, dynamic>.from(e)),
          )
          .toList(),
      createdAtMs: ((json['createdAtMs'] as num?) ?? now).toInt(),
      updatedAtMs: ((json['updatedAtMs'] as num?) ?? now).toInt(),
    );
  }

  SavedWhiteboardNote copyWith({
    String? title,
    String? activeLanguage,
    bool? darkBoard,
    bool? showGrid,
    List<SavedWhiteboardLine>? lines,
    List<SavedWhiteboardStroke>? strokes,
    int? updatedAtMs,
  }) {
    return SavedWhiteboardNote(
      id: id,
      title: title ?? this.title,
      activeLanguage: activeLanguage ?? this.activeLanguage,
      darkBoard: darkBoard ?? this.darkBoard,
      showGrid: showGrid ?? this.showGrid,
      lines: lines ?? this.lines,
      strokes: strokes ?? this.strokes,
      createdAtMs: createdAtMs,
      updatedAtMs: updatedAtMs ?? this.updatedAtMs,
    );
  }
}

class WhiteboardStorageService {
  WhiteboardStorageService._();

  static const String _storageKey = 'whiteboard_saved_notes_v1';

  static WhiteboardLanguage parseLanguage(String name) {
    for (final lang in WhiteboardLanguage.values) {
      if (lang.name == name) return lang;
    }
    return WhiteboardLanguage.arabiMalayalam;
  }

  static String nextUntitledTitle(List<SavedWhiteboardNote> existing) {
    final regex = RegExp(r'^untitled\s+(\d+)$', caseSensitive: false);
    int maxNum = 0;
    for (final note in existing) {
      final match = regex.firstMatch(note.title.trim());
      if (match != null) {
        final parsed = int.tryParse(match.group(1) ?? '');
        if (parsed != null && parsed > maxNum) {
          maxNum = parsed;
        }
      }
    }
    return 'Untitled ${maxNum + 1}';
  }

  static Future<List<SavedWhiteboardNote>> loadNotes() async {
    try {
      await HiveDb.instance.ensureInitialized();
      final raw = HiveDb.instance.appPrefsBox.get(_storageKey);
      if (raw is! String || raw.isEmpty) return const [];
      final decoded = jsonDecode(raw);
      if (decoded is! List) return const [];
      final notes = decoded
          .whereType<Map>()
          .map(
            (item) => SavedWhiteboardNote.fromJson(
              Map<String, dynamic>.from(item),
            ),
          )
          .toList();
      notes.sort((a, b) => b.updatedAtMs.compareTo(a.updatedAtMs));
      return notes;
    } catch (_) {
      return const [];
    }
  }

  static Future<void> _persistNotes(List<SavedWhiteboardNote> notes) async {
    await HiveDb.instance.ensureInitialized();
    final encoded = jsonEncode(notes.map((n) => n.toJson()).toList());
    await HiveDb.instance.appPrefsBox.put(_storageKey, encoded);
    await HiveDb.instance.appPrefsBox.flush();
  }

  static Future<SavedWhiteboardNote> saveNewNote({
    required String rawTitle,
    required WhiteboardLanguage activeLanguage,
    required bool darkBoard,
    required bool showGrid,
    required List<SavedWhiteboardLine> lines,
    required List<SavedWhiteboardStroke> strokes,
  }) async {
    final current = List<SavedWhiteboardNote>.from(await loadNotes());
    final cleanTitle = rawTitle.trim().isNotEmpty
        ? rawTitle.trim()
        : nextUntitledTitle(current);
    final now = DateTime.now().millisecondsSinceEpoch;
    final note = SavedWhiteboardNote(
      id: 'wb_${now}_${current.length + 1}',
      title: cleanTitle,
      activeLanguage: activeLanguage.name,
      darkBoard: darkBoard,
      showGrid: showGrid,
      lines: lines,
      strokes: strokes,
      createdAtMs: now,
      updatedAtMs: now,
    );
    current.insert(0, note);
    await _persistNotes(current);
    return note;
  }

  static Future<SavedWhiteboardNote> updateNote({
    required String id,
    required String rawTitle,
    required WhiteboardLanguage activeLanguage,
    required bool darkBoard,
    required bool showGrid,
    required List<SavedWhiteboardLine> lines,
    required List<SavedWhiteboardStroke> strokes,
  }) async {
    final current = List<SavedWhiteboardNote>.from(await loadNotes());
    final idx = current.indexWhere((n) => n.id == id);
    final now = DateTime.now().millisecondsSinceEpoch;
    if (idx < 0) {
      return saveNewNote(
        rawTitle: rawTitle,
        activeLanguage: activeLanguage,
        darkBoard: darkBoard,
        showGrid: showGrid,
        lines: lines,
        strokes: strokes,
      );
    }
    final existing = current[idx];
    final cleanTitle =
        rawTitle.trim().isNotEmpty ? rawTitle.trim() : existing.title;
    final updated = existing.copyWith(
      title: cleanTitle,
      activeLanguage: activeLanguage.name,
      darkBoard: darkBoard,
      showGrid: showGrid,
      lines: lines,
      strokes: strokes,
      updatedAtMs: now,
    );
    current.removeAt(idx);
    current.insert(0, updated);
    await _persistNotes(current);
    return updated;
  }

  static Future<List<SavedWhiteboardNote>> renameNote({
    required String id,
    required String newTitle,
  }) async {
    final current = List<SavedWhiteboardNote>.from(await loadNotes());
    final idx = current.indexWhere((n) => n.id == id);
    if (idx >= 0 && newTitle.trim().isNotEmpty) {
      current[idx] = current[idx].copyWith(
        title: newTitle.trim(),
        updatedAtMs: DateTime.now().millisecondsSinceEpoch,
      );
      current.sort((a, b) => b.updatedAtMs.compareTo(a.updatedAtMs));
      await _persistNotes(current);
    }
    return current;
  }

  static Future<List<SavedWhiteboardNote>> deleteNote(String id) async {
    final current = List<SavedWhiteboardNote>.from(await loadNotes());
    current.removeWhere((n) => n.id == id);
    await _persistNotes(current);
    return current;
  }
}
