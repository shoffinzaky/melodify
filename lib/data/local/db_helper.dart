import 'package:hive_flutter/hive_flutter.dart';

class DbHelper {
  static const String boxName = 'melodify_box';
  static const String favoritesKey = 'favorites';
  static const String playlistsKey = 'playlists';

  static late Box _box;

  static Future<void> init() async {
    await Hive.initFlutter();
    _box = await Hive.openBox(boxName);
  }

  // --- FAVORITES ---
  static List<int> getFavorites() {
    final List<dynamic>? favs = _box.get(favoritesKey);
    if (favs == null) return [];
    return favs.cast<int>();
  }

  static Future<void> saveFavorites(List<int> favs) async {
    await _box.put(favoritesKey, favs);
  }

  static Future<void> toggleFavorite(int songId) async {
    final favs = getFavorites();
    if (favs.contains(songId)) {
      favs.remove(songId);
    } else {
      favs.add(songId);
    }
    await saveFavorites(favs);
  }

  static bool isFavorite(int songId) {
    return getFavorites().contains(songId);
  }

  // --- CUSTOM PLAYLISTS ---
  // Format: Map<PlaylistName, List<SongId>>
  static Map<String, List<int>> getPlaylists() {
    final Map<dynamic, dynamic>? raw = _box.get(playlistsKey);
    if (raw == null) return {};
    
    final Map<String, List<int>> playlists = {};
    raw.forEach((key, value) {
      if (value is List) {
        playlists[key.toString()] = (value).cast<int>();
      }
    });
    return playlists;
  }

  static Future<void> savePlaylists(Map<String, List<int>> playlists) async {
    await _box.put(playlistsKey, playlists);
  }

  static Future<void> createPlaylist(String name) async {
    final playlists = getPlaylists();
    if (!playlists.containsKey(name)) {
      playlists[name] = [];
      await savePlaylists(playlists);
    }
  }

  static Future<void> deletePlaylist(String name) async {
    final playlists = getPlaylists();
    if (playlists.containsKey(name)) {
      playlists.remove(name);
      await savePlaylists(playlists);
    }
  }

  static Future<void> addSongToPlaylist(String playlistName, int songId) async {
    final playlists = getPlaylists();
    if (playlists.containsKey(playlistName)) {
      if (!playlists[playlistName]!.contains(songId)) {
        playlists[playlistName]!.add(songId);
        await savePlaylists(playlists);
      }
    }
  }

  static Future<void> removeSongFromPlaylist(String playlistName, int songId) async {
    final playlists = getPlaylists();
    if (playlists.containsKey(playlistName)) {
      playlists[playlistName]!.remove(songId);
      await savePlaylists(playlists);
    }
  }
}
