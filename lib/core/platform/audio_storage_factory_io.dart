import '../database/app_database.dart';
import 'audio_storage_base.dart';
import 'audio_storage_io.dart';

AudioStorage createAudioStorage(AppDatabase db) => IoAudioStorage();
