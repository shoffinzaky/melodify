import 'package:audio_video_progress_bar/audio_video_progress_bar.dart';
import 'package:flutter/material.dart';
import 'package:just_audio/just_audio.dart';
import 'package:on_audio_query/on_audio_query.dart';
import 'package:provider/provider.dart';
import '../../core/theme/app_theme.dart';
import '../../providers/audio_provider.dart';

class PlayerScreen extends StatefulWidget {
  const PlayerScreen({super.key});

  @override
  State<PlayerScreen> createState() => _PlayerScreenState();
}

class _PlayerScreenState extends State<PlayerScreen> with SingleTickerProviderStateMixin {
  late AnimationController _rotationController;

  @override
  void initState() {
    super.initState();
    _rotationController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 25),
    );

    // Sync rotation animation with playing status
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final provider = Provider.of<AudioProvider>(context, listen: false);
      if (provider.isPlaying) {
        _rotationController.repeat();
      }
    });
  }

  @override
  void dispose() {
    _rotationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final audioProvider = Provider.of<AudioProvider>(context);
    final song = audioProvider.currentSong;

    if (song == null) {
      return Scaffold(
        backgroundColor: AppTheme.background,
        appBar: AppBar(title: const Text("Memutar")),
        body: const Center(child: Text("Tidak ada lagu diputar")),
      );
    }

    // Toggle animation rotation based on playing state
    if (audioProvider.isPlaying) {
      if (!_rotationController.isAnimating) {
        _rotationController.repeat();
      }
    } else {
      if (_rotationController.isAnimating) {
        _rotationController.stop();
      }
    }

    final isFav = audioProvider.isSongFavorite(song.id);

    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: AppTheme.backgroundGradient,
        ),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 12.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Top Custom App Bar
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    IconButton(
                      icon: const Icon(Icons.keyboard_arrow_down, size: 30),
                      onPressed: () => Navigator.pop(context),
                    ),
                    const Text(
                      "NOW PLAYING",
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 2,
                        color: AppTheme.textSecondary,
                      ),
                    ),
                    IconButton(
                      icon: Icon(
                        audioProvider.isSleepTimerActive 
                            ? Icons.timer_outlined 
                            : Icons.timer_off_outlined,
                        color: audioProvider.isSleepTimerActive ? AppTheme.accentCyan : AppTheme.textPrimary,
                      ),
                      onPressed: () => _showSleepTimerBottomSheet(context, audioProvider),
                    ),
                  ],
                ),
                const Spacer(),
                
                // Rotating Album Art
                Center(
                  child: RotationTransition(
                    turns: _rotationController,
                    child: Container(
                      width: MediaQuery.of(context).size.width * 0.75,
                      height: MediaQuery.of(context).size.width * 0.75,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        boxShadow: [
                          BoxShadow(
                            color: AppTheme.accentPurple.withValues(alpha: 0.35),
                            blurRadius: 35,
                            spreadRadius: 5,
                            offset: const Offset(0, 5),
                          ),
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.5),
                            blurRadius: 15,
                            spreadRadius: 2,
                          )
                        ],
                      ),
                      child: ClipOval(
                        child: QueryArtworkWidget(
                          id: song.id,
                          type: ArtworkType.AUDIO,
                          nullArtworkWidget: Container(
                            decoration: const BoxDecoration(
                              gradient: AppTheme.primaryGradient,
                            ),
                            child: const Icon(
                              Icons.music_note,
                              color: Colors.white,
                              size: 80,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
                const Spacer(),

                // Sleep Timer Countdown Alert (If active)
                if (audioProvider.isSleepTimerActive && audioProvider.sleepTimeRemaining != null)
                  Container(
                    margin: const EdgeInsets.only(bottom: 12),
                    padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 12),
                    decoration: BoxDecoration(
                      color: AppTheme.accentCyan.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: AppTheme.accentCyan.withValues(alpha: 0.3)),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.hourglass_bottom, color: AppTheme.accentCyan, size: 16),
                        const SizedBox(width: 8),
                        Text(
                          "Berhenti otomatis dalam: ${_formatDuration(audioProvider.sleepTimeRemaining!)}",
                          style: const TextStyle(
                            color: AppTheme.accentCyan,
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),

                // Title and Artist with Favorite Button
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            song.title,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 22,
                              fontWeight: FontWeight.bold,
                              color: AppTheme.textPrimary,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            song.artist ?? "Unknown Artist",
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 16,
                              color: AppTheme.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      icon: Icon(
                        isFav ? Icons.favorite : Icons.favorite_border,
                        color: isFav ? AppTheme.accentPink : AppTheme.textPrimary,
                        size: 28,
                      ),
                      onPressed: () {
                        audioProvider.toggleFavoriteStatus(song);
                      },
                    ),
                  ],
                ),
                const SizedBox(height: 24),

                // Seek Progress Bar (Custom design using audio_video_progress_bar)
                ProgressBar(
                  progress: audioProvider.position,
                  buffered: audioProvider.bufferedPosition,
                  total: audioProvider.duration,
                  progressBarColor: AppTheme.accentPurple,
                  baseBarColor: Colors.white.withValues(alpha: 0.1),
                  bufferedBarColor: Colors.white.withValues(alpha: 0.2),
                  thumbColor: Colors.white,
                  thumbGlowColor: AppTheme.accentPurple.withValues(alpha: 0.3),
                  thumbRadius: 7,
                  thumbGlowRadius: 15,
                  timeLabelTextStyle: const TextStyle(
                    color: AppTheme.textSecondary,
                    fontSize: 12,
                  ),
                  onSeek: (duration) {
                    audioProvider.seek(duration);
                  },
                ),
                const SizedBox(height: 16),

                // Control Buttons: Shuffle, Prev, Play/Pause, Next, Repeat
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    // Shuffle
                    IconButton(
                      icon: Icon(
                        Icons.shuffle,
                        color: audioProvider.isShuffleMode 
                            ? AppTheme.accentCyan 
                            : AppTheme.textSecondary,
                        size: 24,
                      ),
                      onPressed: () {
                        audioProvider.toggleShuffle();
                      },
                    ),
                    
                    // Prev
                    IconButton(
                      icon: const Icon(
                        Icons.skip_previous,
                        color: AppTheme.textPrimary,
                        size: 36,
                      ),
                      onPressed: () {
                        audioProvider.skipToPrevious();
                      },
                    ),
                    
                    // Play / Pause Gradient Button
                    GestureDetector(
                      onTap: () {
                        if (audioProvider.isPlaying) {
                          audioProvider.pause();
                        } else {
                          audioProvider.resume();
                        }
                      },
                      child: Container(
                        width: 72,
                        height: 72,
                        decoration: const BoxDecoration(
                          shape: BoxShape.circle,
                          gradient: AppTheme.primaryGradient,
                          boxShadow: [
                            BoxShadow(
                              color: AppTheme.accentPurple,
                              blurRadius: 15,
                              offset: Offset(0, 5),
                            )
                          ],
                        ),
                        child: Icon(
                          audioProvider.isPlaying ? Icons.pause : Icons.play_arrow,
                          color: Colors.white,
                          size: 36,
                        ),
                      ),
                    ),
                    
                    // Next
                    IconButton(
                      icon: const Icon(
                        Icons.skip_next,
                        color: AppTheme.textPrimary,
                        size: 36,
                      ),
                      onPressed: () {
                        audioProvider.skipToNext();
                      },
                    ),

                    // Repeat Modes
                    IconButton(
                      icon: Icon(
                        _getRepeatIcon(audioProvider.loopMode),
                        color: audioProvider.loopMode != LoopMode.off 
                            ? AppTheme.accentCyan 
                            : AppTheme.textSecondary,
                        size: 24,
                      ),
                      onPressed: () {
                        audioProvider.toggleRepeat();
                      },
                    ),
                  ],
                ),
                const Spacer(),
              ],
            ),
          ),
        ),
      ),
    );
  }

  IconData _getRepeatIcon(LoopMode mode) {
    switch (mode) {
      case LoopMode.one:
        return Icons.repeat_one;
      case LoopMode.all:
      default:
        return Icons.repeat;
    }
  }

  String _formatDuration(Duration duration) {
    String twoDigits(int n) => n.toString().padLeft(2, '0');
    final minutes = twoDigits(duration.inMinutes.remainder(60));
    final seconds = twoDigits(duration.inSeconds.remainder(60));
    return "$minutes:$seconds";
  }

  void _showSleepTimerBottomSheet(BuildContext context, AudioProvider provider) {
    final textController = TextEditingController();
    
    showModalBottomSheet(
      context: context,
      backgroundColor: AppTheme.surface,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) {
        return Padding(
          padding: EdgeInsets.fromLTRB(24, 24, 24, MediaQuery.of(context).viewInsets.bottom + 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Text(
                'Sleep Timer (Matikan Otomatis)',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: AppTheme.textPrimary,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 12),
              const Text(
                'Atur waktu dalam menit agar lagu berhenti otomatis.',
                style: TextStyle(color: AppTheme.textSecondary, fontSize: 13),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 24),
              if (provider.isSleepTimerActive) ...[
                Text(
                  'Timer Aktif: Sisa sisa waktu ${provider.sleepTimeRemaining != null ? _formatDuration(provider.sleepTimeRemaining!) : ""}',
                  style: const TextStyle(color: AppTheme.accentCyan, fontWeight: FontWeight.bold),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 16),
                ElevatedButton(
                  onPressed: () {
                    provider.stopSleepTimer();
                    Navigator.pop(context);
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.redAccent,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                  child: const Text('Batalkan Timer', style: TextStyle(color: Colors.white)),
                ),
                const SizedBox(height: 12),
              ],
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: textController,
                      keyboardType: TextInputType.number,
                      autofocus: !provider.isSleepTimerActive,
                      style: const TextStyle(color: AppTheme.textPrimary),
                      decoration: InputDecoration(
                        hintText: 'Contoh: 30',
                        hintStyle: const TextStyle(color: AppTheme.textSecondary),
                        suffixText: 'Menit',
                        suffixStyle: const TextStyle(color: AppTheme.textSecondary),
                        filled: true,
                        fillColor: AppTheme.surfaceVariant,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: BorderSide.none,
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: const BorderSide(color: AppTheme.accentPurple, width: 1.5),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 16),
                  ElevatedButton(
                    onPressed: () {
                      final input = textController.text.trim();
                      final minutes = int.tryParse(input);
                      if (minutes != null && minutes > 0) {
                        provider.startSleepTimer(minutes);
                        Navigator.pop(context);
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text('Pemutar musik akan berhenti otomatis dalam $minutes menit'),
                            backgroundColor: AppTheme.accentCyan,
                          ),
                        );
                      } else {
                        // Show error
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('Masukkan angka menit yang valid'),
                            backgroundColor: Colors.redAccent,
                          ),
                        );
                      }
                    },
                    style: ElevatedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 20),
                      backgroundColor: AppTheme.accentPurple,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                    child: const Text('Set Timer', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              // Preset options for convenience
              Wrap(
                alignment: WrapAlignment.center,
                spacing: 12,
                children: [15, 30, 45, 60].map((mins) {
                  return ChoiceChip(
                    label: Text('$mins Min'),
                    selected: false,
                    onSelected: (_) {
                      provider.startSleepTimer(mins);
                      Navigator.pop(context);
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text('Pemutar musik akan berhenti otomatis dalam $mins menit'),
                          backgroundColor: AppTheme.accentCyan,
                        ),
                      );
                    },
                    backgroundColor: AppTheme.surfaceVariant,
                    labelStyle: const TextStyle(color: AppTheme.textPrimary),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                  );
                }).toList(),
              ),
            ],
          ),
        );
      },
    );
  }
}
