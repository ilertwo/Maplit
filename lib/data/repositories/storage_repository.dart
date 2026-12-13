import 'dart:typed_data';
import 'package:supabase_flutter/supabase_flutter.dart';

class StorageRepository {
  final SupabaseClient _client;
  static const String bucketName = 'images';

  StorageRepository({SupabaseClient? client})
      : _client = client ?? Supabase.instance.client;

  Future<String> uploadImage({
    required Uint8List bytes,
    required String folder,
    required String fileName,
  }) async {
    final path = '$folder/${DateTime.now().millisecondsSinceEpoch}_$fileName';

    await _client.storage.from(bucketName).uploadBinary(
      path,
      bytes,
      fileOptions: const FileOptions(
        contentType: 'image/jpeg',
        upsert: true,
      ),
    );

    return _client.storage.from(bucketName).getPublicUrl(path);
  }
}