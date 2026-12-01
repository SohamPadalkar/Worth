import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/database/database_provider.dart';
import '../../core/services/backup_service.dart';
import '../../core/services/csv_export_service.dart';

final backupServiceProvider = Provider<BackupService>(
  (ref) => BackupService(ref.watch(databaseProvider)),
);

final csvExportServiceProvider = Provider<CsvExportService>(
  (ref) => CsvExportService(ref.watch(databaseProvider)),
);
