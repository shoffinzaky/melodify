import 'package:flutter/material.dart';
import 'package:just_audio_background/just_audio_background.dart';
import 'package:provider/provider.dart';
import 'core/theme/app_theme.dart';
import 'data/local/db_helper.dart';
import 'presentation/screens/home_screen.dart';
import 'providers/audio_provider.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize Hive local database helper
  await DbHelper.init();

  // Initialize background playback handler
  await JustAudioBackground.init(
    androidNotificationChannelId: 'com.ryanheise.audioservice.channel.audio',
    androidNotificationChannelName: 'Melodify Audio Playback',
    androidNotificationOngoing: true,
    androidNotificationIcon: 'mipmap/ic_launcher',
  );

  runApp(const MelodifyApp());
}

class MelodifyApp extends StatelessWidget {
  const MelodifyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AudioProvider()),
      ],
      child: MaterialApp(
        title: 'Melodify',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.darkTheme,
        home: const HomeScreen(),
      ),
    );
  }
}
