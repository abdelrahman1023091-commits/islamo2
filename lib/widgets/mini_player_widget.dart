// mini_player_widget.dart - NEW FILE
// Spotify-like mini-player that stays at bottom of screen

import 'package:daleel_elmouslim/services/quran_audio_serviecies.dart';
import 'package:flutter/material.dart';
import '../utils/app_constants.dart';

class MiniPlayerWidget extends StatefulWidget {
  const MiniPlayerWidget({super.key});

  @override
  State<MiniPlayerWidget> createState() => _MiniPlayerWidgetState();
}

class _MiniPlayerWidgetState extends State<MiniPlayerWidget>
    with SingleTickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<Offset> _slideAnimation;
  
  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: AppConstants.animationNormal,
      vsync: this,
    );
    _slideAnimation = Tween<Offset>(
      begin: const Offset(0, 1),
      end: Offset.zero,
    ).animate(CurvedAnimation(
      parent: _animationController,
      curve: Curves.easeInOut,
    ));
  }
  
  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }
  
  @override
  Widget build(BuildContext context) {
    return StreamBuilder<Map<String, dynamic>?>(
      stream: QuranAudioService.instance.currentTrackStream,
      builder: (context, snapshot) {
        final track = snapshot.data;
        
        if (track == null) {
          // Hide mini-player when no track
          _animationController.reverse();
          return const SizedBox.shrink();
        }
        
        // Show mini-player when track is playing
        _animationController.forward();
        
        return SlideTransition(
          position: _slideAnimation,
          child: Container(
            height: 80,
            decoration: BoxDecoration(
              gradient: AppConstants.glassGradient,
              border: Border(
                top: BorderSide(
                  color: AppConstants.primaryTeal.withOpacity(0.3),
                  width: 1,
                ),
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.2),
                  blurRadius: 20,
                  offset: const Offset(0, -5),
                ),
              ],
            ),
            child: Material(
              color: Colors.transparent,
              child: InkWell(
                onTap: () {
                  // Open full player sheet
                  _showFullPlayer(context, track);
                },
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppConstants.paddingM,
                    vertical: AppConstants.paddingS,
                  ),
                  child: Row(
                    children: [
                      // Album art / Icon
                      Container(
                        width: 56,
                        height: 56,
                        decoration: BoxDecoration(
                          gradient: AppConstants.primaryGradient,
                          borderRadius: BorderRadius.circular(
                            AppConstants.borderRadiusS,
                          ),
                          boxShadow: AppConstants.getPrimaryGlow(intensity: 0.3),
                        ),
                        child: const Icon(
                          Icons.play_circle_outline,
                          color: Colors.white,
                          size: 32,
                        ),
                      ),
                      
                      const SizedBox(width: AppConstants.paddingM),
                      
                      // Track info
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              track['name'] ?? 'Unknown',
                              style: AppConstants.subtitleStyle.copyWith(
                                fontSize: 14,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                            const SizedBox(height: 4),
                            Text(
                              track['description'] ?? '',
                              style: AppConstants.captionStyle.copyWith(
                                color: AppConstants.textSecondary,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ],
                        ),
                      ),
                      
                      const SizedBox(width: AppConstants.paddingS),
                      
                      // Play/Pause button
                      StreamBuilder<bool>(
                        stream: QuranAudioService.instance.isPlayingStream,
                        initialData: false,
                        builder: (context, playingSnapshot) {
                          final isPlaying = playingSnapshot.data ?? false;
                          
                          return IconButton(
                            onPressed: () {
                              if (isPlaying) {
                                QuranAudioService.instance.pause();
                              } else {
                                QuranAudioService.instance.resume();
                              }
                            },
                            icon: Icon(
                              isPlaying 
                                  ? Icons.pause_circle_filled
                                  : Icons.play_circle_filled,
                              size: 40,
                              color: AppConstants.goldAccent,
                            ),
                          );
                        },
                      ),
                      
                      // Close button
                      IconButton(
                        onPressed: () {
                          QuranAudioService.instance.stop();
                        },
                        icon: Icon(
                          Icons.close,
                          color: AppConstants.textSecondary,
                          size: 24,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
  
  void _showFullPlayer(BuildContext context, Map<String, dynamic> track) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => FullPlayerSheet(track: track),
    );
  }
}

/// Full player sheet with advanced controls
class FullPlayerSheet extends StatelessWidget {
  final Map<String, dynamic> track;
  
  const FullPlayerSheet({super.key, required this.track});
  
  @override
  Widget build(BuildContext context) {
    return Container(
      height: MediaQuery.of(context).size.height * 0.9,
      decoration: BoxDecoration(
        gradient: AppConstants.navyGradient,
        borderRadius: AppConstants.getTopRoundedCorners(
          AppConstants.borderRadiusL,
        ),
      ),
      child: Column(
        children: [
          // Handle
          Container(
            margin: const EdgeInsets.only(top: AppConstants.marginM),
            width: 40,
            height: 4,
            decoration: BoxDecoration(
              color: AppConstants.textSecondary,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          
          // Close button
          Align(
            alignment: Alignment.centerRight,
            child: IconButton(
              onPressed: () => Navigator.pop(context),
              icon: const Icon(Icons.keyboard_arrow_down, size: 32),
              color: AppConstants.textSecondary,
            ),
          ),
          
          const SizedBox(height: AppConstants.paddingXL),
          
          // Album art
          Container(
            width: 280,
            height: 280,
            decoration: BoxDecoration(
              gradient: AppConstants.premiumGradient,
              borderRadius: BorderRadius.circular(AppConstants.borderRadiusL),
              boxShadow: AppConstants.getPrimaryGlow(intensity: 0.5),
            ),
            child: const Icon(
              Icons.radio,
              size: 120,
              color: Colors.white,
            ),
          ),
          
          const SizedBox(height: AppConstants.paddingXL),
          
          // Track info
          Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: AppConstants.paddingXL,
            ),
            child: Column(
              children: [
                Text(
                  track['name'] ?? 'Unknown',
                  style: AppConstants.largeTitleStyle.copyWith(
                    color: AppConstants.goldAccent,
                  ),
                  textAlign: TextAlign.center,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: AppConstants.paddingS),
                Text(
                  track['description'] ?? '',
                  style: AppConstants.bodyStyle.copyWith(
                    color: AppConstants.textSecondary,
                  ),
                  textAlign: TextAlign.center,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
          
          const SizedBox(height: AppConstants.paddingXL),
          
          // Progress bar
          Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: AppConstants.paddingXL,
            ),
            child: StreamBuilder<Duration>(
              stream: QuranAudioService.instance.positionStream,
              builder: (context, positionSnapshot) {
                final position = positionSnapshot.data ?? Duration.zero;
                
                return StreamBuilder<Duration>(
                  stream: QuranAudioService.instance.durationStream,
                  builder: (context, durationSnapshot) {
                    final duration = durationSnapshot.data ?? Duration.zero;
                    
                    return Column(
                      children: [
                        SliderTheme(
                          data: SliderThemeData(
                            activeTrackColor: AppConstants.primaryTeal,
                            inactiveTrackColor: AppConstants.surfaceLight,
                            thumbColor: AppConstants.goldAccent,
                            overlayColor: AppConstants.goldAccent.withOpacity(0.2),
                            trackHeight: 4,
                          ),
                          child: Slider(
                            value: position.inSeconds.toDouble(),
                            max: duration.inSeconds.toDouble(),
                            onChanged: (value) {
                              QuranAudioService.instance.seek(
                                Duration(seconds: value.toInt()),
                              );
                            },
                          ),
                        ),
                        Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: AppConstants.paddingS,
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                _formatDuration(position),
                                style: AppConstants.captionStyle,
                              ),
                              Text(
                                _formatDuration(duration),
                                style: AppConstants.captionStyle,
                              ),
                            ],
                          ),
                        ),
                      ],
                    );
                  },
                );
              },
            ),
          ),
          
          const SizedBox(height: AppConstants.paddingXL),
          
          // Playback controls
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // Skip backward
              IconButton(
                onPressed: () {
                  final currentPos = QuranAudioService.instance.currentPosition;
                  QuranAudioService.instance.seek(
                    currentPos - const Duration(seconds: 10),
                  );
                },
                icon: const Icon(Icons.replay_10),
                iconSize: 40,
                color: AppConstants.textPrimary,
              ),
              
              const SizedBox(width: AppConstants.paddingL),
              
              // Play/Pause button
              StreamBuilder<bool>(
                stream: QuranAudioService.instance.isPlayingStream,
                builder: (context, snapshot) {
                  final isPlaying = snapshot.data ?? false;
                  
                  return Container(
                    width: 80,
                    height: 80,
                    decoration: BoxDecoration(
                      gradient: AppConstants.goldGradient,
                      shape: BoxShape.circle,
                      boxShadow: AppConstants.getGoldGlow(intensity: 0.5),
                    ),
                    child: IconButton(
                      onPressed: () {
                        if (isPlaying) {
                          QuranAudioService.instance.pause();
                        } else {
                          QuranAudioService.instance.resume();
                        }
                      },
                      icon: Icon(
                        isPlaying ? Icons.pause : Icons.play_arrow,
                        size: 40,
                        color: Colors.white,
                      ),
                    ),
                  );
                },
              ),
              
              const SizedBox(width: AppConstants.paddingL),
              
              // Skip forward
              IconButton(
                onPressed: () {
                  final currentPos = QuranAudioService.instance.currentPosition;
                  QuranAudioService.instance.seek(
                    currentPos + const Duration(seconds: 10),
                  );
                },
                icon: const Icon(Icons.forward_10),
                iconSize: 40,
                color: AppConstants.textPrimary,
              ),
            ],
          ),
          
          const Spacer(),
          
          // Stop button
          Padding(
            padding: const EdgeInsets.all(AppConstants.paddingXL),
            child: ElevatedButton(
              onPressed: () {
                QuranAudioService.instance.stop();
                Navigator.pop(context);
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: AppConstants.errorRed,
                minimumSize: const Size(double.infinity, 50),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(
                    AppConstants.borderRadiusM,
                  ),
                ),
              ),
              child: const Text(
                'إيقاف',
                style: AppConstants.buttonStyle,
              ),
            ),
          ),
        ],
      ),
    );
  }
  
  String _formatDuration(Duration duration) {
    String twoDigits(int n) => n.toString().padLeft(2, '0');
    final minutes = twoDigits(duration.inMinutes.remainder(60));
    final seconds = twoDigits(duration.inSeconds.remainder(60));
    return '$minutes:$seconds';
  }
}