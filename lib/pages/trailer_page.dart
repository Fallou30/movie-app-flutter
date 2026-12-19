import 'package:flutter/material.dart';
import 'package:youtube_player_iframe/youtube_player_iframe.dart';

class TrailerPage extends StatefulWidget {
  final List<String> videoKeys;
  final String titre;
  const TrailerPage({super.key, required this.videoKeys, required this.titre});

  @override
  State<TrailerPage> createState() => _TrailerPageState();
}

class _TrailerPageState extends State<TrailerPage> {
  late final YoutubePlayerController _controller;
  int _index = 0;
  bool _toutEchoue = false;

  @override
  void initState() {
    super.initState();
    _controller = YoutubePlayerController.fromVideoId(
      videoId: widget.videoKeys[0],
      autoPlay: true,
      params: const YoutubePlayerParams(
        showFullscreenButton: true,
        strictRelatedVideos: true,
        origin: 'https://www.youtube-nocookie.com',
      ),
    );

    _controller.listen((value) {
      if (value.hasError) {
        if (_index + 1 < widget.videoKeys.length) {
          _index++;
          _controller.loadVideoById(videoId: widget.videoKeys[_index]);
        } else if (mounted && !_toutEchoue) {
          setState(() => _toutEchoue = true);
        }
      }
    });
  }

  @override
  void dispose() {
    _controller.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return YoutubePlayerScaffold(
      controller: _controller,
      builder: (context, player) => Scaffold(
        appBar: AppBar(title: Text('Bande-annonce : ${widget.titre}')),
        body: Column(
          children: [
            Center(child: player),
            if (_toutEchoue)
              const Padding(
                padding: EdgeInsets.all(16),
                child: Text(
                  'Les bandes-annonces de ce film ne peuvent pas être lues dans l\'application.',
                  textAlign: TextAlign.center,
                ),
              ),
          ],
        ),
      ),
    );
  }
}