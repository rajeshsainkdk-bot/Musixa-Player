import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:provider/provider.dart';
import '../models/song.dart';
import '../theme/app_colors.dart';
import '../providers/player_provider.dart';
import 'visualizer_bars.dart';
import 'song_thumbnail_widget.dart';

class SongListTile extends StatelessWidget {
  final Song song;
  final VoidCallback onTap;
  final bool isCurrent;

  const SongListTile({
    Key? key,
    required this.song,
    required this.onTap,
    this.isCurrent = false,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    PlayerProvider? playerProvider;
    try {
      playerProvider = Provider.of<PlayerProvider>(context, listen: false);
    } catch (_) {}

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 5),
      decoration: BoxDecoration(
        color: isCurrent
            ? AppColors.primary.withOpacity(0.12)
            : AppColors.card.withOpacity(0.6),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isCurrent
              ? AppColors.accentCyan.withOpacity(0.4)
              : Colors.white.withOpacity(0.04),
          width: 1,
        ),
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(10),
            child: Row(
              children: [
                // Thumbnail with Play overlay or active visualizer
                SongThumbnailWidget(
                  song: song,
                  size: 52,
                  borderRadius: 12,
                  isPlaying: isCurrent && (playerProvider?.isPlaying ?? false),
                ),
                const SizedBox(width: 12),

                // Title and Artist / Folder info (bounded cleanly so badges never overlap Like icon)
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        song.title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: isCurrent ? AppColors.accentCyan : AppColors.textPrimary,
                          fontSize: 15,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Row(
                        children: [
                          Flexible(
                            flex: 2,
                            child: Text(
                              song.artist.contains(' • 📁')
                                  ? song.artist.split(' • 📁').first
                                  : song.artist,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                color: AppColors.textSecondary,
                                fontSize: 12,
                              ),
                            ),
                          ),
                          const SizedBox(width: 6),
                          if (song.subCategory != null &&
                              song.subCategory!.trim().isNotEmpty &&
                              song.subCategory!.trim().toLowerCase() != song.genre.trim().toLowerCase())
                            Flexible(
                              flex: 2,
                              child: Container(
                                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1.5),
                                decoration: BoxDecoration(
                                  color: AppColors.accentCyan.withOpacity(0.12),
                                  borderRadius: BorderRadius.circular(4),
                                  border: Border.all(color: AppColors.accentCyan.withOpacity(0.35)),
                                ),
                                child: Text(
                                  song.subCategory!.trim(),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    color: AppColors.accentCyan,
                                    fontSize: 10,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                            )
                          else
                            Flexible(
                              child: Container(
                                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1.5),
                                decoration: BoxDecoration(
                                  color: AppColors.surface,
                                  borderRadius: BorderRadius.circular(4),
                                  border: Border.all(color: Colors.white.withOpacity(0.12)),
                                ),
                                child: Text(
                                  song.genre,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    color: AppColors.textMuted,
                                    fontSize: 10,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ),
                            ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 4),

                // Favorite Heart Button
                IconButton(
                  style: IconButton.styleFrom(
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    padding: const EdgeInsets.all(4),
                    minimumSize: const Size(30, 32),
                  ),
                  icon: Icon(
                    song.isFavorite ? Icons.favorite_rounded : Icons.favorite_border_rounded,
                    color: song.isFavorite ? AppColors.accentPink : AppColors.textMuted,
                    size: 19,
                  ),
                  onPressed: () {
                    playerProvider?.toggleFavorite(song);
                  },
                ),

                // Duration
                Text(
                  song.formattedDuration,
                  style: const TextStyle(
                    color: AppColors.textMuted,
                    fontSize: 11,
                    fontWeight: FontWeight.w500,
                  ),
                ),

                // CC Attribution info button
                IconButton(
                  style: IconButton.styleFrom(
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    padding: const EdgeInsets.all(4),
                    minimumSize: const Size(28, 32),
                  ),
                  icon: const Icon(Icons.info_outline_rounded, color: AppColors.textMuted, size: 17),
                  tooltip: 'Song details',
                  onPressed: () => _showLicenseDetails(context, song),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _showLicenseDetails(BuildContext context, Song song) {
    showModalBottomSheet(
      context: context,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) {
        return Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: AppColors.textMuted.withOpacity(0.4),
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const SizedBox(height: 18),
              Row(
                children: [
                  const Icon(Icons.music_note_rounded, color: AppColors.accentCyan, size: 22),
                  const SizedBox(width: 8),
                  Text(
                    'Song details',
                    style: Theme.of(ctx).textTheme.titleLarge?.copyWith(fontSize: 17),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              Text(
                'Track: ${song.title}',
                style: const TextStyle(color: AppColors.textPrimary, fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: 4),
              Text(
                'Artist: ${song.artist}',
                style: const TextStyle(color: AppColors.textSecondary),
              ),
              const SizedBox(height: 10),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppColors.card,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: AppColors.accentCyan.withOpacity(0.3)),
                ),
                child: const Text(
                  'Played from your device storage. Musixa Player does not host, stream or upload music.',
                  style: TextStyle(color: AppColors.textMuted, fontSize: 12),
                ),
              ),
              const SizedBox(height: 12),
            ],
          ),
        );
      },
    );
  }
}
