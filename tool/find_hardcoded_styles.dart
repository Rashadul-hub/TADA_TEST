import 'dart:io';

/// Migration analysis script to identify hardcoded TextStyle instances
///
/// This script scans all .dart files in the lib/ directory and identifies:
/// 1. TextStyle( constructor calls with inline properties
/// 2. GoogleFonts.poppins( calls that should use AppTypography
/// 3. Theme.of(context).textTheme usage that could be migrated
///
/// Usage: dart tool/find_hardcoded_styles.dart

void main() {
  print('🔍 Scanning lib/ directory for hardcoded text styles...\n');

  final libDir = Directory('lib');
  if (!libDir.existsSync()) {
    print('❌ Error: lib/ directory not found');
    exit(1);
  }

  final dartFiles = libDir
      .listSync(recursive: true)
      .whereType<File>()
      .where((f) => f.path.endsWith('.dart'))
      .toList();

  print('📁 Found ${dartFiles.length} Dart files\n');

  final results = <String, FileAnalysis>{};
  int totalTextStyleCount = 0;
  int totalGoogleFontsCount = 0;
  int totalThemeTextThemeCount = 0;

  for (final file in dartFiles) {
    final analysis = analyzeFile(file);
    if (analysis.hasIssues) {
      results[file.path] = analysis;
      totalTextStyleCount += analysis.textStyleCount;
      totalGoogleFontsCount += analysis.googleFontsCount;
      totalThemeTextThemeCount += analysis.themeTextThemeCount;
    }
  }

  // Print results
  print('═══════════════════════════════════════════════════════════════');
  print('📊 MIGRATION ANALYSIS RESULTS');
  print('═══════════════════════════════════════════════════════════════\n');

  if (results.isEmpty) {
    print('✅ No hardcoded text styles found!');
    print('   All files are already using the centralized typography system.\n');
    return;
  }

  print('Found issues in ${results.length} files:\n');
  print('  • TextStyle( constructors: $totalTextStyleCount');
  print('  • GoogleFonts.poppins( calls: $totalGoogleFontsCount');
  print('  • Theme.of(context).textTheme: $totalThemeTextThemeCount');
  print('\n═══════════════════════════════════════════════════════════════\n');

  // Sort files by priority (high-priority files first)
  final highPriorityFiles = [
    'mixed_mode_active_screen.dart',
    'dashboard_screen.dart',
    'private_visit_summary_screen.dart',
    'visit_stats_card.dart',
    'location_search_field.dart',
  ];

  final sortedFiles = results.entries.toList()
    ..sort((a, b) {
      final aIsHighPriority = highPriorityFiles.any((f) => a.key.contains(f));
      final bIsHighPriority = highPriorityFiles.any((f) => b.key.contains(f));

      if (aIsHighPriority && !bIsHighPriority) return -1;
      if (!aIsHighPriority && bIsHighPriority) return 1;

      // Sort by total issue count
      final aTotal = a.value.textStyleCount +
          a.value.googleFontsCount +
          a.value.themeTextThemeCount;
      final bTotal = b.value.textStyleCount +
          b.value.googleFontsCount +
          b.value.themeTextThemeCount;

      return bTotal.compareTo(aTotal);
    });

  // Print detailed results
  for (final entry in sortedFiles) {
    final relativePath = entry.key.replaceFirst('lib/', '');
    final analysis = entry.value;
    final isHighPriority =
        highPriorityFiles.any((f) => entry.key.contains(f));

    print('${isHighPriority ? "🔴 HIGH PRIORITY" : "📄"} $relativePath');
    if (analysis.textStyleCount > 0) {
      print('   • ${analysis.textStyleCount} TextStyle( constructor(s)');
      for (final line in analysis.textStyleLines.take(3)) {
        print('     Line $line');
      }
      if (analysis.textStyleLines.length > 3) {
        print('     ... and ${analysis.textStyleLines.length - 3} more');
      }
    }
    if (analysis.googleFontsCount > 0) {
      print('   • ${analysis.googleFontsCount} GoogleFonts.poppins( call(s)');
      for (final line in analysis.googleFontsLines.take(3)) {
        print('     Line $line');
      }
      if (analysis.googleFontsLines.length > 3) {
        print('     ... and ${analysis.googleFontsLines.length - 3} more');
      }
    }
    if (analysis.themeTextThemeCount > 0) {
      print(
          '   • ${analysis.themeTextThemeCount} Theme.of(context).textTheme usage(s)');
    }
    print('');
  }

  print('═══════════════════════════════════════════════════════════════');
  print('📋 MIGRATION CHECKLIST');
  print('═══════════════════════════════════════════════════════════════\n');

  print('High Priority Files (migrate first):');
  for (final fileName in highPriorityFiles) {
    final hasIssues = results.keys.any((path) => path.contains(fileName));
    print('  ${hasIssues ? "[ ]" : "[✓]"} $fileName');
  }

  print('\nOther Files: ${results.length - highPriorityFiles.where((f) => results.keys.any((path) => path.contains(f))).length} files');

  print('\n═══════════════════════════════════════════════════════════════');
  print('💡 NEXT STEPS');
  print('═══════════════════════════════════════════════════════════════\n');

  print('1. Start with high-priority files');
  print('2. Replace TextStyle( with AppTypography methods');
  print('3. Replace GoogleFonts.poppins( with AppTypography methods');
  print('4. Test visual appearance after each migration');
  print('5. Run flutter analyze to check for errors');
  print('6. Commit changes incrementally\n');
}

/// Analyze a single file for hardcoded text styles
FileAnalysis analyzeFile(File file) {
  final content = file.readAsStringSync();
  final lines = content.split('\n');

  final textStyleLines = <int>[];
  final googleFontsLines = <int>[];
  final themeTextThemeLines = <int>[];

  for (var i = 0; i < lines.length; i++) {
    final line = lines[i];
    final lineNumber = i + 1;

    // Skip comments
    if (line.trim().startsWith('//')) continue;

    // Find TextStyle( constructors (but not in imports or class definitions)
    if (line.contains('TextStyle(') &&
        !line.contains('import') &&
        !line.contains('class ') &&
        !line.contains('extends ') &&
        !line.contains('implements ')) {
      textStyleLines.add(lineNumber);
    }

    // Find GoogleFonts.poppins( calls
    if (line.contains('GoogleFonts.poppins(')) {
      googleFontsLines.add(lineNumber);
    }

    // Find Theme.of(context).textTheme usage
    if (line.contains('Theme.of(context).textTheme') &&
        !line.contains('import')) {
      themeTextThemeLines.add(lineNumber);
    }
  }

  return FileAnalysis(
    textStyleCount: textStyleLines.length,
    googleFontsCount: googleFontsLines.length,
    themeTextThemeCount: themeTextThemeLines.length,
    textStyleLines: textStyleLines,
    googleFontsLines: googleFontsLines,
    themeTextThemeLines: themeTextThemeLines,
  );
}

/// Analysis results for a single file
class FileAnalysis {
  final int textStyleCount;
  final int googleFontsCount;
  final int themeTextThemeCount;
  final List<int> textStyleLines;
  final List<int> googleFontsLines;
  final List<int> themeTextThemeLines;

  FileAnalysis({
    required this.textStyleCount,
    required this.googleFontsCount,
    required this.themeTextThemeCount,
    required this.textStyleLines,
    required this.googleFontsLines,
    required this.themeTextThemeLines,
  });

  bool get hasIssues =>
      textStyleCount > 0 || googleFontsCount > 0 || themeTextThemeCount > 0;
}
