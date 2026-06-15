import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../services/backend/http_client_service.dart';
import '../services/backend/gps_verification_service.dart';
import '../services/backend/visit_persistence_service.dart';
import '../services/backend/bi_verification_service.dart';
import '../services/backend/error_handler_service.dart';
import '../services/backend/audit_logger.dart';
import '../services/backend/configuration_manager.dart';

/// Provider for SharedPreferences instance
final sharedPreferencesProvider = Provider<SharedPreferences>((ref) {
  throw UnimplementedError('SharedPreferences must be overridden at app initialization');
});

/// Provider for HttpClientService singleton
final httpClientServiceProvider = Provider<HttpClientService>((ref) {
  return HttpClientService();
});

/// Provider for ErrorHandlerService singleton
final errorHandlerServiceProvider = Provider<ErrorHandlerService>((ref) {
  final service = ErrorHandlerService();
  service.initialize();
  return service;
});

/// Provider for AuditLogger singleton
final auditLoggerProvider = Provider<AuditLogger>((ref) {
  return AuditLogger();
});

/// Provider for ConfigurationManager singleton
final configurationManagerProvider = Provider<ConfigurationManager>((ref) {
  final config = ConfigurationManager();
  config.initialize();
  return config;
});

/// Provider for GpsVerificationService
final gpsVerificationServiceProvider = Provider<GpsVerificationService>((ref) {
  final service = GpsVerificationService();
  service.initialize(
    httpClient: ref.watch(httpClientServiceProvider),
    errorHandler: ref.watch(errorHandlerServiceProvider),
    auditLogger: ref.watch(auditLoggerProvider),
  );
  return service;
});

/// Provider for VisitPersistenceService
final visitPersistenceServiceProvider = Provider<VisitPersistenceService>((ref) {
  return VisitPersistenceService(
    httpClient: ref.watch(httpClientServiceProvider),
    errorHandler: ref.watch(errorHandlerServiceProvider),
    auditLogger: ref.watch(auditLoggerProvider),
    config: ref.watch(configurationManagerProvider),
  );
});

/// Provider for BiVerificationService
final biVerificationServiceProvider = Provider<BiVerificationService>((ref) {
  final service = BiVerificationService();
  service.initialize(
    httpClient: ref.watch(httpClientServiceProvider),
    errorHandler: ref.watch(errorHandlerServiceProvider),
    auditLogger: ref.watch(auditLoggerProvider),
  );
  return service;
});
