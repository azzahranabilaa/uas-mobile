// ============================================
// FILE: lib/services/doa_api_service.dart
// API BARU dengan data yang lebih lengkap dan benar
// ============================================

import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/doa_model.dart';

class DoaApiService {
  // Muslim API - Lebih lengkap dan terstruktur
  static const String _baseUrl = 'https://muslim-api-three.vercel.app/v1';
  
  // Fetch semua doa dari API
  static Future<List<DoaModel>> getAllDoas() async {
    try {
      final response = await http.get(
        Uri.parse('$_baseUrl/doa'),
      ).timeout(const Duration(seconds: 10));

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        
        if (data['status'] == 200 && data['data'] is List) {
          final doas = <DoaModel>[];
          
          for (var item in data['data']) {
            try {
              // Skip jika data tidak lengkap
              if (item['arab'] == null || 
                  item['arab'].toString().trim().isEmpty ||
                  item['indo'] == null ||
                  item['judul'] == null) {
                continue;
              }

              doas.add(DoaModel(
                id: item['_id']?.toString() ?? '',
                title: item['judul'] ?? 'Doa',
                arabic: item['arab'] ?? '',
                latin: item['latin'] ?? _generateLatin(item['arab'] ?? ''),
                translation: item['indo'] ?? '',
                category: _getCategoryFromSource(item['source'] ?? 'lainnya'),
              ));
            } catch (e) {
              print('Error parsing doa item: $e');
              continue;
            }
          }
          
          if (doas.isNotEmpty) {
            return doas;
          }
        }
      }
    } catch (e) {
      print('Error fetching doas: $e');
    }

    // Fallback ke data lokal jika API gagal
    return _getFallbackDoas();
  }

  // Get doas berdasarkan kategori
  static Future<List<DoaModel>> getDoasByCategory(String category) async {
    final allDoas = await getAllDoas();
    if (category == 'Semua') {
      return allDoas;
    }
    return allDoas.where((doa) => doa.category == category).toList();
  }

  // Helper: Konversi source API ke kategori
  static String _getCategoryFromSource(String source) {
    switch (source.toLowerCase()) {
      case 'quran':
        return 'Ibadah';
      case 'hadits':
      case 'hadist':
        return 'Ibadah';
      case 'pilihan':
        return 'Harian';
      case 'harian':
        return 'Harian';
      case 'ibadah':
        return 'Ibadah';
      case 'haji':
        return 'Perjalanan';
      default:
        return 'Lainnya';
    }
  }

  // Helper: Generate latin sederhana jika tidak ada
  static String _generateLatin(String arabic) {
    // Ini hanya placeholder, idealnya ada data latin dari API
    return 'Transliterasi tidak tersedia';
  }

  // Fallback doa dengan data lengkap (Arab + Latin + Terjemah)
  static List<DoaModel> _getFallbackDoas() {
    return [
      // HARIAN
      DoaModel(
        id: '1',
        title: 'Doa Bangun Tidur',
        arabic: 'الْحَمْدُ لِلَّهِ الَّذِي أَحْيَانَا بَعْدَ مَا أَمَاتَنَا وَإِلَيْهِ النُّشُورُ',
        latin: 'Alhamdulillahil-ladzi ahyana ba\'da ma amatana wa ilaihin nusyur',
        translation: 'Segala puji bagi Allah yang telah menghidupkan kami sesudah mematikan kami dan kepada-Nya kami akan dibangkitkan',
        category: 'Harian',
      ),
      DoaModel(
        id: '2',
        title: 'Doa Pagi Hari',
        arabic: 'أَصْبَحْنَا وَأَصْبَحَ الْمُلْكُ لِلَّهِ وَالْحَمْدُ لِلَّهِ',
        latin: 'Ashbahna wa ashbahal mulku lillahi walhamdu lillah',
        translation: 'Kami telah memasuki waktu pagi dan kerajaan hanya milik Allah, segala puji bagi Allah',
        category: 'Harian',
      ),
      DoaModel(
        id: '3',
        title: 'Doa Petang Hari',
        arabic: 'أَمْسَيْنَا وَأَمْسَى الْمُلْكُ لِلَّهِ وَالْحَمْدُ لِلَّهِ',
        latin: 'Amsaina wa amsal mulku lillahi walhamdu lillah',
        translation: 'Kami telah memasuki waktu petang dan kerajaan hanya milik Allah, segala puji bagi Allah',
        category: 'Harian',
      ),

      // MAKANAN
      DoaModel(
        id: '4',
        title: 'Doa Sebelum Makan',
        arabic: 'بِسْمِ اللَّهِ وَعَلَى بَرَكَةِ اللَّهِ',
        latin: 'Bismillahi wa \'ala barakatillah',
        translation: 'Dengan menyebut nama Allah dan atas berkah Allah',
        category: 'Makanan',
      ),
      DoaModel(
        id: '5',
        title: 'Doa Sesudah Makan',
        arabic: 'الْحَمْدُ لِلَّهِ الَّذِي أَطْعَمَنَا وَسَقَانَا وَجَعَلَنَا مُسْلِمِينَ',
        latin: 'Alhamdulillahil-ladzi ath\'amana wa saqana wa ja\'alana muslimin',
        translation: 'Segala puji bagi Allah yang telah memberi kami makan dan minum serta menjadikan kami muslim',
        category: 'Makanan',
      ),
      DoaModel(
        id: '6',
        title: 'Doa Minum Air',
        arabic: 'اللَّهُمَّ إِنِّي أَسْأَلُكَ عِلْمًا نَافِعًا وَرِزْقًا طَيِّبًا وَشِفَاءً مِنْ كُلِّ دَاءٍ',
        latin: 'Allahumma inni as\'aluka \'ilman nafi\'a wa rizqan thayyiba wa syifa\'an min kulli da\'',
        translation: 'Ya Allah, aku memohon kepada-Mu ilmu yang bermanfaat, rezeki yang baik, dan kesembuhan dari segala penyakit',
        category: 'Makanan',
      ),

      // TIDUR
      DoaModel(
        id: '7',
        title: 'Doa Sebelum Tidur',
        arabic: 'بِاسْمِكَ اللَّهُمَّ أَمُوتُ وَأَحْيَا',
        latin: 'Bismika Allahumma amutu wa ahya',
        translation: 'Dengan nama-Mu ya Allah aku mati dan aku hidup',
        category: 'Tidur',
      ),
      DoaModel(
        id: '8',
        title: 'Doa Ketika Mimpi Buruk',
        arabic: 'أَعُوذُ بِكَلِمَاتِ اللَّهِ التَّامَّاتِ مِنْ غَضَبِهِ وَعِقَابِهِ وَشَرِّ عِبَادِهِ',
        latin: 'A\'udzu bikalimatillahit-tammati min ghadabihi wa \'iqabihi wa syarri \'ibadihi',
        translation: 'Aku berlindung dengan kalimat-kalimat Allah yang sempurna dari murka-Nya, siksa-Nya, dan kejahatan hamba-hamba-Nya',
        category: 'Tidur',
      ),

      // RUMAH
      DoaModel(
        id: '9',
        title: 'Doa Masuk Rumah',
        arabic: 'بِسْمِ اللَّهِ وَلَجْنَا وَبِسْمِ اللَّهِ خَرَجْنَا وَعَلَى اللَّهِ رَبِّنَا تَوَكَّلْنَا',
        latin: 'Bismillahi walajna wa bismillahi kharajna wa \'alallahi rabbina tawakkalna',
        translation: 'Dengan nama Allah kami masuk, dengan nama Allah kami keluar, dan kepada Allah Tuhan kami bertawakal',
        category: 'Rumah',
      ),
      DoaModel(
        id: '10',
        title: 'Doa Keluar Rumah',
        arabic: 'بِسْمِ اللَّهِ تَوَكَّلْتُ عَلَى اللَّهِ لَا حَوْلَ وَلَا قُوَّةَ إِلَّا بِاللَّهِ',
        latin: 'Bismillahi tawakkaltu \'alallahi la hawla wa la quwwata illa billah',
        translation: 'Dengan nama Allah, aku bertawakal kepada Allah, tiada daya dan kekuatan kecuali dengan pertolongan Allah',
        category: 'Rumah',
      ),

      // IBADAH
      DoaModel(
        id: '11',
        title: 'Doa Masuk Masjid',
        arabic: 'اللَّهُمَّ افْتَحْ لِي أَبْوَابَ رَحْمَتِكَ',
        latin: 'Allahumma aftah li abwaba rahmatik',
        translation: 'Ya Allah, bukakanlah untukku pintu-pintu rahmat-Mu',
        category: 'Ibadah',
      ),
      DoaModel(
        id: '12',
        title: 'Doa Keluar Masjid',
        arabic: 'اللَّهُمَّ إِنِّي أَسْأَلُكَ مِنْ فَضْلِكَ',
        latin: 'Allahumma inni as\'aluka min fadlik',
        translation: 'Ya Allah, sesungguhnya aku memohon kepada-Mu dari karunia-Mu',
        category: 'Ibadah',
      ),
      DoaModel(
        id: '13',
        title: 'Doa Setelah Adzan',
        arabic: 'اللَّهُمَّ رَبَّ هَذِهِ الدَّعْوَةِ التَّامَّةِ وَالصَّلَاةِ الْقَائِمَةِ آتِ مُحَمَّدًا الْوَسِيلَةَ وَالْفَضِيلَةَ وَابْعَثْهُ مَقَامًا مَحْمُودًا الَّذِي وَعَدْتَهُ',
        latin: 'Allahumma rabba hadzihid da\'watit tammati wash shalati al qa\'imati aati Muhammadan al wasilata wal fadhilata wab\'ats-hu maqaman mahmudanil ladzi wa\'adtah',
        translation: 'Ya Allah, Tuhan pemilik seruan yang sempurna ini, shalat yang telah dikumandangkan, berilah Muhammad wasilah dan keutamaan, dan bangkitkanlah dia pada tempat yang terpuji yang telah Engkau janjikan',
        category: 'Ibadah',
      ),
      DoaModel(
        id: '14',
        title: 'Doa Setelah Sholat',
        arabic: 'اللَّهُمَّ أَعِنِّي عَلَى ذِكْرِكَ وَشُكْرِكَ وَحُسْنِ عِبَادَتِكَ',
        latin: 'Allahumma a\'inni \'ala dzikrika wa syukrika wa husni \'ibadatik',
        translation: 'Ya Allah, tolonglah aku untuk mengingat-Mu, bersyukur kepada-Mu, dan beribadah dengan baik kepada-Mu',
        category: 'Ibadah',
      ),

      // PERJALANAN
      DoaModel(
        id: '15',
        title: 'Doa Naik Kendaraan',
        arabic: 'سُبْحَانَ الَّذِي سَخَّرَ لَنَا هَذَا وَمَا كُنَّا لَهُ مُقْرِنِينَ وَإِنَّا إِلَى رَبِّنَا لَمُنْقَلِبُونَ',
        latin: 'Subhanalladzi sakhkhara lana hadza wa ma kunna lahu muqrinin wa inna ila rabbina lamunqalibun',
        translation: 'Maha Suci Allah yang telah menundukkan semua ini bagi kami padahal kami sebelumnya tidak mampu menguasainya, dan sesungguhnya kami akan kembali kepada Tuhan kami',
        category: 'Perjalanan',
      ),
      DoaModel(
        id: '16',
        title: 'Doa Bepergian',
        arabic: 'اللَّهُمَّ إِنَّا نَسْأَلُكَ فِي سَفَرِنَا هَذَا الْبِرَّ وَالتَّقْوَى وَمِنَ الْعَمَلِ مَا تَرْضَى',
        latin: 'Allahumma inna nas\'aluka fi safarina hadza al birra wat taqwa wa minal \'amali ma tardha',
        translation: 'Ya Allah, kami mohon kepada-Mu dalam perjalanan kami ini kebaikan dan ketaqwaan, serta amal yang Engkau ridhai',
        category: 'Perjalanan',
      ),
      DoaModel(
        id: '17',
        title: 'Doa Sampai Tujuan',
        arabic: 'الْحَمْدُ لِلَّهِ الَّذِي سَلَّمَنَا وَآوَانَا وَأَطْعَمَنَا وَسَقَانَا',
        latin: 'Alhamdulillahilladzi sallamana wa awana wa ath\'amana wa saqana',
        translation: 'Segala puji bagi Allah yang telah menyelamatkan kami, memberi tempat tinggal, memberi makan dan minum',
        category: 'Perjalanan',
      ),

      // LAINNYA
      DoaModel(
        id: '18',
        title: 'Doa Memohon Ilmu',
        arabic: 'رَبِّ زِدْنِي عِلْمًا وَارْزُقْنِي فَهْمًا',
        latin: 'Rabbi zidni \'ilma warzuqni fahma',
        translation: 'Ya Tuhanku, tambahkanlah kepadaku ilmu dan anugerahkanlah aku pemahaman',
        category: 'Lainnya',
      ),
      DoaModel(
        id: '19',
        title: 'Doa Ketika Hujan',
        arabic: 'اللَّهُمَّ صَيِّبًا نَافِعًا',
        latin: 'Allahumma shayyiban nafi\'a',
        translation: 'Ya Allah, turunkanlah hujan yang bermanfaat',
        category: 'Lainnya',
      ),
      DoaModel(
        id: '20',
        title: 'Doa Setelah Hujan',
        arabic: 'مُطِرْنَا بِفَضْلِ اللَّهِ وَرَحْمَتِهِ',
        latin: 'Muthirna bifadhlillahi wa rahmatihi',
        translation: 'Kami diberi hujan berkat karunia Allah dan rahmat-Nya',
        category: 'Lainnya',
      ),
      DoaModel(
        id: '21',
        title: 'Doa Mohon Perlindungan',
        arabic: 'أَعُوذُ بِكَلِمَاتِ اللَّهِ التَّامَّاتِ مِنْ شَرِّ مَا خَلَقَ',
        latin: 'A\'udzu bikalimatillahit-tammati min syarri ma khalaq',
        translation: 'Aku berlindung dengan kalimat-kalimat Allah yang sempurna dari kejahatan makhluk yang diciptakan-Nya',
        category: 'Lainnya',
      ),
      DoaModel(
        id: '22',
        title: 'Doa Ketika Sakit',
        arabic: 'اللَّهُمَّ رَبَّ النَّاسِ أَذْهِبِ الْبَاسَ اشْفِ أَنْتَ الشَّافِي',
        latin: 'Allahumma rabban nasi adzhib al ba\'sa isyfi anta al syafi',
        translation: 'Ya Allah, Tuhan manusia, hilangkanlah penyakit ini, sembuhkanlah, Engkaulah Maha Penyembuh',
        category: 'Lainnya',
      ),
      DoaModel(
        id: '23',
        title: 'Doa Kebaikan Dunia Akhirat',
        arabic: 'رَبَّنَا آتِنَا فِي الدُّنْيَا حَسَنَةً وَفِي الْآخِرَةِ حَسَنَةً وَقِنَا عَذَابَ النَّارِ',
        latin: 'Rabbana atina fid dunya hasanatan wa fil akhirati hasanatan wa qina \'adzaban nar',
        translation: 'Ya Tuhan kami, berilah kami kebaikan di dunia dan kebaikan di akhirat, dan peliharalah kami dari siksa api neraka',
        category: 'Lainnya',
      ),
    ];
  }
}