import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:image_picker/image_picker.dart';
import '../models/note_model.dart';

class NoteService {
  final SupabaseClient _supabase = Supabase.instance.client;

  String get _currentUserId {
    final user = _supabase.auth.currentUser;
    if (user == null) throw Exception('User is not logged in');
    return user.id;
  }

  /// Ensures a record exists in `profiles` for the logged-in user before writing to `notes`.
  Future<void> _ensureProfileExists() async {
    try {
      final user = _supabase.auth.currentUser;
      if (user == null) return;
      await _supabase.from('profiles').upsert({
        'id': user.id,
        'full_name': user.userMetadata?['name'] ?? user.email?.split('@').first ?? 'User',
      }, onConflict: 'id');
    } catch (e) {
      debugPrint('Profile auto-ensure notice: $e');
    }
  }

  // Upload an image file to Supabase storage bucket 'image_input'
  Future<String> uploadImage(XFile imageFile) async {
    final rawName = imageFile.name;
    final sanitizedName = rawName.replaceAll(RegExp(r'[^a-zA-Z0-9._-]'), '_');
    final fileName = '${DateTime.now().millisecondsSinceEpoch}_$sanitizedName';
    final filePath = '$_currentUserId/$fileName';

    final bytes = await imageFile.readAsBytes();

    final ext = sanitizedName.split('.').last.toLowerCase();
    String contentType;
    switch (ext) {
      case 'png':
        contentType = 'image/png';
        break;
      case 'webp':
        contentType = 'image/webp';
        break;
      case 'gif':
        contentType = 'image/gif';
        break;
      case 'jpg':
      case 'jpeg':
      default:
        contentType = 'image/jpeg';
        break;
    }


    await _supabase.storage.from('image_input').uploadBinary(
      filePath,
      bytes,
      fileOptions: FileOptions(
        contentType: contentType,
        upsert: true,
      ),
    );

    final publicUrl = _supabase.storage.from('image_input').getPublicUrl(filePath);
    return publicUrl;
  }

  bool _isImageSchemaError(Object error) {
    if (error is! PostgrestException) return false;
    final code = error.code ?? '';
    final msg = error.message.toLowerCase();
    return code == 'PGRST204' ||
        code == '42703' ||
        code == '42804' ||
        code == '22P02' ||
        msg.contains('image_urls') ||
        msg.contains('image_url');
  }

  /// Extracts the storage object path inside the `image_input` bucket from a public URL.
  String? _extractStoragePath(String publicUrl) {
    const marker = '/object/public/image_input/';
    final idx = publicUrl.indexOf(marker);
    if (idx == -1) return null;
    final rawPath = publicUrl.substring(idx + marker.length);
    final queryIdx = rawPath.indexOf('?');
    final cleanPath = queryIdx == -1 ? rawPath : rawPath.substring(0, queryIdx);
    return cleanPath.isEmpty ? null : Uri.decodeComponent(cleanPath);
  }

  /// Best-effort deletion of removed or orphaned images from Supabase Storage.
  Future<void> deleteImagesFromStorage(List<String> publicUrls) async {
    if (publicUrls.isEmpty) return;
    final paths = publicUrls
        .map(_extractStoragePath)
        .whereType<String>()
        .toList();
    if (paths.isEmpty) return;

    try {
      await _supabase.storage.from('image_input').remove(paths);
    } catch (e) {
      debugPrint('Storage cleanup notice: $e');
    }
  }

  // Create a new note
  Future<NoteModel> createNote({
    required String title,
    required String content,
    required bool isPinned,
    String? categoryId,
    List<String> imageUrls = const [],
  }) async {
    await _ensureProfileExists();

    final data = <String, dynamic>{
      'user_id': _currentUserId,
      'category_id': categoryId,
      'title': title,
      'content': content,
      'is_pinned': isPinned,
      'is_favorite': false,
      'image_urls': imageUrls,
    };

    Map<String, dynamic> response;
    try {
      response = await _supabase.from('notes').insert(data).select().single();
    } catch (e) {
      if (!_isImageSchemaError(e)) rethrow;
      debugPrint('Insert with image_urls List failed ($e), retrying as JSON string...');
      try {
        data['image_urls'] = jsonEncode(imageUrls);
        response = await _supabase.from('notes').insert(data).select().single();
      } catch (e2) {
        if (!_isImageSchemaError(e2)) rethrow;
        debugPrint('Insert with image_urls string failed ($e2), retrying with image_url column...');
        data.remove('image_urls');
        if (imageUrls.isNotEmpty) {
          data['image_url'] = imageUrls.first;
        }
        try {
          response = await _supabase.from('notes').insert(data).select().single();
        } catch (e3) {
          if (!_isImageSchemaError(e3) || imageUrls.isNotEmpty) rethrow;
          debugPrint('Insert with image_url failed ($e3), retrying without image columns...');
          data.remove('image_url');
          response = await _supabase.from('notes').insert(data).select().single();
        }
      }
    }

    return NoteModel.fromJson(response);
  }

  // Update an existing note
  Future<NoteModel> updateNote({
    required String id,
    required String title,
    required String content,
    required bool isPinned,
    String? categoryId,
    List<String> imageUrls = const [],
  }) async {
    final data = <String, dynamic>{
      'category_id': categoryId,
      'title': title,
      'content': content,
      'is_pinned': isPinned,
      'image_urls': imageUrls,
      'updated_at': DateTime.now().toIso8601String(),
    };

    Map<String, dynamic> response;
    try {
      response = await _supabase
          .from('notes')
          .update(data)
          .eq('id', id)
          .eq('user_id', _currentUserId)
          .select()
          .single();
    } catch (e) {
      if (!_isImageSchemaError(e)) rethrow;
      debugPrint('Update with image_urls List failed ($e), retrying as JSON string...');
      try {
        data['image_urls'] = jsonEncode(imageUrls);
        response = await _supabase
            .from('notes')
            .update(data)
            .eq('id', id)
            .eq('user_id', _currentUserId)
            .select()
            .single();
      } catch (e2) {
        if (!_isImageSchemaError(e2)) rethrow;
        debugPrint('Update with image_urls string failed ($e2), retrying with image_url column...');
        data.remove('image_urls');
        data['image_url'] = imageUrls.isNotEmpty ? imageUrls.first : null;
        try {
          response = await _supabase
              .from('notes')
              .update(data)
              .eq('id', id)
              .eq('user_id', _currentUserId)
              .select()
              .single();
        } catch (e3) {
          if (!_isImageSchemaError(e3) || imageUrls.isNotEmpty) rethrow;
          debugPrint('Update with image_url failed ($e3), retrying without image columns...');
          data.remove('image_url');
          response = await _supabase
              .from('notes')
              .update(data)
              .eq('id', id)
              .eq('user_id', _currentUserId)
              .select()
              .single();
        }
      }
    }

    return NoteModel.fromJson(response);
  }

  // Delete a note and clean up any attached images in storage
  Future<void> deleteNote(
    String id, {
    List<String> imageUrls = const [],
  }) async {
    await _supabase
        .from('notes')
        .delete()
        .eq('id', id)
        .eq('user_id', _currentUserId);
    await deleteImagesFromStorage(imageUrls);
  }
}