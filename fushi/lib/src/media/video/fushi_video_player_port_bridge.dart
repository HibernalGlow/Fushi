import 'package:fushi/src/media/video/video_chapter.dart';
import 'package:fushi/src/media/video/video_episode_start_policy.dart'
    as fushi_policy;
import 'package:fushi/src/media/video/video_player_controller.dart';
import 'package:fushi_audio/fushi_audio.dart' show AudioCue;
import 'package:fushi_video_player/fushi_video_player.dart';

/// Adapts Fushi's live [VideoPlayerController] (`vendor/Fushi/fushi`) onto
/// [FushiVideoControllerPort] so `venire_media_player` can drive Fushi directly
/// through [fushi_video_player] without pulling Fushi's full app workspace.
FushiVideoControllerPort bridgeFushiVideoPlayerController(
  VideoPlayerController controller, {
  required String bookUid,
}) {
  return FushiVideoControllerPort(
    listenable: controller,
    readIsPlaying: () => controller.isPlaying,
    readPositionMs: () => controller.positionMs,
    readDurationMs: () => controller.durationMs,
    readSpeed: () => controller.speed,
    readSubtitleDelayMs: () => controller.subtitleDelayMs,
    onOpen: (
      uri, {
      resumeAt,
      autoplay = true,
      hardwareDecode = true,
      deinterlace = false,
      headers = const <String, String>{},
    }) => controller.load(
      bookUid: bookUid,
      mediaUri: uri,
      cues: const <AudioCue>[],
      initialPositionMs: resumeAt?.inMilliseconds ?? 0,
      startIntent: fushi_policy.EpisodeStartIntent.initialOpen,
      httpHeaderFields: headers,
      autoPlay: autoplay,
    ),
    onClose: () async => controller.dispose(),
    onPlay: controller.play,
    onPause: controller.pause,
    onSeekMs: controller.seekMs,
    onSetSpeed: controller.setSpeed,
    onSetVolume: controller.setVolume,
    onSetMuted: (muted) async {
      if (muted != controller.muted) {
        await controller.setVolume(muted ? 0 : controller.requestedVolume);
      }
    },
    onSelectSubtitleTrack: controller.selectSubtitleTrack,
    onSelectAudioTrack: controller.selectAudioTrack,
    onSetSubtitleDelayMs: (delayMs) async => controller.setDelayMs(delayMs),
    onSeekToChapter: controller.seekToChapter,
    onAddSubtitleFile: controller.selectExternalTextSubtitleViaPlayer,
    onScreenshotBytes: controller.screenshot,
    readVideoController: () => controller.videoController,
    readChapters: () => controller.chapters
        .map(
          (VideoChapter c) => FushiVideoChapterEntry(
            index: c.index,
            title: c.title,
            start: c.start,
          ),
        )
        .toList(growable: false),
    readSubtitleTracks: () => controller.subtitleTracks
        .map(
          (t) => FushiVideoTrackEntry(
            id: t.id,
            title: t.title ?? t.language ?? t.id,
            language: t.language,
            external: t.uri || t.data,
          ),
        )
        .toList(growable: false),
    readAudioTracks: () => controller.audioTracks
        .map(
          (t) => FushiVideoTrackEntry(
            id: t.id,
            title: t.title ?? t.language ?? t.id,
            language: t.language,
          ),
        )
        .toList(growable: false),
  );
}
