import 'dart:async';
import 'package:flutter/material.dart';
import 'package:just_audio/just_audio.dart';
import 'package:just_audio_background/just_audio_background.dart';
import 'package:on_audio_query/on_audio_query.dart';
import '../data/local/db_helper.dart';

class AudioProvider with ChangeNotifier {
  final AudioPlayer _audioPlayer = AudioPlayer();
  final OnAudioQuery _audioQuery = OnAudioQuery();

  List<SongModel> _songs = [];
  List<SongModel> _filteredSongs = []; // For search
  List<SongModel> _currentPlaylist = [];
  
  bool _hasPermission = false;
  bool _isLoading = false;
  int? _currentIndex;

  // Search query
  String _searchQuery = "";

  // Playback state variables
  Duration _position = Duration.zero;
  Duration _bufferedPosition = Duration.zero;
  Duration _duration = Duration.zero;
  bool _isPlaying = false;
  bool _isShuffleMode = false;
  LoopMode _loopMode = LoopMode.off;

  // Sleep Timer
  Timer? _sleepTimer;
  Duration? _sleepTimeRemaining;
  Timer? _countdownTimer;

  // Playlists map from DB
  Map<String, List<int>> _playlists = {};
  List<int> _favorites = [];

  // Getters
  AudioPlayer get audioPlayer => _audioPlayer;
  List<SongModel> get songs => _filteredSongs.isEmpty && _searchQuery.isEmpty ? _songs : _filteredSongs;
  List<SongModel> get allSongsRaw => _songs;
  List<SongModel> get currentPlaylist => _currentPlaylist;
  bool get hasPermission => _hasPermission;
  bool get isLoading => _isLoading;
  int? get currentIndex => _currentIndex;
  SongModel? get currentSong => (_currentIndex != null && _currentIndex! >= 0 && _currentIndex! < _currentPlaylist.length)
      ? _currentPlaylist[_currentIndex!]
      : null;

  String get searchQuery => _searchQuery;

  // Playback state getters
  Duration get position => _position;
  Duration get bufferedPosition => _bufferedPosition;
  Duration get duration => _duration;
  bool get isPlaying => _isPlaying;
  bool get isShuffleMode => _isShuffleMode;
  LoopMode get loopMode => _loopMode;

  // Sleep timer getters
  Duration? get sleepTimeRemaining => _sleepTimeRemaining;
  bool get isSleepTimerActive => _sleepTimer != null;

  // Playlist / Favorites getters
  Map<String, List<int>> get playlists => _playlists;
  List<int> get favorites => _favorites;

  AudioProvider() {
    _initAudioStreams();
    _loadLocalData();
  }

  // Initialize streams for playback updates
  void _initAudioStreams() {
    // Listen to play/pause state
    _audioPlayer.playingStream.listen((playing) {
      _isPlaying = playing;
      notifyListeners();
    });

    // Listen to current position
    _audioPlayer.positionStream.listen((pos) {
      _position = pos;
      notifyListeners();
    });

    // Listen to buffered position
    _audioPlayer.bufferedPositionStream.listen((buffered) {
      _bufferedPosition = buffered;
      notifyListeners();
    });

    // Listen to duration
    _audioPlayer.durationStream.listen((dur) {
      _duration = dur ?? Duration.zero;
      notifyListeners();
    });

    // Listen to current song index changes (crucial for playlists)
    _audioPlayer.currentIndexStream.listen((index) {
      if (index != null && _currentPlaylist.isNotEmpty) {
        _currentIndex = index;
        notifyListeners();
      }
    });

    // Listen to player state (detect when a song ends to handle transition states if any)
    _audioPlayer.playerStateStream.listen((state) {
      if (state.processingState == ProcessingState.completed) {
        // Handled automatically by ConcatenatingAudioSource, but we can do extra stuff if needed
      }
    });
  }

  // Load favorites & playlists from Hive
  void _loadLocalData() {
    _favorites = DbHelper.getFavorites();
    _playlists = DbHelper.getPlaylists();
    notifyListeners();
  }

  // Check and request permission
  Future<void> checkPermissionAndFetchSongs() async {
    _isLoading = true;
    notifyListeners();

    // Check permission status
    bool permissionStatus = await _audioQuery.permissionsStatus();
    if (!permissionStatus) {
      // Request permission
      permissionStatus = await _audioQuery.permissionsRequest();
    }

    _hasPermission = permissionStatus;

    if (_hasPermission) {
      await fetchSongs();
    } else {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Fetch all songs from storage
  Future<void> fetchSongs() async {
    try {
      _isLoading = true;
      notifyListeners();

      // Query songs from on_audio_query
      final rawSongs = await _audioQuery.querySongs(
        sortType: SongSortType.TITLE,
        orderType: OrderType.ASC_OR_SMALLER,
        uriType: UriType.EXTERNAL,
        ignoreCase: true,
      );

      // Filter out files that are too short (like notification sounds, < 10 seconds)
      _songs = rawSongs.where((song) => (song.duration ?? 0) > 10000).toList();
      _filteredSongs = List.from(_songs);
      
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _isLoading = false;
      notifyListeners();
      debugPrint("Error fetching songs: $e");
    }
  }

  // Search songs by title or artist
  void searchSongs(String query) {
    _searchQuery = query;
    if (query.isEmpty) {
      _filteredSongs = List.from(_songs);
    } else {
      _filteredSongs = _songs.where((song) {
        final title = song.title.toLowerCase();
        final artist = (song.artist ?? "").toLowerCase();
        return title.contains(query.toLowerCase()) || artist.contains(query.toLowerCase());
      }).toList();
    }
    notifyListeners();
  }

  // Play a specific song in a specific playlist context
  Future<void> playSong(List<SongModel> playlist, int initialIndex) async {
    try {
      _currentPlaylist = List.from(playlist);
      _currentIndex = initialIndex;

      // Build ConcatenatingAudioSource for playlist mode (crucial for next/prev)
      final List<AudioSource> audioSources = [];
      for (var song in _currentPlaylist) {
        // We use content:// uri on Android to read the media file safely
        final uri = Uri.parse(song.uri!);
        
        // Artwork Uri
        final artUri = Uri.parse('content://media/external/audio/media/${song.id}/albumart');

        audioSources.add(
          AudioSource.uri(
            uri,
            tag: MediaItem(
              id: song.id.toString(),
              album: song.album ?? "Unknown Album",
              title: song.title,
              artist: song.artist ?? "Unknown Artist",
              artUri: artUri,
            ),
          ),
        );
      }

      final concatenatingSource = ConcatenatingAudioSource(
        children: audioSources,
        useLazyPreparation: true,
      );

      // Set the audio source with initial index
      await _audioPlayer.setAudioSource(
        concatenatingSource,
        initialIndex: initialIndex,
        initialPosition: Duration.zero,
      );

      // Play
      await _audioPlayer.play();
      notifyListeners();
    } catch (e) {
      debugPrint("Error playing song: $e");
    }
  }

  // --- PLAYBACK CONTROLS ---
  Future<void> resume() async {
    if (_currentPlaylist.isEmpty && _songs.isNotEmpty) {
      // If nothing is playing, play first song in the list
      await playSong(_songs, 0);
    } else {
      await _audioPlayer.play();
    }
  }

  Future<void> pause() async {
    await _audioPlayer.pause();
  }

  Future<void> seek(Duration position) async {
    await _audioPlayer.seek(position);
  }

  Future<void> skipToNext() async {
    if (_audioPlayer.hasNext) {
      await _audioPlayer.seekToNext();
    } else {
      // If we are at the end, and repeat mode is off, we can loop to the first song manually
      if (_currentPlaylist.isNotEmpty) {
        await _audioPlayer.seek(Duration.zero, index: 0);
      }
    }
  }

  Future<void> skipToPrevious() async {
    // If the song is played more than 3 seconds, previous will restart the song first
    if (_position.inSeconds > 3) {
      await _audioPlayer.seek(Duration.zero);
    } else if (_audioPlayer.hasPrevious) {
      await _audioPlayer.seekToPrevious();
    } else {
      // Loop to last song
      if (_currentPlaylist.isNotEmpty) {
        await _audioPlayer.seek(Duration.zero, index: _currentPlaylist.length - 1);
      }
    }
  }

  Future<void> toggleShuffle() async {
    _isShuffleMode = !_isShuffleMode;
    await _audioPlayer.setShuffleModeEnabled(_isShuffleMode);
    notifyListeners();
  }

  Future<void> toggleRepeat() async {
    if (_loopMode == LoopMode.off) {
      _loopMode = LoopMode.one; // Repeat one song
    } else if (_loopMode == LoopMode.one) {
      _loopMode = LoopMode.all; // Repeat all songs
    } else {
      _loopMode = LoopMode.off; // Repeat off
    }
    await _audioPlayer.setLoopMode(_loopMode);
    notifyListeners();
  }

  // --- FAVORITES LOGIC ---
  bool isSongFavorite(int songId) {
    return _favorites.contains(songId);
  }

  Future<void> toggleFavoriteStatus(SongModel song) async {
    await DbHelper.toggleFavorite(song.id);
    _loadLocalData(); // reload
  }

  List<SongModel> getFavoriteSongs() {
    return _songs.where((song) => _favorites.contains(song.id)).toList();
  }

  // --- PLAYLIST LOGIC ---
  Future<void> createNewPlaylist(String name) async {
    await DbHelper.createPlaylist(name);
    _loadLocalData();
  }

  Future<void> deleteCustomPlaylist(String name) async {
    await DbHelper.deletePlaylist(name);
    _loadLocalData();
  }

  Future<void> addSongToCustomPlaylist(String playlistName, SongModel song) async {
    await DbHelper.addSongToPlaylist(playlistName, song.id);
    _loadLocalData();
  }

  Future<void> removeSongFromCustomPlaylist(String playlistName, SongModel song) async {
    await DbHelper.removeSongFromPlaylist(playlistName, song.id);
    _loadLocalData();
  }

  List<SongModel> getSongsInPlaylist(String playlistName) {
    final songIds = _playlists[playlistName] ?? [];
    return _songs.where((song) => songIds.contains(song.id)).toList();
  }

  // --- SLEEP TIMER ---
  void startSleepTimer(int minutes) {
    stopSleepTimer(); // Cancel any existing timer

    if (minutes <= 0) return;

    _sleepTimeRemaining = Duration(minutes: minutes);
    notifyListeners();

    // Countdown updates every second
    _countdownTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_sleepTimeRemaining != null) {
        if (_sleepTimeRemaining!.inSeconds > 0) {
          _sleepTimeRemaining = _sleepTimeRemaining! - const Duration(seconds: 1);
          notifyListeners();
        } else {
          _countdownTimer?.cancel();
        }
      }
    });

    // Main action timer
    _sleepTimer = Timer(Duration(minutes: minutes), () async {
      await pause();
      stopSleepTimer();
    });

    notifyListeners();
  }

  void stopSleepTimer() {
    _sleepTimer?.cancel();
    _sleepTimer = null;
    _countdownTimer?.cancel();
    _countdownTimer = null;
    _sleepTimeRemaining = null;
    notifyListeners();
  }

  @override
  void dispose() {
    _audioPlayer.dispose();
    _sleepTimer?.cancel();
    _countdownTimer?.cancel();
    super.dispose();
  }
}
