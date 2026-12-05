import '../../../core/ids.dart';
import '../../../core/time/clock.dart';
import '../data/events_repository.dart';

/// Domain use case for creating a new calendar event.
///
/// Encapsulates validation rules and coordinates with the repository.
/// Keeps business logic out of the data and presentation layers.
class CreateEventUseCase {
  const CreateEventUseCase(this._repository, this._clock);

  final EventsRepository _repository;
  final Clock _clock;

  /// Creates an event after domain validation.
  /// Throws [EventValidationException] on invalid input.
  Future<String> call(EventDraft draft) async {
    // Domain-level validation can be extended here without touching data layer.
    // (Currently delegates to repository which already validates; can be moved fully later.)
    final id = await _repository.create(draft);
    // Future: side effects like scheduling notifications could live here or in an event bus.
    return id;
  }
}

/// Provider for the use case. Wire it in application layer providers.
final createEventUseCaseProvider = Provider<CreateEventUseCase>((ref) {
  return CreateEventUseCase(
    ref.watch(eventsRepositoryProvider),
    ref.watch(clockProvider),
  );
});
