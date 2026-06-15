/// Global app configuration flags.
class AppConfig {
  AppConfig._();

  /// Prototype phase: bill UI reads from local submission mirror only.
  /// Set to false once `/api/bills/*` endpoints are deployed.
  static const bool usePrototypeBillMirror = true;

  /// Client demo: show the Last Payment row using the oldest local bill when
  /// none are actually paid, and hide that bill from Pending on the dashboard.
  /// Set to false after the prototype presentation.
  static const bool prototypeDemoShowLastPayment = true;
}
