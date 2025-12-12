import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/article_model.dart';

class ArticleApiService {
  // Menggunakan Islamic Network API untuk Hadits sebagai artikel
  static const String _baseUrl = 'https://api.hadith.gading.dev';
  
  // List hadits books yang tersedia
  static const List<Map<String, String>> _hadithBooks = [
    {'id': 'abu-dawud', 'name': 'Abu Dawud', 'category': 'Hadits'},
    {'id': 'ahmad', 'name': 'Musnad Ahmad', 'category': 'Hadits'},
    {'id': 'bukhari', 'name': 'Shahih Bukhari', 'category': 'Hadits'},
    {'id': 'darimi', 'name': 'Sunan Ad-Darimi', 'category': 'Hadits'},
    {'id': 'ibnu-majah', 'name': 'Sunan Ibnu Majah', 'category': 'Hadits'},
    {'id': 'malik', 'name': 'Muwatha Malik', 'category': 'Hadits'},
    {'id': 'muslim', 'name': 'Shahih Muslim', 'category': 'Hadits'},
    {'id': 'nasai', 'name': 'Sunan An-Nasa\'i', 'category': 'Hadits'},
    {'id': 'tirmidzi', 'name': 'Sunan At-Tirmidzi', 'category': 'Hadits'},
  ];
  
  // Fallback articles jika API gagal
  static List<ArticleModel> _getFallbackArticles() {
    return [
      ArticleModel(
        title: 'Keutamaan Membaca Al-Qur\'an Setiap Hari',
        category: 'Ibadah',
        content: 'Membaca Al-Qur\'an setiap hari memiliki keutamaan yang luar biasa. Setiap huruf yang dibaca akan mendapat 10 kebaikan. Rasulullah SAW bersabda: "Barangsiapa membaca satu huruf dari Kitabullah (Al-Qur\'an), maka baginya satu kebaikan, dan satu kebaikan akan dibalas sepuluh kali lipat. Aku tidak mengatakan Alif Lam Mim itu satu huruf, tetapi Alif satu huruf, Lam satu huruf, dan Mim satu huruf." (HR. Tirmidzi)',
        image: '📖',
        date: '22 Des 2024',
      ),
      ArticleModel(
        title: 'Adab Bertetangga dalam Islam',
        category: 'Akhlak',
        content: 'Islam sangat menekankan pentingnya menjaga hubungan baik dengan tetangga. Rasulullah SAW bersabda: "Jibril senantiasa berpesan kepadaku tentang tetangga, sehingga aku mengira bahwa tetangga akan menjadi ahli waris." Tetangga memiliki hak untuk diperlakukan dengan baik, tidak diganggu, dan dibantu ketika membutuhkan pertolongan.',
        image: '🏘️',
        date: '21 Des 2024',
      ),
      ArticleModel(
        title: 'Hikmah di Balik Sholat 5 Waktu',
        category: 'Fiqih',
        content: 'Sholat lima waktu bukan sekadar kewajiban, tetapi juga cara Allah mengatur waktu kita agar selalu ingat kepada-Nya. Lima waktu sholat tersebar sepanjang hari: Subuh (fajar), Dzuhur (siang), Ashar (sore), Maghrib (petang), dan Isya (malam). Dengan sholat, kita selalu terhubung dengan Allah di setiap fase hari kita.',
        image: '🕌',
        date: '20 Des 2024',
      ),
      ArticleModel(
        title: 'Cara Mengelola Harta dengan Benar',
        category: 'Muamalah',
        content: 'Harta adalah amanah dari Allah. Islam mengajarkan kita untuk mengelola harta dengan bijak: tidak boros, tidak pelit, dan tidak lupa bersedekah. Allah berfirman: "Dan berikanlah kepada keluarga-keluarga yang dekat akan haknya, kepada orang miskin dan orang yang dalam perjalanan; dan janganlah kamu menghambur-hamburkan (hartamu) secara boros." (QS. Al-Isra: 26)',
        image: '💰',
        date: '19 Des 2024',
      ),
      ArticleModel(
        title: 'Keistimewaan Bulan Ramadan',
        category: 'Ibadah',
        content: 'Bulan Ramadan adalah bulan yang penuh berkah. Di bulan ini, pahala ibadah dilipat gandakan, pintu surga dibuka, pintu neraka ditutup, dan syetan dibelenggu. Rasulullah SAW bersabda: "Barangsiapa yang berpuasa Ramadan karena iman dan mengharap ridha Allah, maka diampunilah dosa-dosanya yang telah lalu." (HR. Bukhari dan Muslim)',
        image: '🌙',
        date: '18 Des 2024',
      ),
      ArticleModel(
        title: 'Pentingnya Silaturahmi dalam Islam',
        category: 'Akhlak',
        content: 'Silaturahmi atau menyambung tali persaudaraan sangat dianjurkan dalam Islam. Rasulullah SAW bersabda: "Barangsiapa yang ingin dilapangkan rezekinya dan dipanjangkan umurnya, maka hendaklah ia menyambung silaturahmi." Silaturahmi dapat dilakukan dengan cara mengunjungi saudara, bertukar kabar, atau sekadar mengirim salam.',
        image: '👨‍👩‍👧‍👦',
        date: '17 Des 2024',
      ),
      ArticleModel(
        title: 'Tata Cara Berwudhu yang Benar',
        category: 'Fiqih',
        content: 'Wudhu adalah syarat sahnya sholat. Tata cara wudhu dimulai dengan niat, kemudian membasuh muka, tangan hingga siku, mengusap kepala, dan membasuh kaki hingga mata kaki. Setiap rukun wudhu harus dilakukan dengan tertib dan tidak terputus. Rasulullah SAW bersabda: "Barangsiapa yang berwudhu dengan baik, maka keluarlah dosa-dosanya dari tubuhnya." (HR. Muslim)',
        image: '💧',
        date: '16 Des 2024',
      ),
      ArticleModel(
        title: 'Zakat: Membersihkan Harta dan Jiwa',
        category: 'Muamalah',
        content: 'Zakat adalah kewajiban bagi setiap muslim yang mampu. Zakat berfungsi untuk membersihkan harta dan jiwa dari sifat kikir. Ada dua jenis zakat utama: zakat fitrah (diberikan di bulan Ramadan) dan zakat mal (zakat harta). Dengan berzakat, kita membantu sesama dan mendapat keberkahan dalam harta kita.',
        image: '🤲',
        date: '15 Des 2024',
      ),
    ];
  }
  
  // Fetch articles from API
  static Future<List<ArticleModel>> getArticles() async {
    try {
      List<ArticleModel> allArticles = [];
      
      // Ambil beberapa hadits dari berbagai kitab
      for (var book in _hadithBooks.take(5)) {
        try {
          final response = await http.get(
            Uri.parse('$_baseUrl/books/${book['id']}?range=1-3'),
          ).timeout(const Duration(seconds: 5));
          
          if (response.statusCode == 200) {
            final data = json.decode(response.body);
            
            if (data['data'] != null && data['data']['hadiths'] != null) {
              final hadiths = data['data']['hadiths'] as List;
              
              for (var hadith in hadiths) {
                allArticles.add(ArticleModel(
                  title: 'Hadits ${book['name']} - ${hadith['number']}',
                  category: book['category']!,
                  content: hadith['arab'] != null 
                      ? '${hadith['arab']}\n\nTerjemahan:\n${hadith['id'] ?? 'Tidak ada terjemahan'}'
                      : hadith['id'] ?? 'Konten tidak tersedia',
                  image: _getCategoryEmoji(book['category']!),
                  date: _formatDate(DateTime.now()),
                ));
              }
            }
          }
        } catch (e) {
          print('Error fetching from ${book['name']}: $e');
          continue;
        }
      }
      
      // Jika API berhasil tapi artikel kosong, atau jika ada artikel, tambahkan fallback
      if (allArticles.isEmpty) {
        return _getFallbackArticles();
      }
      
      // Gabungkan dengan fallback articles
      allArticles.addAll(_getFallbackArticles());
      
      return allArticles;
    } catch (e) {
      print('Error fetching articles: $e');
      return _getFallbackArticles();
    }
  }
  
  // Get articles by category
  static Future<List<ArticleModel>> getArticlesByCategory(String category) async {
    final articles = await getArticles();
    if (category == 'Semua') {
      return articles;
    }
    return articles.where((a) => a.category == category).toList();
  }
  
  // Helper: Get emoji based on category
  static String _getCategoryEmoji(String category) {
    switch (category) {
      case 'Hadits':
        return '📜';
      case 'Ibadah':
        return '🕌';
      case 'Akhlak':
        return '💝';
      case 'Fiqih':
        return '📚';
      case 'Muamalah':
        return '💰';
      default:
        return '📖';
    }
  }
  
  // Helper: Format date
  static String _formatDate(DateTime date) {
    const months = [
      'Jan', 'Feb', 'Mar', 'Apr', 'Mei', 'Jun',
      'Jul', 'Agt', 'Sep', 'Okt', 'Nov', 'Des'
    ];
    return '${date.day} ${months[date.month - 1]} ${date.year}';
  }
}