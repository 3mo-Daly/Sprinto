part of 'theme_cubit.dart';

/// The persisted theme selection. A one-field state, but modeled as a freezed
/// class for consistency with every other Cubit in the app.
@freezed
abstract class ThemeState with _$ThemeState {
  const factory ThemeState({
    @Default(ThemeMode.system) ThemeMode mode,
  }) = _ThemeState;
}
