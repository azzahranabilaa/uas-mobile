import '../models/article_model.dart';

class ArticleService {
  static List<ArticleModel> getArticles() {
    return [
      ArticleModel(
        title: 'Keutamaan Membaca Al-Qur\'an Setiap Hari',
        category: 'Ibadah',
        content: 'Membaca Al-Qur\'an setiap hari memiliki keutamaan yang luar biasa. Setiap huruf yang dibaca akan mendapat 10 kebaikan...',
        image: '📖',
        date: '22 Okt 2025',
      ),
      ArticleModel(
        title: 'Adab Bertetangga dalam Islam',
        category: 'Akhlak',
        content: 'Islam sangat menekankan pentingnya menjaga hubungan baik dengan tetangga. Rasulullah SAW bersabda...',
        image: '🏘️',
        date: '21 Okt 2025',
      ),
      ArticleModel(
        title: 'Hikmah di Balik Sholat 5 Waktu',
        category: 'Fiqih',
        content: 'Sholat lima waktu bukan sekadar kewajiban, tetapi juga cara Allah mengatur waktu kita agar selalu ingat kepada-Nya...',
        image: '🕌',
        date: '20 Okt 2025',
      ),
      ArticleModel(
        title: 'Cara Mengelola Harta dengan Benar',
        category: 'Muamalah',
        content: 'Harta adalah amanah dari Allah. Pelajari bagaimana cara mengelola harta dengan benar menurut Islam...',
        image: '💰',
        date: '19 Okt 2025',
      ),
      ArticleModel(
        title: 'Keistimewaan Bulan Ramadan',
        category: 'Ibadah',
        content: 'Bulan Ramadan adalah bulan yang penuh berkah. Di bulan ini, pahala ibadah dilipat gandakan...',
        image: '🌙',
        date: '18 Okt 2025',
      ),
    ];
  }
}