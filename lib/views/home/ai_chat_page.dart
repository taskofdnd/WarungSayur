import 'package:flutter/material.dart';
import 'package:google_generative_ai/google_generative_ai.dart';

class AiChatPage extends StatefulWidget {
  const AiChatPage({super.key});

  @override
  State<AiChatPage> createState() => _AiChatPageState();
}

class _AiChatPageState extends State<AiChatPage> {
  final TextEditingController _chatController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  
  // Menyimpan histori obrolan di dalam aplikasi
  final List<Map<String, String>> _messages = [
    {
      'role': 'bot',
      'text': 'Halo! Saya Asisten Memasak SayurFresh. 🥦\n\nAda sayur apa saja di kulkasmu hari ini? Tanyakan ide resep masakan atau tips memasak sehat di sini!'
    }
  ];
  
  bool _isLoading = false;

  // Fungsi untuk mengirim pesan ke Google Gemini AI
  Future<void> _sendMessage() async {
    final userText = _chatController.text.trim();
    if (userText.isEmpty) return;

    _chatController.clear();
    setState(() {
      _messages.add({'role': 'user', 'text': userText});
      _isLoading = true;
    });
    _scrollToBottom();

    try {
      // GANTI DENGAN GEMINI API KEY KAMU SENDIRI
      const apiKey = "ISI_API_KEY_GEMINI_KAMU_DI_SINI";
      
      final model = GenerativeModel(model: 'gemini-pro', apiKey: apiKey);
      
      // Instruksi sistem (System Prompt) agar AI fokus menjadi ahli masak sayur
      final prompt = "Kamu adalah koki profesional dan ahli nutrisi dari SayurFresh. Jawablah pertanyaan user berikut dengan ramah dan bahasa Indonesia yang santai. Berikan rekomendasi resep masakan, takaran bahan, serta langkah pembuatan yang jelas jika ditanya tentang resep. Pertanyaan: $userText";

      final content = [Content.text(prompt)];
      final response = await model.generateContent(content);
      
      setState(() {
        _messages.add({
          'role': 'bot',
          'text': response.text ?? 'Maaf, saya tidak menangkap maksud Anda.'
        });
      });
    } catch (e) {
      setState(() {
        _messages.add({
          'role': 'bot',
          'text': 'Koneksi ke asisten AI terputus. Pastikan API Key kamu sudah terpasang dengan benar.'
        });
      });
    } finally {
      setState(() {
        _isLoading = false;
      });
      _scrollToBottom();
    }
  }

  // Otomatis menggulir chat ke baris paling bawah saat ada pesan baru
  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Row(
          children: [
            Icon(Icons.psychology, color: Colors.white),
            SizedBox(width: 8),
            Text("Asisten Masak AI"),
          ],
        ),
        backgroundColor: Colors.green,
        foregroundColor: Colors.white,
      ),
      body: Column(
        children: [
          // 1. DAFTAR CHAT BUBBLE
          Expanded(
            child: ListView.builder(
              controller: _scrollController,
              padding: const EdgeInsets.all(16),
              itemCount: _messages.length,
              itemBuilder: (context, index) {
                final msg = _messages[index];
                final isUser = msg['role'] == 'user';
                
                return Align(
                  alignment: isUser ? Alignment.centerRight : Alignment.centerLeft,
                  child: Container(
                    margin: const EdgeInsets.symmetric(vertical: 6),
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: isUser ? Colors.green[100] : Colors.grey[200],
                      borderRadius: BorderRadius.only(
                        topLeft: const Radius.circular(12),
                        topRight: const Radius.circular(12),
                        bottomLeft: Radius.circular(isUser ? 12 : 0),
                        bottomRight: Radius.circular(isUser ? 0 : 12),
                      ),
                    ),
                    constraints: BoxConstraints(
                      maxWidth: MediaQuery.of(context).size.width * 0.75,
                    ),
                    child: Text(
                      msg['text']!,
                      style: const TextStyle(fontSize: 14, color: Colors.black87, height: 1.3),
                    ),
                  ),
                );
              },
            ),
          ),

          // Loading Indikator saat AI berpikir
          if (_isLoading)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 8.0),
              child: Center(
                child: SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(strokeWidth: 2, color: Colors.green),
                ),
              ),
            ),

          // 2. INPUT BAR CHAT (KOTAK KETIK PESAN)
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            decoration: BoxDecoration(
              color: Colors.white,
              boxShadow: [
                BoxShadow(color: Colors.grey.withOpacity(0.2), blurRadius: 5, spreadRadius: 1)
              ],
            ),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _chatController,
                    decoration: InputDecoration(
                      hintText: "Tanya resep tumis kangkung...",
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(24),
                        borderSide: BorderSide.none,
                      ),
                      fillColor: Colors.grey[100],
                      filled: true,
                      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                    ),
                    onSubmitted: (_) => _sendMessage(),
                  ),
                ),
                const SizedBox(width: 8),
                IconButton(
                  icon: const Icon(Icons.send_rounded, color: Colors.green),
                  onPressed: _sendMessage,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}