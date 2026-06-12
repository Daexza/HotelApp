import '../services/api_service.dart';

class FavoriteService {

  static final FavoriteService _instance =
      FavoriteService._internal();

  factory FavoriteService() => _instance;

  FavoriteService._internal();

  // =========================
  // LOCAL CACHE
  // =========================
  final Set<String> _favoriteIds = {};

  // =========================
  // INIT
  // =========================
  bool _initialized = false;

  // =========================
  // LISTENERS
  // =========================
  final List<void Function()> _listeners =
      [];

  void addListener(
    void Function() listener,
  ) {

    if (!_listeners.contains(listener)) {
      _listeners.add(listener);
    }
  }

  void removeListener(
    void Function() listener,
  ) {

    _listeners.remove(listener);
  }

  void _notify() {

    for (final listener
        in List.from(_listeners)) {

      listener();
    }
  }

  // =========================
  // CHECK
  // =========================
  bool isFavorite(dynamic id) {

    return _favoriteIds.contains(
      id.toString(),
    );
  }

  // =========================
  // INIT FROM SERVER
  // =========================
  Future<void> init(
    String username,
  ) async {

    if (_initialized) return;

    try {

      final response =
          await ApiService.getFavorites(
        username,
      );

      if (response['status'] == 'ok') {

        final data =
            List.from(
          response['data'] ?? [],
        );

        _favoriteIds.clear();

        print('GET FAVORITES RESPONSE = $response');
        print('FAVORITES DATA = $data');

        for (final item in data) {

          _favoriteIds.add(
            item['id']
                .toString(),
          );
        }
        print('FAVORITE IDS = $_favoriteIds');
        _notify();
      }

    } catch (_) {}

    _initialized = true;
  }

  // =========================
  // TOGGLE
  // =========================
  Future<void> toggle({
    required int placeId,
    required String username,
  }) async {

    final id =
        placeId.toString();

    // =====================
    // LOCAL REALTIME
    // =====================
    if (_favoriteIds.contains(id)) {

      _favoriteIds.remove(id);

    } else {

      _favoriteIds.add(id);
    }

    // realtime update UI
    _notify();

    // =====================
    // BACKGROUND API
    // =====================
    try {

      await ApiService.toggleFavorite(
        placeId: placeId,
        username: username,
      );

    } catch (_) {}
  }

  // =========================
  // GET ALL IDS
  // =========================
  List<String> get ids {

    return _favoriteIds.toList();
  }

  // =========================
  // CLEAR
  // =========================
  void clear() {

    _favoriteIds.clear();

    _initialized = false;

    _notify();
  }
}
