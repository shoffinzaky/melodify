import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/theme/app_theme.dart';
import '../../providers/audio_provider.dart';
import '../widgets/song_tile.dart';

class PlaylistScreen extends StatelessWidget {
  final String playlistName;

  const PlaylistScreen({super.key, required this.playlistName});

  @override
  Widget build(BuildContext context) {
    final audioProvider = Provider.of<AudioProvider>(context);
    final playlistSongs = audioProvider.getSongsInPlaylist(playlistName);

    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: AppTheme.backgroundGradient,
        ),
        child: SafeArea(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Custom Header
              Padding(
                padding: const EdgeInsets.all(16.0),
                child: Row(
                  children: [
                    IconButton(
                      icon: const Icon(Icons.arrow_back, color: AppTheme.textPrimary),
                      onPressed: () => Navigator.pop(context),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            "PLAYLIST",
                            style: TextStyle(
                              fontSize: 11,
                              color: AppTheme.textSecondary,
                              fontWeight: FontWeight.bold,
                              letterSpacing: 1.5,
                            ),
                          ),
                          Text(
                            playlistName,
                            style: const TextStyle(
                              fontSize: 24,
                              color: AppTheme.textPrimary,
                              fontWeight: FontWeight.bold,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.delete_outline, color: Colors.redAccent),
                      onPressed: () => _confirmDeletePlaylist(context, audioProvider),
                    ),
                  ],
                ),
              ),

              // Playlist Play All and Shuffle Bar
              if (playlistSongs.isNotEmpty)
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 8.0),
                  child: Row(
                    children: [
                      Text(
                        "${playlistSongs.length} Lagu",
                        style: const TextStyle(color: AppTheme.textSecondary),
                      ),
                      const Spacer(),
                      // Floating Action play button style
                      GestureDetector(
                        onTap: () {
                          audioProvider.playSong(playlistSongs, 0);
                        },
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(24),
                            gradient: AppTheme.primaryGradient,
                          ),
                          child: const Row(
                            children: [
                              Icon(Icons.play_arrow, color: Colors.white, size: 20),
                              SizedBox(width: 8),
                              Text(
                                "Putar Semua",
                                style: TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                        ),
                      )
                    ],
                  ),
                ),

              // Playlist Content
              Expanded(
                child: playlistSongs.isEmpty
                    ? Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.music_off_outlined,
                              size: 70,
                              color: AppTheme.textSecondary.withValues(alpha: 0.4),
                            ),
                            const SizedBox(height: 16),
                            const Text(
                              "Belum ada lagu di playlist ini.",
                              style: TextStyle(color: AppTheme.textSecondary, fontSize: 16),
                            ),
                            const SizedBox(height: 8),
                            const Text(
                              "Tambahkan lagu dari tab Lagu Utama.",
                              style: TextStyle(color: AppTheme.textSecondary, fontSize: 13),
                            ),
                          ],
                        ),
                      )
                    : ListView.builder(
                        itemCount: playlistSongs.length,
                        itemBuilder: (context, index) {
                          final song = playlistSongs[index];
                          final isCurrent = audioProvider.currentSong?.id == song.id;
                          
                          return Dismissible(
                            key: Key('playlist_song_${song.id}'),
                            direction: DismissDirection.endToStart,
                            background: Container(
                              alignment: Alignment.centerRight,
                              padding: const EdgeInsets.only(right: 24),
                              color: Colors.redAccent.withValues(alpha: 0.2),
                              child: const Icon(Icons.delete, color: Colors.redAccent),
                            ),
                            onDismissed: (direction) {
                              audioProvider.removeSongFromCustomPlaylist(playlistName, song);
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text('"${song.title}" dihapus dari playlist'),
                                  backgroundColor: Colors.redAccent,
                                ),
                              );
                            },
                            child: SongTile(
                              song: song,
                              isPlaying: isCurrent,
                              onTap: () {
                                audioProvider.playSong(playlistSongs, index);
                              },
                            ),
                          );
                        },
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _confirmDeletePlaylist(BuildContext context, AudioProvider provider) {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          backgroundColor: AppTheme.surface,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          title: const Text('Hapus Playlist?', style: TextStyle(color: AppTheme.textPrimary)),
          content: Text(
            'Apakah Anda yakin ingin menghapus playlist "$playlistName"? Lagu-lagunya tidak akan terhapus dari hp Anda.',
            style: const TextStyle(color: AppTheme.textSecondary),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Batal', style: TextStyle(color: AppTheme.textSecondary)),
            ),
            ElevatedButton(
              onPressed: () {
                provider.deleteCustomPlaylist(playlistName);
                Navigator.pop(context); // Close dialog
                Navigator.pop(context); // Close screen
              },
              style: ElevatedButton.styleFrom(backgroundColor: Colors.redAccent),
              child: const Text('Hapus'),
            ),
          ],
        );
      },
    );
  }
}
