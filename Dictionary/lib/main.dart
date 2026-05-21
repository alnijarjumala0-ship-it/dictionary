import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:audioplayers/audioplayers.dart';

void main() {
  runApp(const DictionaryApp());
}

class DictionaryApp extends StatelessWidget {
  const DictionaryApp({super.key});

  @override
  Widget build(BuildContext context) {
    return const MaterialApp(
      debugShowCheckedModeBanner: false,
      home: DictionaryHome(),
    );
  }
}

class DictionaryHome extends StatefulWidget {
  const DictionaryHome({super.key});

  @override
  State<DictionaryHome> createState() => _DictionaryHomeState();
}

class _DictionaryHomeState extends State<DictionaryHome> {
  final TextEditingController controller = TextEditingController();
  final AudioPlayer player = AudioPlayer();

  String word = "";
  String meaning = "";
  String audioUrl = "";

  /// ⚠️ PUT YOUR API KEY HERE (DO NOT SHARE PUBLICLY)
  final String apiKey = "ea4f3262-44de-4c63-946b-316cdbee1eea";

  Future<void> searchWord(String query) async {
    final url =
        "https://www.dictionaryapi.com/api/v3/references/collegiate/json/$query?key=$apiKey";

    final response = await http.get(Uri.parse(url));

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);

      if (data is List && data.isNotEmpty && data[0] is Map) {
        final entry = data[0];

        String def = entry["shortdef"] != null
            ? entry["shortdef"][0]
            : "No definition found.";

        String audio = "";

        try {
          audio = entry["hwi"]["prs"][0]["sound"]["audio"];
        } catch (_) {}

        String subdir = audio.isNotEmpty
            ? audio.startsWith("bix")
                ? "bix"
                : audio.startsWith("gg")
                    ? "gg"
                    : audio[0]
            : "";

        setState(() {
          word = query;
          meaning = def;

          if (audio.isNotEmpty) {
            audioUrl =
                "https://media.merriam-webster.com/audio/prons/en/us/mp3/$subdir/$audio.mp3";
          }
        });
      } else {
        setState(() {
          word = query;
          meaning = "No definition found.";
        });
      }
    }
  }

  Future<void> randomWord() async {
    final res = await http.get(
      Uri.parse("https://random-word-api.herokuapp.com/word"),
    );

    if (res.statusCode == 200) {
      final data = jsonDecode(res.body);
      String w = data[0];
      controller.text = w;
      searchWord(w);
    }
  }

  Future<void> playAudio() async {
    if (audioUrl.isNotEmpty) {
      await player.play(UrlSource(audioUrl));
    }
  }

  @override
  void dispose() {
    controller.dispose();
    player.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Dictionary App"),
        centerTitle: true,
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            TextField(
              controller: controller,
              decoration: InputDecoration(
                hintText: "Enter word",
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),

            const SizedBox(height: 10),

            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                ElevatedButton(
                  onPressed: () => searchWord(controller.text),
                  child: const Text("Search"),
                ),
                const SizedBox(width: 10),
                ElevatedButton(
                  onPressed: randomWord,
                  child: const Text("Random"),
                ),
              ],
            ),

            const SizedBox(height: 30),

            if (word.isNotEmpty)
              Card(
                elevation: 5,
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    children: [
                      Text(
                        word,
                        style: const TextStyle(
                          fontSize: 26,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 10),
                      Text(
                        meaning,
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 10),
                      IconButton(
                        icon: const Icon(Icons.volume_up, size: 30),
                        onPressed: playAudio,
                      ),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}