import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/di/injection_container.dart';
import '../domain/content_credits.dart';

final creditsRepositoryProvider = Provider<CreditsRepository>((ref) => sl());
final contentCreditsProvider = FutureProvider<ContentCredits>(
  (ref) => ref.watch(creditsRepositoryProvider).load(),
);
