// lib/features/profile/data/datasources/profile_local_datasource.dart
//
// NOT CURRENTLY USED.
// ProfileRepositoryImpl reads profile data from AuthLocalDataSource
// (user data cached during login) — no separate local datasource needed yet.
//
// This file will be activated when:
// 1. The backend /api/profile endpoint is built
// 2. ProfileRepositoryImpl is updated to use remote + local sync
// 3. Drift encrypted DB is wired for PII storage (R2)

abstract class ProfileLocalDataSource {
  // Reserved for future use
}