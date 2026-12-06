
import 'package:material_ui/material_ui.dart';
import 'web_frame.dart';

import '../services/file_actions.dart';
import '../theme/colors.dart';


/// YouTube embed (privacy-enhanced domain) in a frame, plus an "open on YouTube" link.
class YoutubePlayerBox extends StatelessWidget {
  const YoutubePlayerBox({super.key, required this.videoId, this.start = 0, this.autoPlay = true, this.watchUrl});
  final String videoId;
  final int start;
  final bool autoPlay;
  final String? watchUrl;

  String get _watch => watchUrl ?? 'https://www.youtube.com/watch?v=$videoId${start > 0 ? '&t=${start}s' : ''}';

  @override
  Widget build(BuildContext context) {
    final embed = 'https://www.youtube-nocookie.com/embed/$videoId?hl=hi&playsinline=1&rel=0${start > 0 ? '&start=$start' : ''}${autoPlay ? '&autoplay=1' : ''}';
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      ClipRRect(
        borderRadius: BorderRadius.circular(8),
        child: AspectRatio(aspectRatio: 16 / 9, child: WebFrame(url: embed, viewType: 'yt-$videoId-$start')),
      ),
      Align(
        alignment: Alignment.centerRight,
        child: TextButton(
          key: ValueKey('yt-open-$videoId'),
          onPressed: () => FileActions.openUrl(_watch),
          child: Text('YouTube में खोलें', style: GText.sans(size: 12, color: GColors.muted)),
        ),
      ),
    ]);
  }
}
