import 'package:flutter/material.dart';
import '../screens/PlaylistTracksScreen.dart';

class PlaylistCard extends StatelessWidget {
  final Map<String, dynamic> playlist;

  const PlaylistCard({super.key, required this.playlist});

  String get _imageUrl {
    final images = playlist['images'] as List<dynamic>? ?? [];
    return images.isNotEmpty ? images[0]['url'] : '';
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => PlaylistTracksScreen(playlist: playlist),
        ),
      ),
      child: Container(
        decoration: BoxDecoration(
          color: const Color(0xFF282828),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Imagem ocupa 150px fixos
            ClipRRect(
              borderRadius: const BorderRadius.vertical(top: Radius.circular(12)),
              child: SizedBox(
                height: 150,
                width: double.infinity,
                child: _imageUrl.isNotEmpty
                    ? Image.network(
                        _imageUrl,
                        fit: BoxFit.cover,
                        errorBuilder: (_, __, ___) => _placeholder(),
                      )
                    : _placeholder(),
              ),
            ),
            // Nome ocupa o restante (~40px)
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                child: Text(
                  playlist['name'] ?? 'Álbum',
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 12,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _placeholder() {
    return Container(
      color: const Color(0xFF383838),
      child: const Center(child: Icon(Icons.album, color: Colors.grey, size: 40)),
    );
  }
}