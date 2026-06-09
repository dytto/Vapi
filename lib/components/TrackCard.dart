import 'package:flutter/material.dart';
import '../screens/TrackDetailScreen.dart';

class TrackCard extends StatelessWidget {
  final Map<String, dynamic> track;

  const TrackCard({super.key, required this.track});

  String get _artistNames {
    final artists = track['artists'] as List<dynamic>? ?? [];
    return artists.map((a) => a['name']).join(', ');
  }

  String get _imageUrl {
    final images = track['album']?['images'] as List<dynamic>? ?? [];
    return images.isNotEmpty ? images[0]['url'] : '';
  }

  @override
  Widget build(BuildContext context) {
    return ListTile(
      contentPadding: const EdgeInsets.symmetric(vertical: 4),
      leading: ClipRRect(
        borderRadius: BorderRadius.circular(6),
        child: _imageUrl.isNotEmpty
            ? Image.network(
                _imageUrl,
                width: 52,
                height: 52,
                fit: BoxFit.cover,
                errorBuilder: (_, __, ___) => _placeholder(),
              )
            : _placeholder(),
      ),
      title: Text(
        track['name'] ?? 'Sem nome',
        style:
            const TextStyle(color: Colors.white, fontWeight: FontWeight.w600),
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
      ),
      subtitle: Text(
        _artistNames,
        style: const TextStyle(color: Colors.grey),
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
      ),
      trailing: const Icon(Icons.chevron_right, color: Colors.grey),
      onTap: () {
        // Passagem de parâmetro via Navigator para a TrackDetailScreen
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => TrackDetailScreen(track: track),
          ),
        );
      },
    );
  }

  Widget _placeholder() {
    return Container(
      width: 52,
      height: 52,
      decoration: BoxDecoration(
        color: const Color(0xFF282828),
        borderRadius: BorderRadius.circular(6),
      ),
      child: const Icon(Icons.music_note, color: Colors.grey, size: 24),
    );
  }
}