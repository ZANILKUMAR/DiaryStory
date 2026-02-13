import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'dart:convert';
import 'dart:html' as html;
import 'package:drift/drift.dart' hide Column;
import 'package:diary_story/config/database.dart';
import 'package:diary_story/core/providers/app_providers.dart';
import 'package:diary_story/features/diary/presentation/providers/diary_provider.dart';

/// Backup and restore screen — CSV export & import
class BackupRestoreScreen extends ConsumerStatefulWidget {
  const BackupRestoreScreen({super.key});

  @override
  ConsumerState<BackupRestoreScreen> createState() => _BackupRestoreScreenState();
}

class _BackupRestoreScreenState extends ConsumerState<BackupRestoreScreen> {
  bool _isExporting = false;
  bool _isImporting = false;

  // ---------------------------------------------------------------------------
  //  CSV helpers
  // ---------------------------------------------------------------------------

  /// Escape a field for CSV (RFC 4180): wrap in quotes if it contains comma,
  /// newline or double-quote; double any existing quotes.
  String _csvEscape(String value) {
    if (value.contains(',') || value.contains('\n') || value.contains('"')) {
      return '"${value.replaceAll('"', '""')}"';
    }
    return value;
  }

  /// Parse a single CSV row respecting quoted fields.
  List<String> _parseCsvRow(String row) {
    final fields = <String>[];
    final buffer = StringBuffer();
    bool inQuotes = false;

    for (int i = 0; i < row.length; i++) {
      final ch = row[i];
      if (inQuotes) {
        if (ch == '"') {
          if (i + 1 < row.length && row[i + 1] == '"') {
            buffer.write('"');
            i++; // skip escaped quote
          } else {
            inQuotes = false;
          }
        } else {
          buffer.write(ch);
        }
      } else {
        if (ch == '"') {
          inQuotes = true;
        } else if (ch == ',') {
          fields.add(buffer.toString());
          buffer.clear();
        } else {
          buffer.write(ch);
        }
      }
    }
    fields.add(buffer.toString());
    return fields;
  }

  // ---------------------------------------------------------------------------
  //  EXPORT as CSV
  // ---------------------------------------------------------------------------

  Future<void> _exportCsv() async {
    setState(() => _isExporting = true);

    try {
      final database = ref.read(appDatabaseProvider);
      final entries = await database.getAllDiaryEntries();

      if (entries.isEmpty) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('No entries to export')),
          );
        }
        return;
      }

      // Build CSV
      final buf = StringBuffer();
      buf.writeln('id,title,content,entryDateTime,mood,tags,isFavorite,createdAt,updatedAt');

      for (final e in entries) {
        buf.writeln([
          _csvEscape(e.id),
          _csvEscape(e.title),
          _csvEscape(e.content),
          _csvEscape(e.entryDateTime.toIso8601String()),
          _csvEscape(e.mood),
          _csvEscape(e.tags),
          e.isFavorite ? 'true' : 'false',
          _csvEscape(e.createdAt.toIso8601String()),
          _csvEscape(e.updatedAt.toIso8601String()),
        ].join(','));
      }

      final csvString = buf.toString();
      final filename = 'diary_export_${DateTime.now().millisecondsSinceEpoch}.csv';

      // Trigger browser download
      final bytes = utf8.encode(csvString);
      final blob = html.Blob([bytes], 'text/csv');
      final url = html.Url.createObjectUrlFromBlob(blob);
      html.AnchorElement(href: url)
        ..setAttribute('download', filename)
        ..click();
      html.Url.revokeObjectUrl(url);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Exported ${entries.length} entries as CSV')),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Export failed: $e')),
        );
      }
    } finally {
      setState(() => _isExporting = false);
    }
  }

  // ---------------------------------------------------------------------------
  //  IMPORT from CSV file
  // ---------------------------------------------------------------------------

  Future<void> _importCsv() async {
    // Open a file picker via an HTML input element
    final input = html.FileUploadInputElement()..accept = '.csv';
    input.click();

    input.onChange.listen((event) async {
      final files = input.files;
      if (files == null || files.isEmpty) return;

      setState(() => _isImporting = true);

      try {
        final reader = html.FileReader();
        reader.readAsText(files[0]);

        await reader.onLoadEnd.first;
        final csvString = reader.result as String;

        final lines = const LineSplitter().convert(csvString);
        if (lines.isEmpty) throw Exception('CSV file is empty');

        // Validate header
        final header = lines.first.toLowerCase();
        if (!header.contains('title') || !header.contains('content')) {
          throw Exception('Invalid CSV format — missing required columns (title, content)');
        }

        final headerFields = _parseCsvRow(lines.first);
        final colIndex = <String, int>{};
        for (int i = 0; i < headerFields.length; i++) {
          colIndex[headerFields[i].trim().toLowerCase()] = i;
        }

        final database = ref.read(appDatabaseProvider);
        int imported = 0;
        int skipped = 0;

        for (int i = 1; i < lines.length; i++) {
          final line = lines[i].trim();
          if (line.isEmpty) continue;

          try {
            final fields = _parseCsvRow(line);

            String getField(String name, [String fallback = '']) {
              final idx = colIndex[name];
              if (idx != null && idx < fields.length) return fields[idx];
              return fallback;
            }

            final id = getField('id').isNotEmpty
                ? getField('id')
                : DateTime.now().microsecondsSinceEpoch.toString() + i.toString();
            final title = getField('title');
            final content = getField('content');
            if (title.isEmpty && content.isEmpty) {
              skipped++;
              continue;
            }

            DateTime parseDate(String v, DateTime fallback) {
              try { return DateTime.parse(v); } catch (_) { return fallback; }
            }

            final entryDateTime = parseDate(getField('entrydatetime'), DateTime.now());
            final mood = getField('mood', 'Happy');
            final tags = getField('tags', '[]');
            final isFavorite = getField('isfavorite', 'false').toLowerCase() == 'true';
            final createdAt = parseDate(getField('createdat'), DateTime.now());
            final updatedAt = parseDate(getField('updatedat'), DateTime.now());

            final companion = DiaryEntriesCompanion(
              id: Value(id),
              title: Value(title),
              content: Value(content),
              entryDateTime: Value(entryDateTime),
              mood: Value(mood),
              tags: Value(tags),
              isFavorite: Value(isFavorite),
              createdAt: Value(createdAt),
              updatedAt: Value(updatedAt),
              isDeleted: const Value(false),
              encryptionKey: const Value.absent(),
            );

            await database.insertDiaryEntry(companion);
            imported++;
          } catch (_) {
            skipped++;
          }
        }

        ref.invalidate(diaryEntriesProvider);
        ref.invalidate(diaryEntriesByDateProvider);

        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Imported $imported entries ($skipped skipped)')),
          );
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Import failed: $e')),
          );
        }
      } finally {
        setState(() => _isImporting = false);
      }
    });
  }

  // ---------------------------------------------------------------------------
  //  UI
  // ---------------------------------------------------------------------------

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Export & Import'),
        elevation: 0,
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // Export CSV section
          _buildSection(
            context,
            title: 'Export as CSV',
            icon: Icons.file_download,
            description: 'Download all diary entries as a CSV file',
            isLoading: _isExporting,
            onTap: _exportCsv,
            buttonLabel: 'Export CSV',
          ),
          const SizedBox(height: 24),

          // Import CSV section
          _buildSection(
            context,
            title: 'Import from CSV',
            icon: Icons.file_upload,
            description: 'Select a CSV file to import diary entries',
            isLoading: _isImporting,
            onTap: _importCsv,
            buttonLabel: 'Select CSV File',
          ),
          const SizedBox(height: 24),

          // Information
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.primaryContainer,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'CSV Format',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                ),
                const SizedBox(height: 12),
                Text(
                  '• Export creates a standard CSV with all entry fields\n'
                  '• Import expects columns: title, content (required)\n'
                  '• Optional columns: id, entryDateTime, mood, tags, isFavorite, createdAt, updatedAt\n'
                  '• Duplicate IDs will be skipped\n'
                  '• Data stays on your device — nothing is sent to any server',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSection(
    BuildContext context, {
    required String title,
    required IconData icon,
    required String description,
    required VoidCallback onTap,
    required String buttonLabel,
    required bool isLoading,
  }) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon, color: Theme.of(context).colorScheme.primary, size: 28),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: Theme.of(context).textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.bold,
                            ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        description,
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                              color: Colors.grey.shade600,
                            ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: isLoading ? null : onTap,
                child: isLoading
                    ? const SizedBox(
                        height: 20,
                        width: 20,
                        child: CircularProgressIndicator.adaptive(strokeWidth: 2),
                      )
                    : Text(buttonLabel),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
