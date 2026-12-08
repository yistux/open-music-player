package com.example.open_music_player

import com.ryanheise.audioservice.AudioServiceActivity

// Must extend AudioServiceActivity (not FlutterActivity) for
// just_audio_background's notification/lockscreen controls to work —
// see audio_service_bootstrap.dart and just_audio_datasource.dart.
class MainActivity : AudioServiceActivity()
