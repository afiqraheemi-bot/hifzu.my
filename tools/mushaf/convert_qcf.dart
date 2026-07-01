import 'dart:convert';
import 'dart:io';

/// Draft converter entry point for future QCF/QPC Mushaf datasets.
///
/// This is intentionally infrastructure-only. It does not run in Flutter and
/// does not modify production widgets. The first implementation should parse a
/// licensed external dataset and emit HIFZU's internal JSON schema under:
///
///   mobile/assets/quran/mushaf/
///
/// Example:
///
///   dart run tools/mushaf/convert_qcf.dart \
///     --source path/to/source \
///     --out mobile/assets/quran/mushaf \
///     --dataset-version 0.1.0
void main(List<String> args) {
  final parsed = _parseArgs(args);

  if (parsed['help'] == 'true') {
    _printUsage();
    return;
  }

  final source = parsed['source'];
  final out = parsed['out'];
  final datasetVersion = parsed['dataset-version'];

  if (source == null || out == null || datasetVersion == null) {
    _printUsage();
    stderr.writeln(
      'Missing required arguments: --source, --out, --dataset-version',
    );
    exitCode = 64;
    return;
  }

  final sourceDir = Directory(source);
  if (!sourceDir.existsSync()) {
    stderr.writeln('Source directory does not exist: $source');
    exitCode = 66;
    return;
  }

  final outDir = Directory(out)..createSync(recursive: true);

  final manifest = <String, Object?>{
    'schema_version': 1,
    'dataset_id': 'hifzu_mushaf_draft',
    'dataset_version': datasetVersion,
    'source': sourceDir.absolute.path,
    'source_version': 'TBD',
    'source_license': 'TBD',
    'page_count': 0,
    'generated_at': DateTime.now().toUtc().toIso8601String(),
    'generator': 'tools/mushaf/convert_qcf.dart',
    'status': 'draft_manifest_only',
    'checksums': <String, String>{
      'pages': 'sha256:TBD',
      'glyphs': 'sha256:TBD',
      'words': 'sha256:TBD',
      'coordinates': 'sha256:TBD',
      'fonts': 'sha256:TBD',
    },
  };

  final metadataDir = Directory('${outDir.path}/metadata')
    ..createSync(recursive: true);
  final manifestFile = File('${metadataDir.path}/manifest.draft.json');

  const encoder = JsonEncoder.withIndent('  ');
  manifestFile.writeAsStringSync('${encoder.convert(manifest)}\n');

  stdout.writeln('Draft manifest written: ${manifestFile.path}');
  stdout.writeln(
    'Next: implement source parser, checksum generation, and integrity checks.',
  );
}

Map<String, String> _parseArgs(List<String> args) {
  final result = <String, String>{};

  for (var i = 0; i < args.length; i++) {
    final arg = args[i];
    if (arg == '--help' || arg == '-h') {
      result['help'] = 'true';
      continue;
    }

    if (!arg.startsWith('--')) {
      continue;
    }

    final key = arg.substring(2);
    if (i + 1 >= args.length || args[i + 1].startsWith('--')) {
      result[key] = 'true';
      continue;
    }

    result[key] = args[++i];
  }

  return result;
}

void _printUsage() {
  stdout.writeln('''
Usage:
  dart run tools/mushaf/convert_qcf.dart \\
    --source <external_dataset_dir> \\
    --out mobile/assets/quran/mushaf \\
    --dataset-version <semver>

This draft tool currently writes a manifest skeleton only.
''');
}
