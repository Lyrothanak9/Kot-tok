import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import '../../providers/note_editor_provider.dart';
import '../image_tile.dart';

class NoteImageGallery extends StatelessWidget {
  final NoteEditorProvider provider;

  const NoteImageGallery({super.key, required this.provider});

  @override
  Widget build(BuildContext context) {
    final totalImages =
        provider.remoteImageUrls.length + provider.localImages.length;
    if (totalImages == 0) {
      return const SizedBox.shrink();
    }

    // Single cover image spans full width with rounded corners
    if (totalImages == 1) {
      final isRemote = provider.remoteImageUrls.isNotEmpty;
      final image = isRemote
          ? _buildRemoteImage(provider.remoteImageUrls.first)
          : _buildLocalImage(provider.localImages.first.path);
      final onRemove = isRemote
          ? () => provider.removeRemoteImage(0)
          : () => provider.removeLocalImage(0);

      return Container(
        height: 196,
        width: double.infinity,
        margin: const EdgeInsets.only(top: 8, bottom: 16),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(18),
        ),
        clipBehavior: Clip.antiAlias,
        child: Stack(
          fit: StackFit.expand,
          children: [
            image,
            Positioned(
              top: 10,
              right: 10,
              child: Container(
                decoration: const BoxDecoration(
                  color: Colors.black54,
                  shape: BoxShape.circle,
                ),
                child: IconButton(
                  tooltip: 'Remove image',
                  icon: const Icon(Icons.close, color: Colors.white, size: 18),
                  constraints: const BoxConstraints(),
                  padding: const EdgeInsets.all(5),
                  onPressed: onRemove,
                ),
              ),
            ),
          ],
        ),
      );
    }

    return Container(
      height: 180,
      margin: const EdgeInsets.only(top: 8, bottom: 16),
      child: ListView(
        scrollDirection: Axis.horizontal,
        children: [
          ...provider.remoteImageUrls.asMap().entries.map((entry) {
            return ImageTile(
              image: _buildRemoteImage(entry.value),
              onRemove: () => provider.removeRemoteImage(entry.key),
            );
          }),
          ...provider.localImages.asMap().entries.map((entry) {
            return ImageTile(
              image: _buildLocalImage(entry.value.path),
              onRemove: () => provider.removeLocalImage(entry.key),
            );
          }),
        ],
      ),
    );
  }

  Widget _buildRemoteImage(String url) {
    return Image.network(
      url,
      fit: BoxFit.cover,
      loadingBuilder: (context, child, progress) {
        if (progress == null) return child;
        return Container(
          color: Colors.grey.shade100,
          child: const Center(
            child: SizedBox(
              width: 22,
              height: 22,
              child: CircularProgressIndicator(strokeWidth: 2),
            ),
          ),
        );
      },
      errorBuilder: (context, error, stackTrace) => Container(
        color: Colors.grey.shade200,
        child: const Icon(Icons.broken_image_outlined, color: Colors.grey),
      ),
    );
  }

  Widget _buildLocalImage(String path) {
    return kIsWeb
        ? Image.network(path, fit: BoxFit.cover)
        : Image.file(File(path), fit: BoxFit.cover);
  }
}
