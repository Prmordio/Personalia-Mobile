import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../../../core/l10n/l10n.dart';
import '../../../../core/telemetry/app_telemetry.dart';
import '../../../home/data/app_api.dart';

/// Screen the video search was opened from, sent with `video_opened`.
enum VideoSource {
  assistant('assistant'),
  execution('execution'),
  todayList('today_list'),
  plan('plan');

  const VideoSource(this.analyticsName);
  final String analyticsName;
}

Future<void> showExerciseVideoSheet(
  BuildContext context, {
  required String exerciseName,
  required VideoSource source,
}) {
  return showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    builder: (context) => ExerciseVideoSheet(exerciseName: exerciseName, source: source),
  );
}

class ExerciseVideoSheet extends ConsumerWidget {
  const ExerciseVideoSheet({super.key, required this.exerciseName, required this.source});

  final String exerciseName;
  final VideoSource source;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final videosAsync = ref.watch(exerciseVideosProvider(exerciseName));
    final l = context.l10n;

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Semantics(
              header: true,
              child: Text(l.videoSheetTitle(exerciseName), style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
            ),
            const SizedBox(height: 12),
            Flexible(
              child: videosAsync.when(
                data: (videos) {
                  if (videos.isEmpty) {
                    return Padding(
                      padding: const EdgeInsets.symmetric(vertical: 24),
                      child: Text(l.videoSheetEmpty),
                    );
                  }
                  return ListView.builder(
                    shrinkWrap: true,
                    itemCount: videos.length,
                    itemBuilder: (context, index) {
                      final video = videos[index];
                      return ListTile(
                        contentPadding: EdgeInsets.zero,
                        leading: video.thumbnail != null
                            ? ClipRRect(
                                borderRadius: BorderRadius.circular(6),
                                child: Image.network(
                                  video.thumbnail!,
                                  width: 80,
                                  height: 56,
                                  fit: BoxFit.cover,
                                  excludeFromSemantics: true,
                                ),
                              )
                            : const ExcludeSemantics(child: Icon(Icons.play_circle_outline, size: 40)),
                        title: Text(video.title ?? l.videoSheetFallbackTitle, maxLines: 2, overflow: TextOverflow.ellipsis),
                        subtitle: Text([video.duration, video.views].whereType<String>().join(' • ')),
                        onTap: video.url == null
                            ? null
                            : () {
                                AppTelemetry.instance.event('video_opened', {'source': source.analyticsName});
                                launchUrl(Uri.parse(video.url!), mode: LaunchMode.externalApplication);
                              },
                      );
                    },
                  );
                },
                loading: () => const Padding(
                  padding: EdgeInsets.symmetric(vertical: 24),
                  child: Center(child: CircularProgressIndicator()),
                ),
                error: (err, st) => Padding(
                  padding: const EdgeInsets.symmetric(vertical: 24),
                  child: Text(l.videoSheetError),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
