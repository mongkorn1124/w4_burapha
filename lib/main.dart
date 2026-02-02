import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'firebase_options.dart';

void main() async {
  // เตรียม Flutter ก่อนใช้งาน async
  WidgetsFlutterBinding.ensureInitialized();

  // เริ่มต้น Firebase
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  runApp(const MyApp());
}

// -------------------- APP --------------------
class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: ThemeData.dark(), // ใช้ธีมมืดแบบง่าย
      home: const MyHomePage(),
    );
  }
}

// -------------------- HOME PAGE --------------------
class MyHomePage extends StatefulWidget {
  const MyHomePage({super.key});

  @override
  State<MyHomePage> createState() => _MyHomePageState();
}

class _MyHomePageState extends State<MyHomePage> {
  // controller สำหรับรับค่าจาก TextField
  final songCtrl = TextEditingController();
  final artistCtrl = TextEditingController();
  final typeCtrl = TextEditingController();

  // ฟังก์ชันเพิ่มเพลง
  void addSong() async {
    // ตรวจสอบว่ากรอกครบหรือไม่
    if (songCtrl.text.isEmpty ||
        artistCtrl.text.isEmpty ||
        typeCtrl.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("กรอกข้อมูลให้ครบ")),
      );
      return;
    }

    // เพิ่มข้อมูลลง Firestore
    await FirebaseFirestore.instance.collection("songs").add({
      "songName": songCtrl.text,
      "artist": artistCtrl.text,
      "songType": typeCtrl.text,
    });

    // ล้างข้อมูลในช่องกรอก
    songCtrl.clear();
    artistCtrl.clear();
    typeCtrl.clear();
  }

  @override
  void dispose() {
    // เคลียร์ memory
    songCtrl.dispose();
    artistCtrl.dispose();
    typeCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Music Library"),
        centerTitle: true,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            // ---------- FORM เพิ่มเพลง ----------
            TextField(
              controller: songCtrl,
              decoration: const InputDecoration(
                labelText: "ชื่อเพลง",
                prefixIcon: Icon(Icons.music_note),
              ),
            ),
            const SizedBox(height: 8),
            TextField(
              controller: artistCtrl,
              decoration: const InputDecoration(
                labelText: "ศิลปิน",
                prefixIcon: Icon(Icons.person),
              ),
            ),
            const SizedBox(height: 8),
            TextField(
              controller: typeCtrl,
              decoration: const InputDecoration(
                labelText: "แนวเพลง",
                prefixIcon: Icon(Icons.album),
              ),
            ),
            const SizedBox(height: 12),
            ElevatedButton(
              onPressed: addSong,
              child: const Text("เพิ่มเพลง"),
            ),

            const SizedBox(height: 20),

            // ---------- LIST เพลง ----------
            Expanded(
              child: StreamBuilder<QuerySnapshot>(
                // ดึงข้อมูลจาก Firestore แบบ real-time
                stream: FirebaseFirestore.instance
                    .collection("songs")
                    .snapshots(),
                builder: (context, snapshot) {
                  // กำลังโหลดข้อมูล
                  if (!snapshot.hasData) {
                    return const Center(
                        child: CircularProgressIndicator());
                  }

                  var songs = snapshot.data!.docs;

                  // ไม่มีข้อมูล
                  if (songs.isEmpty) {
                    return const Center(child: Text("ยังไม่มีเพลง"));
                  }

                  // แสดงรายการเพลง
                  return ListView.builder(
                    itemCount: songs.length,
                    itemBuilder: (context, index) {
                      var song = songs[index];

                      return Card(
                        child: ListTile(
                          leading: const Icon(Icons.music_note),
                          title: Text(song["songName"]),
                          subtitle: Text(song["artist"]),
                          trailing: const Icon(Icons.arrow_forward),
                          onTap: () {
                            // ไปหน้ารายละเอียด
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => SongDetailPage(
                                  songName: song["songName"],
                                  artist: song["artist"],
                                  songType: song["songType"],
                                ),
                              ),
                            );
                          },
                        ),
                      );
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// -------------------- DETAIL PAGE --------------------
class SongDetailPage extends StatelessWidget {
  final String songName;
  final String artist;
  final String songType;

  const SongDetailPage({
    super.key,
    required this.songName,
    required this.artist,
    required this.songType,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("รายละเอียดเพลง")),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // แสดงชื่อเพลง
            Text(
              songName,
              style: const TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 12),

            // แสดงศิลปิน
            Row(
              children: [
                const Icon(Icons.person),
                const SizedBox(width: 8),
                Text(artist, style: const TextStyle(fontSize: 18)),
              ],
            ),
            const SizedBox(height: 8),

            // แสดงแนวเพลง
            Row(
              children: [
                const Icon(Icons.album),
                const SizedBox(width: 8),
                Text(songType, style: const TextStyle(fontSize: 18)),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
