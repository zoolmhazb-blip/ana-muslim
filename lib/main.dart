import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:audioplayers/audioplayers.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:speech_to_text/speech_to_text.dart';
import 'package:permission_handler/permission_handler.dart';

const Color gold = Color(0xFFC9A227);
const Color deepGreen = Color(0xFF0D3B2E);
const Color lightCream = Color(0xFFFFF8E7);

class Reciter {
  final String name;
  final String baseUrl;
  Reciter(this.name, this.baseUrl);
}

final List<Reciter> reciters = [
  Reciter('سعود الشريم', 'https://server6.mp3quran.net/shuraym/'),
  Reciter('ماهر المعيقلي', 'https://server12.mp3quran.net/maher/'),
  Reciter('عبدالرحمن السديس', 'https://server11.mp3quran.net/sds/'),
  Reciter('الزين محمد أحمد', 'https://server9.mp3quran.net/alzain/'),
  Reciter('نورين محمد صديق', 'https://server16.mp3quran.net/nourin_siddig/Rewayat-Aldori-A-n-Abi-Amr/'),
  Reciter('محمد الفاتح الزبير', 'https://server6.mp3quran.net/fateh/'),
  Reciter('عبد الباسط - مجود', 'https://server7.mp3quran.net/basit/Almusshaf-Al-Mojawwad/'),
  Reciter('مشاري العفاسي', 'https://server8.mp3quran.net/afs/'),
  Reciter('سعد الغامدي', 'https://server7.mp3quran.net/s_gmd/'),
  Reciter('ياسر الدوسري', 'https://server8.mp3quran.net/yasser/'),
];

String audioUrl(Reciter r, int n) {
  String num = n.toString().padLeft(3, '0');
  return '${r.baseUrl}$num.mp3';
}

void main() {
  runApp(AnaAlMuslimApp());
}

class AnaAlMuslimApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'أنا المسلم',
      theme: ThemeData(
        primaryColor: deepGreen,
        scaffoldBackgroundColor: lightCream,
        appBarTheme: AppBarTheme(
          backgroundColor: deepGreen,
          centerTitle: true,
        ),
      ),
      home: HomePage(),
    );
  }
}

class HomePage extends StatefulWidget {
  @override
  _HomePageState createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  int _index = 0;
  Reciter selectedReciter = reciters[1];

  @override
  Widget build(BuildContext context) {
    List<Widget> pages = [
      QuranListPage(selectedReciter: selectedReciter),
      ListeningPage(
        onReciterChanged: (r) {
          setState(() {
            selectedReciter = r;
          });
        },
        current: selectedReciter,
      ),
      HifzPage(reciter: selectedReciter),
      TasmeePage(),
      AzkarPage(),
      TafsirPage(),
    ];

    return Scaffold(
      appBar: AppBar(
        title: Text('أنا المسلم - حفظ القرآن'),
        actions: [
          IconButton(
            icon: Icon(Icons.info, color: gold),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => AboutPage()),
              );
            },
          ),
        ],
      ),
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFFFFF8E7), Color(0xFFE8F5E9)],
          ),
        ),
        child: pages[_index],
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _index,
        type: BottomNavigationBarType.fixed,
        selectedItemColor: deepGreen,
        onTap: (i) {
          setState(() {
            _index = i;
          });
        },
        items: [
          BottomNavigationBarItem(icon: Icon(Icons.book), label: 'القرآن'),
          BottomNavigationBarItem(icon: Icon(Icons.headphones), label: 'الاستماع'),
          BottomNavigationBarItem(icon: Icon(Icons.favorite), label: 'الحفظ'),
          BottomNavigationBarItem(icon: Icon(Icons.mic), label: 'التسميع'),
          BottomNavigationBarItem(icon: Icon(Icons.menu_book), label: 'الأذكار'),
          BottomNavigationBarItem(icon: Icon(Icons.lightbulb), label: 'التفسير'),
        ],
      ),
    );
  }
}

class QuranListPage extends StatefulWidget {
  final Reciter selectedReciter;
  QuranListPage({required this.selectedReciter});
  @override
  _QuranListPageState createState() => _QuranListPageState();
}

class _QuranListPageState extends State<QuranListPage> {
  List surahs = [];
  List filtered = [];
  bool loading = true;

  @override
  void initState() {
    super.initState();
    fetchSurahs();
  }

  fetchSurahs() async {
    var res = await http.get(Uri.parse('https://api.alquran.cloud/v1/meta'));
    if (res.statusCode == 200) {
      var d = json.decode(res.body);
      setState(() {
        surahs = d['data']['surahs']['references'];
        filtered = surahs;
        loading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    if (loading) {
      return Center(child: CircularProgressIndicator(color: deepGreen));
    }
    return Column(
      children: [
        Container(
          margin: EdgeInsets.all(14),
          padding: EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: deepGreen,
            borderRadius: BorderRadius.circular(18),
          ),
          child: Row(
            children: [
              Icon(Icons.auto_awesome, color: gold, size: 32),
              SizedBox(width: 12),
              Expanded(
                child: Text(
                  'خيركم من تعلم القرآن وعلمه',
                  style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 17),
                ),
              ),
            ],
          ),
        ),
        Padding(
          padding: EdgeInsets.symmetric(horizontal: 14),
          child: TextField(
            onChanged: (q) {
              setState(() {
                filtered = surahs.where((s) => s['name'].toString().contains(q)).toList();
              });
            },
            decoration: InputDecoration(
              prefixIcon: Icon(Icons.search, color: deepGreen),
              hintText: 'ابحث عن سورة...',
              filled: true,
              fillColor: Colors.white,
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
            ),
            textAlign: TextAlign.right,
          ),
        ),
        SizedBox(height: 10),
        Expanded(
          child: ListView.builder(
            itemCount: filtered.length,
            itemBuilder: (c, i) {
              var s = filtered[i];
              return Card(
                margin: EdgeInsets.symmetric(horizontal: 14, vertical: 4),
                child: ListTile(
                  leading: CircleAvatar(
                    backgroundColor: deepGreen,
                    child: Text('${s['number']}', style: TextStyle(color: Colors.white)),
                  ),
                  title: Text(s['name'], textAlign: TextAlign.right, style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
                  subtitle: Text('${s['englishName']} - ${s['numberOfAyahs']} آية'),
                  trailing: Icon(Icons.arrow_forward_ios, size: 16, color: gold),
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => SurahDetailPage(
                          surahNumber: s['number'],
                          surahName: s['name'],
                          reciter: widget.selectedReciter,
                        ),
                      ),
                    );
                  },
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}

class SurahDetailPage extends StatefulWidget {
  final int surahNumber;
  final String surahName;
  final Reciter reciter;
  SurahDetailPage({required this.surahNumber, required this.surahName, required this.reciter});
  @override
  _SurahDetailPageState createState() => _SurahDetailPageState();
}

class _SurahDetailPageState extends State<SurahDetailPage> {
  List ayahs = [];
  List tafsirList = [];
  bool loading = true;
  AudioPlayer player = AudioPlayer();
  bool isPlaying = false;
  Set<int> expanded = {};

  @override
  void initState() {
    super.initState();
    fetchAll();
  }

  @override
  void dispose() {
    player.dispose();
    super.dispose();
  }

  fetchAll() async {
    var res = await http.get(Uri.parse('https://api.alquran.cloud/v1/surah/${widget.surahNumber}'));
    var resT = await http.get(Uri.parse('https://api.alquran.cloud/v1/surah/${widget.surahNumber}/ar.muyassar'));
    if (res.statusCode == 200) {
      var d = json.decode(res.body);
      ayahs = d['data']['ayahs'];
    }
    if (resT.statusCode == 200) {
      var dt = json.decode(resT.body);
      tafsirList = dt['data']['ayahs'];
    }
    setState(() {
      loading = false;
    });
  }

  Widget basmalaWidget() {
    if (widget.surahNumber == 1 || widget.surahNumber == 9) {
      return SizedBox();
    }
    return Container(
      width: double.infinity,
      margin: EdgeInsets.all(16),
      padding: EdgeInsets.symmetric(vertical: 18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: gold, width: 1.5),
      ),
      child: Text(
        'بِسْمِ اللَّهِ الرَّحْمَٰنِ الرَّحِيمِ',
        textAlign: TextAlign.center,
        style: TextStyle(fontSize: 30, fontWeight: FontWeight.bold, color: deepGreen),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (loading) {
      return Scaffold(
        appBar: AppBar(title: Text('سورة ${widget.surahName}')),
        body: Center(child: CircularProgressIndicator(color: deepGreen)),
      );
    }

    return Scaffold(
      appBar: AppBar(title: Text('سورة ${widget.surahName}')),
      floatingActionButton: FloatingActionButton(
        backgroundColor: gold,
        child: Icon(isPlaying ? Icons.stop : Icons.play_arrow, color: Colors.black),
        onPressed: () async {
          if (isPlaying) {
            await player.stop();
            setState(() {
              isPlaying = false;
            });
          } else {
            await player.play(UrlSource(audioUrl(widget.reciter, widget.surahNumber)));
            setState(() {
              isPlaying = true;
            });
          }
        },
      ),
      body: Column(
        children: [
          Container(
            margin: EdgeInsets.all(14),
            padding: EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: deepGreen,
              borderRadius: BorderRadius.circular(18),
            ),
            child: Row(
              children: [
                Expanded(
                  child: ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(backgroundColor: gold, foregroundColor: Colors.black),
                    onPressed: () async {
                      if (isPlaying) {
                        await player.stop();
                        setState(() {
                          isPlaying = false;
                        });
                      } else {
                        await player.play(UrlSource(audioUrl(widget.reciter, widget.surahNumber)));
                        setState(() {
                          isPlaying = true;
                        });
                      }
                    },
                    icon: Icon(isPlaying ? Icons.stop : Icons.play_arrow),
                    label: Text(isPlaying ? 'إيقاف' : 'تشغيل'),
                  ),
                ),
                SizedBox(width: 8),
                Expanded(
                  child: ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(backgroundColor: Colors.white, foregroundColor: deepGreen),
                    onPressed: () async {
                      await player.stop();
                      setState(() {
                        isPlaying = false;
                      });
                    },
                    icon: Icon(Icons.stop),
                    label: Text('إيقاف'),
                  ),
                ),
                SizedBox(width: 8),
                Expanded(
                  child: ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(backgroundColor: Colors.white, foregroundColor: deepGreen),
                    onPressed: () async {
                      final url = Uri.parse(audioUrl(widget.reciter, widget.surahNumber));
                      if (await canLaunchUrl(url)) {
                        await launchUrl(url, mode: LaunchMode.externalApplication);
                      }
                    },
                    icon: Icon(Icons.download),
                    label: Text('تحميل'),
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: ListView.builder(
              itemCount: ayahs.length + 1,
              itemBuilder: (c, i) {
                if (i == 0) {
                  return basmalaWidget();
                }
                int idx = i - 1;
                var a = ayahs[idx];
                bool showT = expanded.contains(idx);
                String tafsirText = '';
                if (idx < tafsirList.length) {
                  tafsirText = tafsirList[idx]['text'] ?? '';
                }
                return Container(
                  margin: EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                  padding: EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: gold.withOpacity(0.4)),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(
                        'آية ${a['numberInSurah']}',
                        style: TextStyle(color: deepGreen, fontWeight: FontWeight.bold),
                      ),
                      SizedBox(height: 10),
                      Text(
                        a['text'],
                        textAlign: TextAlign.right,
                        textDirection: TextDirection.rtl,
                        style: TextStyle(fontSize: 28, height: 2.2),
                      ),
                      SizedBox(height: 12),
                      Row(
                        children: [
                          Expanded(
                            child: OutlinedButton.icon(
                              onPressed: () {
                                setState(() {
                                  if (showT) {
                                    expanded.remove(idx);
                                  } else {
                                    expanded.add(idx);
                                  }
                                });
                              },
                              icon: Icon(Icons.lightbulb, size: 18, color: gold),
                              label: Text(showT ? 'إخفاء التفسير' : 'التفسير'),
                            ),
                          ),
                          SizedBox(width: 8),
                          Expanded(
                            child: OutlinedButton.icon(
                              onPressed: () async {
                                await player.stop();
                                await player.play(UrlSource('https://cdn.islamic.network/quran/audio/128/ar.alafasy/${a['number']}.mp3'));
                                setState(() {
                                  isPlaying = true;
                                });
                              },
                              icon: Icon(Icons.play_arrow, color: deepGreen),
                              label: Text('اسمع الآية'),
                            ),
                          ),
                        ],
                      ),
                      if (showT)
                        Container(
                          margin: EdgeInsets.only(top: 12),
                          padding: EdgeInsets.all(14),
                          decoration: BoxDecoration(
                            color: Color(0xFFFFF8E7),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('التفسير الميسر:', style: TextStyle(fontWeight: FontWeight.bold, color: deepGreen)),
                              SizedBox(height: 8),
                              Text(tafsirText, textAlign: TextAlign.right, style: TextStyle(fontSize: 17, height: 1.9)),
                            ],
                          ),
                        ),
                    ],
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class ListeningPage extends StatelessWidget {
  final Function(Reciter) onReciterChanged;
  final Reciter current;
  ListeningPage({required this.onReciterChanged, required this.current});
  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Container(
          margin: EdgeInsets.all(14),
          padding: EdgeInsets.all(16),
          decoration: BoxDecoration(color: deepGreen, borderRadius: BorderRadius.circular(16)),
          child: Row(
            children: [
              Icon(Icons.headphones, color: gold, size: 30),
              SizedBox(width: 10),
              Expanded(
                child: Text(
                  'الشيخ الحالي: ${current.name}',
                  style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 17),
                ),
              ),
            ],
          ),
        ),
        Expanded(
          child: ListView.builder(
            itemCount: reciters.length,
            itemBuilder: (c, i) {
              var r = reciters[i];
              bool sel = r.name == current.name;
              return Card(
                margin: EdgeInsets.symmetric(horizontal: 14, vertical: 4),
                child: ListTile(
                  leading: CircleAvatar(backgroundColor: deepGreen, child: Icon(Icons.person, color: gold)),
                  title: Text(r.name),
                  trailing: sel ? Icon(Icons.check_circle, color: deepGreen) : Icon(Icons.play_circle_outline, color: gold),
                  onTap: () {
                    onReciterChanged(r);
                    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('تم اختيار: ${r.name}')));
                  },
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}

class HifzPage extends StatefulWidget {
  final Reciter reciter;
  HifzPage({required this.reciter});
  @override
  _HifzPageState createState() => _HifzPageState();
}

class _HifzPageState extends State<HifzPage> {
  int points = 0;
  @override
  void initState() {
    super.initState();
    loadPoints();
  }
  loadPoints() async {
    var p = await SharedPreferences.getInstance();
    setState(() {
      points = p.getInt('points') ?? 0;
    });
  }
  addPoints() async {
    var p = await SharedPreferences.getInstance();
    points += 10;
    await p.setInt('points', points);
    setState(() {});
  }
  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            padding: EdgeInsets.all(20),
            decoration: BoxDecoration(color: deepGreen, borderRadius: BorderRadius.circular(18)),
            child: Column(
              children: [
                Text('⭐ نقاطك: $points', style: TextStyle(color: Colors.white, fontSize: 26, fontWeight: FontWeight.bold)),
                SizedBox(height: 8),
                LinearProgressIndicator(value: (points % 100) / 100, backgroundColor: Colors.white30, color: gold),
              ],
            ),
          ),
          SizedBox(height: 16),
          Container(
            padding: EdgeInsets.all(16),
            decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16), border: Border.all(color: gold)),
            child: Column(
              children: [
                Text('حفظ اليوم: الفاتحة', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
                SizedBox(height: 12),
                Text('بِسْمِ اللَّهِ الرَّحْمَٰنِ الرَّحِيمِ', textAlign: TextAlign.center, style: TextStyle(fontSize: 28, height: 2.0)),
              ],
            ),
          ),
          SizedBox(height: 16),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: deepGreen, foregroundColor: Colors.white, padding: EdgeInsets.symmetric(vertical: 14)),
            onPressed: addPoints,
            child: Text('حفظت الآية ✅ +10 نقاط'),
          ),
          SizedBox(height: 8),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: deepGreen, foregroundColor: Colors.white, padding: EdgeInsets.symmetric(vertical: 14)),
            onPressed: () {
              Navigator.push(context, MaterialPageRoute(builder: (_) => TasmeePage()));
            },
            child: Text('ابدأ التسميع بالمايك 🎤'),
          ),
        ],
      ),
    );
  }
}

class TasmeePage extends StatefulWidget {
  @override
  _TasmeePageState createState() => _TasmeePageState();
}

class _TasmeePageState extends State<TasmeePage> {
  List<String> ayahs = [
    'بِسْمِ اللَّهِ الرَّحْمَٰنِ الرَّحِيمِ',
    'الْحَمْدُ لِلَّهِ رَبِّ الْعَالَمِينَ',
    'الرَّحْمَٰنِ الرَّحِيمِ',
    'مَالِكِ يَوْمِ الدِّينِ',
    'إِيَّاكَ نَعْبُدُ وَإِيَّاكَ نَسْتَعِينُ',
  ];
  int idx = 0;
  String spoken = '';
  int score = -1;
  bool isListening = false;
  SpeechToText speech = SpeechToText();

  startListening() async {
    var perm = await Permission.microphone.request();
    if (!perm.isGranted) return;
    bool avail = await speech.initialize();
    if (!avail) return;
    setState(() {
      spoken = '';
      score = -1;
      isListening = true;
    });
    await speech.listen(
      localeId: 'ar-SA',
      onResult: (r) {
        setState(() {
          spoken = r.recognizedWords;
        });
      },
    );
  }

  stopListening() async {
    await speech.stop();
    setState(() {
      isListening = false;
    });
    String correct = ayahs[idx];
    int ok = 0;
    for (var w in spoken.split(' ')) {
      if (w.isNotEmpty && correct.contains(w)) ok++;
    }
    setState(() {
      if (spoken.trim().isEmpty) {
        score = 0;
      } else {
        score = ((ok / correct.split(' ').length) * 100).toInt();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    Color sc = Colors.red;
    if (score >= 80) sc = Colors.green;
    if (score >= 50 && score < 80) sc = Colors.orange;
    return Scaffold(
      appBar: AppBar(title: Text('التسميع بالمايك 🎤')),
      body: SingleChildScrollView(
        padding: EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Container(
              padding: EdgeInsets.symmetric(vertical: 14),
              decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(14), border: Border.all(color: gold)),
              child: Text('بِسْمِ اللَّهِ الرَّحْمَٰنِ الرَّحِيمِ', textAlign: TextAlign.center, style: TextStyle(fontSize: 26, fontWeight: FontWeight.bold, color: deepGreen)),
            ),
            SizedBox(height: 16),
            Text('الآية ${idx + 1} من ${ayahs.length} - الفاتحة', style: TextStyle(fontWeight: FontWeight.bold, color: deepGreen)),
            SizedBox(height: 16),
            Center(
              child: GestureDetector(
                onTap: isListening ? stopListening : startListening,
                child: Container(
                  width: 120,
                  height: 120,
                  decoration: BoxDecoration(color: isListening ? Colors.red : deepGreen, shape: BoxShape.circle, border: Border.all(color: gold, width: 4)),
                  child: Icon(isListening ? Icons.stop : Icons.mic, size: 60, color: Colors.white),
                ),
              ),
            ),
            SizedBox(height: 12),
            Text(isListening ? 'بسمع ليك... دوس تاني عشان توقف' : 'دوس المايك وسمّع', textAlign: TextAlign.center),
            SizedBox(height: 16),
            Card(
              child: Padding(
                padding: EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('اللي قلتو:', style: TextStyle(fontWeight: FontWeight.bold)),
                    SizedBox(height: 8),
                    Text(spoken.isEmpty ? 'لسه ما سمعت...' : spoken, textAlign: TextAlign.right, style: TextStyle(fontSize: 22, height: 1.8)),
                  ],
                ),
              ),
            ),
            if (score != -1)
              Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  SizedBox(height: 12),
                  Card(
                    color: sc.withOpacity(0.1),
                    child: Padding(
                      padding: EdgeInsets.all(16),
                      child: Column(
                        children: [
                          Text('الآية الصح:', style: TextStyle(fontWeight: FontWeight.bold)),
                          SizedBox(height: 8),
                          Text(ayahs[idx], textAlign: TextAlign.right, style: TextStyle(fontSize: 26, height: 2.0)),
                          SizedBox(height: 8),
                          Text('نسبتك: $score%', style: TextStyle(fontSize: 26, fontWeight: FontWeight.bold, color: sc)),
                          Text(score >= 80 ? 'ممتاز! 🎉' : score >= 50 ? 'قربت 💪' : 'حاول تاني ❤️'),
                        ],
                      ),
                    ),
                  ),
                  SizedBox(height: 12),
                  ElevatedButton(
                    style: ElevatedButton.styleFrom(backgroundColor: deepGreen, foregroundColor: Colors.white),
                    onPressed: () {
                      setState(() {
                        idx = (idx + 1) % ayahs.length;
                        spoken = '';
                        score = -1;
                      });
                    },
                    child: Text('الآية البعدها ➡️'),
                  ),
                ],
              ),
          ],
        ),
      ),
    );
  }
}

class AzkarPage extends StatelessWidget {
  final Map<String, String> azkar = {
    'أذكار الصباح': 'أَصْبَحْنَا وَأَصْبَحَ الْمُلْكُ لِلَّهِ...',
    'أذكار المساء': 'أَمْسَيْنَا وَأَمْسَى الْمُلْكُ لِلَّهِ...',
    'أذكار النوم': 'بِاسْمِكَ اللَّهُمَّ أَمُوتُ وَأَحْيَا',
    'أذكار بعد الصلاة': 'أَسْتَغْفِرُ اللَّهَ (ثلاثاً)...',
    'دعاء السفر': 'سُبْحَانَ الَّذِي سَخَّرَ لَنَا هَذَا...',
  };
  @override
  Widget build(BuildContext context) {
    var keys = azkar.keys.toList();
    return ListView.builder(
      itemCount: keys.length,
      itemBuilder: (c, i) {
        return Card(
          margin: EdgeInsets.all(10),
          child: ListTile(
            title: Text(keys[i], style: TextStyle(fontWeight: FontWeight.bold)),
            subtitle: Text(azkar[keys[i]]!, textAlign: TextAlign.right, style: TextStyle(fontSize: 18, height: 1.8)),
            leading: Icon(Icons.bookmark, color: gold),
          ),
        );
      },
    );
  }
}

class TafsirPage extends StatefulWidget {
  @override
  _TafsirPageState createState() => _TafsirPageState();
}

class _TafsirPageState extends State<TafsirPage> {
  List ayahs = [];
  List tafsir = [];
  int surahNum = 1;
  bool loading = false;

  @override
  void initState() {
    super.initState();
    loadTafsir(1);
  }

  loadTafsir(int n) async {
    setState(() {
      loading = true;
      surahNum = n;
    });
    var r1 = await http.get(Uri.parse('https://api.alquran.cloud/v1/surah/$n'));
    var r2 = await http.get(Uri.parse('https://api.alquran.cloud/v1/surah/$n/ar.muyassar'));
    if (r1.statusCode == 200) {
      ayahs = json.decode(r1.body)['data']['ayahs'];
    }
    if (r2.statusCode == 200) {
      tafsir = json.decode(r2.body)['data']['ayahs'];
    }
    setState(() {
      loading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Container(
          margin: EdgeInsets.all(14),
          padding: EdgeInsets.all(14),
          decoration: BoxDecoration(color: deepGreen, borderRadius: BorderRadius.circular(14)),
          child: Row(
            children: [
              Icon(Icons.lightbulb, color: gold),
              SizedBox(width: 8),
              Expanded(
                child: Text(
                  'التفسير الميسر - سورة رقم $surahNum',
                  style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                ),
              ),
              DropdownButton<int>(
                value: surahNum,
                dropdownColor: deepGreen,
                style: TextStyle(color: Colors.white),
                underline: SizedBox(),
                items: List.generate(10, (i) {
                  return DropdownMenuItem(value: i + 1, child: Text('سورة ${i + 1}'));
                }),
                onChanged: (v) {
                  if (v != null) loadTafsir(v);
                },
              ),
            ],
          ),
        ),
        Expanded(
          child: loading
              ? Center(child: CircularProgressIndicator(color: deepGreen))
              : ListView.builder(
                  itemCount: ayahs.length,
                  itemBuilder: (c, i) {
                    String tafsirText = '';
                    if (i < tafsir.length) {
                      tafsirText = tafsir[i]['text'] ?? '';
                    }
                    return Card(
                      margin: EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                      child: Padding(
                        padding: EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Text(ayahs[i]['text'], textAlign: TextAlign.right, style: TextStyle(fontSize: 24, height: 2.0)),
                            Divider(color: gold),
                            Text('التفسير:', style: TextStyle(fontWeight: FontWeight.bold, color: deepGreen)),
                            SizedBox(height: 6),
                            Text(tafsirText, textAlign: TextAlign.right, style: TextStyle(fontSize: 17, height: 1.9)),
                          ],
                        ),
                      ),
                    );
                  },
                ),
        ),
      ],
    );
  }
}

class AboutPage extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('معلومات')),
      body: Padding(
        padding: EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Icon(Icons.menu_book, size: 80, color: gold),
            SizedBox(height: 16),
            Text('أنا المسلم - حفظ القرآن', textAlign: TextAlign.center, style: TextStyle(fontSize: 26, fontWeight: FontWeight.bold, color: deepGreen)),
            SizedBox(height: 20),
            Card(
              color: Colors.white,
              child: Padding(
                padding: EdgeInsets.all(20),
                child: Text('هذا التطبيق صدقة جارية على روح الوالدة رحمها الله وغفر لها', textAlign: TextAlign.center, style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, height: 1.8)),
              ),
            ),
            SizedBox(height: 16),
            Text('مجاني 100% - بدون إعلانات', textAlign: TextAlign.center),
          ],
        ),
      ),
    );
  }
}