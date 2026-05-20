import 'package:flutter/material.dart';
import 'package:on_audio_query/on_audio_query.dart';
import 'package:provider/provider.dart';
import '../../core/theme/app_theme.dart';
import '../../providers/audio_provider.dart';
import '../widgets/mini_player.dart';
import '../widgets/song_tile.dart';
import 'playlist_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 4, vsync: this);
    
    // Fetch songs on start
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<AudioProvider>(context, listen: false).checkPermissionAndFetchSongs();
    });
  }

  @override
  void dispose() {
    _tabController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final audioProvider = Provider.of<AudioProvider>(context);

    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: AppTheme.backgroundGradient,
        ),
        child: SafeArea(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Custom Header Title
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    ShaderMask(
                      shaderCallback: (bounds) => AppTheme.primaryGradient.createShader(
                        Rect.fromLTWH(0, 0, bounds.width, bounds.height),
                      ),
                      child: const Text(
                        "Melodify",
                        style: TextStyle(
                          fontSize: 28,
                          fontWeight: FontWeight.w900,
                          color: Colors.white,
                          letterSpacing: 0.5,
                        ),
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.refresh, color: AppTheme.textPrimary),
                      onPressed: () {
                        audioProvider.fetchSongs();
                      },
                    ),
                  ],
                ),
              ),

              // Permission check & Loading screen
              if (!audioProvider.hasPermission)
                Expanded(
                  child: _buildPermissionDeniedView(audioProvider),
                )
              else if (audioProvider.isLoading)
                const Expanded(
                  child: Center(
                    child: CircularProgressIndicator(
                      valueColor: AlwaysStoppedAnimation<Color>(AppTheme.accentPurple),
                    ),
                  ),
                )
              else ...[
                // Search Bar
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
                  child: Container(
                    decoration: BoxDecoration(
                      color: AppTheme.surface.withValues(alpha: 0.8),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: Colors.white.withValues(alpha: 0.05)),
                    ),
                    child: TextField(
                      controller: _searchController,
                      style: const TextStyle(color: AppTheme.textPrimary),
                      onChanged: (val) {
                        audioProvider.searchSongs(val);
                      },
                      decoration: InputDecoration(
                        hintText: "Cari lagu atau artis...",
                        hintStyle: const TextStyle(color: AppTheme.textSecondary, fontSize: 14),
                        prefixIcon: const Icon(Icons.search, color: AppTheme.textSecondary),
                        suffixIcon: _searchController.text.isNotEmpty
                            ? IconButton(
                                icon: const Icon(Icons.clear, color: AppTheme.textSecondary),
                                onPressed: () {
                                  _searchController.clear();
                                  audioProvider.searchSongs("");
                                  FocusScope.of(context).unfocus();
                                },
                              )
                            : null,
                        border: InputBorder.none,
                        contentPadding: const EdgeInsets.symmetric(vertical: 12),
                      ),
                    ),
                  ),
                ),

                // Tab Bar Header
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 8.0),
                  child: TabBar(
                    controller: _tabController,
                    isScrollable: false,
                    labelColor: AppTheme.accentPink,
                    unselectedLabelColor: AppTheme.textSecondary,
                    indicatorColor: AppTheme.accentPurple,
                    indicatorSize: TabBarIndicatorSize.label,
                    tabs: const [
                      Tab(text: "Lagu"),
                      Tab(text: "Playlist"),
                      Tab(text: "Artis"),
                      Tab(text: "Favorit"),
                    ],
                  ),
                ),

                // Tab Bar Content View
                Expanded(
                  child: TabBarView(
                    controller: _tabController,
                    children: [
                      _buildSongsTab(audioProvider),
                      _buildPlaylistsTab(audioProvider),
                      _buildArtistsTab(audioProvider),
                      _buildFavoritesTab(audioProvider),
                    ],
                  ),
                ),
                
                // Persistent Mini Player
                const MiniPlayer(),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildPermissionDeniedView(AudioProvider provider) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: AppTheme.accentPurple.withValues(alpha: 0.1),
              ),
              child: const Icon(
                Icons.folder_open,
                size: 80,
                color: AppTheme.accentPurple,
              ),
            ),
            const SizedBox(height: 24),
            const Text(
              "Butuh Izin Penyimpanan",
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: AppTheme.textPrimary,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 12),
            const Text(
              "Melodify perlu mengakses penyimpanan lokal untuk mendeteksi file audio MP3 di hp Anda agar bisa memutarnya secara offline.",
              style: TextStyle(
                color: AppTheme.textSecondary,
                fontSize: 14,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 32),
            ElevatedButton(
              onPressed: () {
                provider.checkPermissionAndFetchSongs();
              },
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
                backgroundColor: AppTheme.accentPurple,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(30),
                ),
                elevation: 5,
              ),
              child: const Text(
                "Berikan Izin",
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // --- TAB 1: ALL SONGS ---
  Widget _buildSongsTab(AudioProvider provider) {
    final songs = provider.songs;

    if (songs.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.library_music_outlined, size: 60, color: AppTheme.textSecondary.withValues(alpha: 0.4)),
            const SizedBox(height: 16),
            const Text(
              "Tidak ada lagu ditemukan",
              style: TextStyle(color: AppTheme.textSecondary, fontSize: 16),
            ),
            const SizedBox(height: 8),
            const Text(
              "Pastikan file audio .mp3 ada di hp Anda.",
              style: TextStyle(color: AppTheme.textSecondary, fontSize: 13),
            ),
          ],
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.only(top: 8, bottom: 20),
      itemCount: songs.length,
      itemBuilder: (context, index) {
        final song = songs[index];
        final isCurrent = provider.currentSong?.id == song.id;

        return SongTile(
          song: song,
          isPlaying: isCurrent,
          onTap: () {
            // Play this song within the context of current list
            provider.playSong(songs, index);
          },
        );
      },
    );
  }

  // --- TAB 2: PLAYLISTS ---
  Widget _buildPlaylistsTab(AudioProvider provider) {
    final playlists = provider.playlists.keys.toList();

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                "Playlist Kustom Anda",
                style: TextStyle(color: AppTheme.textPrimary, fontWeight: FontWeight.bold, fontSize: 16),
              ),
              TextButton.icon(
                onPressed: () => _showCreatePlaylistDialog(context, provider),
                icon: const Icon(Icons.add, size: 18, color: AppTheme.accentCyan),
                label: const Text("Buat Baru", style: TextStyle(color: AppTheme.accentCyan, fontSize: 14)),
              ),
            ],
          ),
        ),
        Expanded(
          child: playlists.isEmpty
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.playlist_add, size: 60, color: AppTheme.textSecondary.withValues(alpha: 0.4)),
                      const SizedBox(height: 16),
                      const Text(
                        "Belum ada playlist kustom",
                        style: TextStyle(color: AppTheme.textSecondary, fontSize: 16),
                      ),
                      const SizedBox(height: 8),
                      const Text(
                        "Tekan tombol tambah untuk membuat album kustom.",
                        style: TextStyle(color: AppTheme.textSecondary, fontSize: 13),
                      ),
                    ],
                  ),
                )
              : ListView.builder(
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  itemCount: playlists.length,
                  itemBuilder: (context, index) {
                    final plName = playlists[index];
                    final count = provider.getSongsInPlaylist(plName).length;

                    return Card(
                      color: AppTheme.surface.withValues(alpha: 0.6),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                      margin: const EdgeInsets.symmetric(vertical: 6, horizontal: 4),
                      child: ListTile(
                        leading: Container(
                          width: 50,
                          height: 50,
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(10),
                            gradient: AppTheme.primaryGradient,
                          ),
                          child: const Icon(Icons.playlist_play, color: Colors.white, size: 28),
                        ),
                        title: Text(
                          plName,
                          style: const TextStyle(fontWeight: FontWeight.bold, color: AppTheme.textPrimary),
                        ),
                        subtitle: Text("$count Lagu", style: const TextStyle(color: AppTheme.textSecondary, fontSize: 12)),
                        trailing: const Icon(Icons.chevron_right, color: AppTheme.textSecondary),
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => PlaylistScreen(playlistName: plName),
                            ),
                          );
                        },
                      ),
                    );
                  },
                ),
        ),
      ],
    );
  }

  // --- TAB 3: ARTISTS ---
  Widget _buildArtistsTab(AudioProvider provider) {
    // Group songs by artist
    final Map<String, List<SongModel>> artistGroups = {};
    for (var song in provider.allSongsRaw) {
      final artist = song.artist ?? "Unknown Artist";
      if (!artistGroups.containsKey(artist)) {
        artistGroups[artist] = [];
      }
      artistGroups[artist]!.add(song);
    }

    final artists = artistGroups.keys.toList()..sort();

    if (artists.isEmpty) {
      return Center(
        child: Text("Tidak ada penyanyi terdeteksi", style: TextStyle(color: AppTheme.textSecondary)),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.only(top: 8, bottom: 20),
      itemCount: artists.length,
      itemBuilder: (context, index) {
        final artist = artists[index];
        final songs = artistGroups[artist]!;

        return Card(
          color: AppTheme.surface.withValues(alpha: 0.6),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          margin: const EdgeInsets.symmetric(vertical: 6, horizontal: 16),
          child: ListTile(
            leading: CircleAvatar(
              backgroundColor: AppTheme.surfaceVariant,
              child: const Icon(Icons.person, color: AppTheme.accentPurple),
            ),
            title: Text(
              artist,
              style: const TextStyle(fontWeight: FontWeight.bold, color: AppTheme.textPrimary),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            subtitle: Text("${songs.length} Lagu", style: const TextStyle(color: AppTheme.textSecondary, fontSize: 12)),
            trailing: const Icon(Icons.play_circle_fill, color: AppTheme.accentPurple, size: 28),
            onTap: () {
              // Play all songs of this artist
              provider.playSong(songs, 0);
            },
          ),
        );
      },
    );
  }

  // --- TAB 4: FAVORITES ---
  Widget _buildFavoritesTab(AudioProvider provider) {
    final favSongs = provider.getFavoriteSongs();

    if (favSongs.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.favorite_border, size: 60, color: AppTheme.textSecondary.withValues(alpha: 0.4)),
            const SizedBox(height: 16),
            const Text(
              "Belum ada lagu favorit",
              style: TextStyle(color: AppTheme.textSecondary, fontSize: 16),
            ),
            const SizedBox(height: 8),
            const Text(
              "Ketuk ikon hati pada lagu yang Anda suka.",
              style: TextStyle(color: AppTheme.textSecondary, fontSize: 13),
            ),
          ],
        ),
      );
    }

    return Column(
      children: [
        if (favSongs.isNotEmpty)
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 8),
            child: Row(
              children: [
                Text("${favSongs.length} Lagu Favorit", style: const TextStyle(color: AppTheme.textSecondary)),
                const Spacer(),
                TextButton.icon(
                  onPressed: () {
                    provider.playSong(favSongs, 0);
                  },
                  icon: const Icon(Icons.play_arrow, color: AppTheme.accentPink),
                  label: const Text("Putar Semua", style: TextStyle(color: AppTheme.accentPink, fontWeight: FontWeight.bold)),
                ),
              ],
            ),
          ),
        Expanded(
          child: ListView.builder(
            padding: const EdgeInsets.only(bottom: 20),
            itemCount: favSongs.length,
            itemBuilder: (context, index) {
              final song = favSongs[index];
              final isCurrent = provider.currentSong?.id == song.id;

              return SongTile(
                song: song,
                isPlaying: isCurrent,
                onTap: () {
                  provider.playSong(favSongs, index);
                },
              );
            },
          ),
        ),
      ],
    );
  }

  void _showCreatePlaylistDialog(BuildContext context, AudioProvider provider) {
    final controller = TextEditingController();
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          backgroundColor: AppTheme.surface,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          title: const Text('Buat Playlist Baru', style: TextStyle(color: AppTheme.textPrimary)),
          content: TextField(
            controller: controller,
            autofocus: true,
            style: const TextStyle(color: AppTheme.textPrimary),
            decoration: const InputDecoration(
              hintText: 'Nama Playlist...',
              hintStyle: TextStyle(color: AppTheme.textSecondary),
              enabledBorder: UnderlineInputBorder(borderSide: BorderSide(color: AppTheme.textSecondary)),
              focusedBorder: UnderlineInputBorder(borderSide: BorderSide(color: AppTheme.accentPurple)),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Batal', style: TextStyle(color: AppTheme.textSecondary)),
            ),
            ElevatedButton(
              onPressed: () {
                final name = controller.text.trim();
                if (name.isNotEmpty) {
                  provider.createNewPlaylist(name);
                  Navigator.pop(context);
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text('Playlist "$name" berhasil dibuat!'),
                      backgroundColor: AppTheme.accentPurple,
                    ),
                  );
                }
              },
              style: ElevatedButton.styleFrom(backgroundColor: AppTheme.accentPurple),
              child: const Text('Buat'),
            ),
          ],
        );
      },
    );
  }
}
