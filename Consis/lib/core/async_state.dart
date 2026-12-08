/// Minimal three-state wrapper used by every controller.
///
/// UI renders one of loading / data / error; empty is a property of the data,
/// not a fourth state, so screens can offer "isi contoh" inside data.
sealed class AsyncState<T> {
  const AsyncState();

  bool get isLoading => this is AsyncLoading<T>;
  bool get hasData => this is AsyncData<T>;
  bool get hasError => this is AsyncError<T>;

  T? get dataOrNull => switch (this) {
    AsyncData<T>(:final T data) => data,
    _ => null,
  };
}

class AsyncLoading<T> extends AsyncState<T> {
  const AsyncLoading();
}

class AsyncData<T> extends AsyncState<T> {
  const AsyncData(this.data);

  final T data;
}

class AsyncError<T> extends AsyncState<T> {
  const AsyncError(this.message);

  final String message;
}

/// The friendly copy required by the design when a query fails.
const String kLoadErrorMessage = 'Gagal memuat data. Coba lagi.';
