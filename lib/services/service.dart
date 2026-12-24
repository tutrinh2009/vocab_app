import 'dart:convert';
import 'package:http/http.dart' as http;
import '../core/api.dart';
import '../models/vocab.dart';

class VocabApiService {
  Future<Map<String, dynamic>> login(String username, String password) async {
    final response = await http.post(
      Uri.parse(ApiConstants.loginEndpoint),
      headers: {'Content-Type': 'application/json'},
      body: json.encode({
        'username': username.trim(),
        'password': password.trim(),
      }),
    );

    if (response.statusCode == 200) {
      return json.decode(response.body) as Map<String, dynamic>;
    } else {
      throw Exception('Sai tài khoản hoặc mật khẩu!');
    }
  }

  static final List<Map<String, dynamic>> _curatedVocabs = [
    // ===== LEVEL A1-A2 =====
    {
      'id': 1,
      'word': 'Greet',
      'phonetic': '/ɡriːt/',
      'partOfSpeech': '(verb)',
      'meaning': 'Chào hỏi',
      'example': 'She always smiles to greet her neighbors.',
      'viExample': 'Cô ấy luôn mỉm cười để chào hỏi hàng xóm.',
      'tags': ['basic', 'daily'],
      'category': 'Giao tiếp',
      'level': 'A1-A2',
    },
    {
      'id': 2,
      'word': 'Schedule',
      'phonetic': '/ˈskedʒ.uːl/',
      'partOfSpeech': '(noun)',
      'meaning': 'Lịch trình, thời gian biểu',
      'example': 'My schedule is very busy today.',
      'viExample': 'Lịch trình hôm nay của tôi rất bận rộn.',
      'tags': ['work', 'time'],
      'category': 'TOEIC',
      'level': 'A1-A2',
    },
    {
      'id': 3,
      'word': 'Laptop',
      'phonetic': '/ˈlæp.tɒp/',
      'partOfSpeech': '(noun)',
      'meaning': 'Máy tính xách tay',
      'example': 'I bring my laptop to school every day.',
      'viExample': 'Tôi mang máy tính xách tay đến trường mỗi ngày.',
      'tags': ['tech', 'device'],
      'category': 'Công nghệ',
      'level': 'A1-A2',
    },
    {
      'id': 4,
      'word': 'Healthy',
      'phonetic': '/ˈhel.θi/',
      'partOfSpeech': '(adj)',
      'meaning': 'Khỏe mạnh, lành mạnh',
      'example': 'Eating vegetables keeps you healthy.',
      'viExample': 'Ăn rau giúp bạn giữ sức khỏe tốt.',
      'tags': ['life', 'basic'],
      'category': 'Cơ bản',
      'level': 'A1-A2',
    },
    {
      'id': 5,
      'word': 'Improve',
      'phonetic': '/ɪmˈpruːv/',
      'partOfSpeech': '(verb)',
      'meaning': 'Cải thiện, nâng cao',
      'example': 'Practice daily to improve your English.',
      'viExample': 'Luyện tập mỗi ngày để cải thiện tiếng Anh của bạn.',
      'tags': ['study', 'skill'],
      'category': 'IELTS',
      'level': 'A1-A2',
    },

    // ===== LEVEL B1-B2 =====
    {
      'id': 6,
      'word': 'Negotiate',
      'phonetic': '/nəˈɡoʊ.ʃi.eɪt/',
      'partOfSpeech': '(verb)',
      'meaning': 'Đàm phán, thương lượng',
      'example': 'They are trying to negotiate a fair contract.',
      'viExample': 'Họ đang cố gắng thương lượng một hợp đồng công bằng.',
      'tags': ['business', 'meeting'],
      'category': 'TOEIC',
      'level': 'B1-B2',
    },
    {
      'id': 7,
      'word': 'Algorithm',
      'phonetic': '/ˈæl.ɡə.rɪ.ðəm/',
      'partOfSpeech': '(noun)',
      'meaning': 'Thuật toán',
      'example': 'The search engine uses a smart algorithm.',
      'viExample': 'Công cụ tìm kiếm sử dụng một thuật toán thông minh.',
      'tags': ['coding', 'tech'],
      'category': 'Công nghệ',
      'level': 'B1-B2',
    },
    {
      'id': 8,
      'word': 'Confident',
      'phonetic': '/ˈkɒn.fɪ.dənt/',
      'partOfSpeech': '(adj)',
      'meaning': 'Tự tin',
      'example': 'She feels confident speaking in public.',
      'viExample': 'Cô ấy cảm thấy tự tin khi nói trước đám đông.',
      'tags': ['speaking', 'emotion'],
      'category': 'Giao tiếp',
      'level': 'B1-B2',
    },
    {
      'id': 9,
      'word': 'Sustainable',
      'phonetic': '/səˈsteɪ.nə.bəl/',
      'partOfSpeech': '(adj)',
      'meaning': 'Bền vững',
      'example': 'We need more sustainable energy sources.',
      'viExample': 'Chúng ta cần nhiều nguồn năng lượng bền vững hơn.',
      'tags': ['environment', 'essay'],
      'category': 'IELTS',
      'level': 'B1-B2',
    },
    {
      'id': 10,
      'word': 'Opportunity',
      'phonetic': '/ˌɒp.əˈtʃuː.nə.ti/',
      'partOfSpeech': '(noun)',
      'meaning': 'Cơ hội',
      'example': 'This job is a great opportunity for growth.',
      'viExample': 'Công việc này là một cơ hội tuyệt vời để phát triển.',
      'tags': ['career', 'life'],
      'category': 'Cơ bản',
      'level': 'B1-B2',
    },

    // ===== LEVEL C1-C2 =====
    {
      'id': 11,
      'word': 'Perseverance',
      'phonetic': '/ˌpɜː.sɪˈvɪə.rəns/',
      'partOfSpeech': '(noun)',
      'meaning': 'Sự kiên trì, bền bỉ',
      'example': 'Perseverance leads to long-term success.',
      'viExample': 'Sự kiên trì dẫn đến thành công lâu dài.',
      'tags': ['mindset', 'academic'],
      'category': 'IELTS',
      'level': 'C1-C2',
    },
    {
      'id': 12,
      'word': 'Infrastructure',
      'phonetic': '/ˈɪn.frə.strʌk.tʃər/',
      'partOfSpeech': '(noun)',
      'meaning': 'Cơ sở hạ tầng',
      'example': 'Cloud infrastructure supports millions of users.',
      'viExample': 'Cơ sở hạ tầng đám mây hỗ trợ hàng triệu người dùng.',
      'tags': ['cloud', 'system'],
      'category': 'Công nghệ',
      'level': 'C1-C2',
    },
    {
      'id': 13,
      'word': 'Articulate',
      'phonetic': '/ɑːˈtɪk.jə.lət/',
      'partOfSpeech': '(adj)',
      'meaning': 'Ăn nói lưu loát, rõ ràng',
      'example': 'He gave an articulate presentation to the board.',
      'viExample': 'Anh ấy đã có một bài thuyết trình rõ ràng trước hội đồng.',
      'tags': ['speaking', 'fluent'],
      'category': 'Giao tiếp',
      'level': 'C1-C2',
    },
    {
      'id': 14,
      'word': 'Compensation',
      'phonetic': '/ˌkɒm.penˈseɪ.ʃən/',
      'partOfSpeech': '(noun)',
      'meaning': 'Tiền bồi thường, đãi ngộ',
      'example': 'The company offers competitive compensation.',
      'viExample': 'Công ty cung cấp mức đãi ngộ cạnh tranh.',
      'tags': ['hr', 'salary'],
      'category': 'TOEIC',
      'level': 'C1-C2',
    },
    {
      'id': 15,
      'word': 'Comprehensive',
      'phonetic': '/ˌkɒm.prɪˈhen.sɪv/',
      'partOfSpeech': '(adj)',
      'meaning': 'Toàn diện, bao quát',
      'example': 'This guide provides a comprehensive overview.',
      'viExample': 'Tài liệu này cung cấp cái nhìn tổng quan toàn diện.',
      'tags': ['formal', 'academic'],
      'category': 'Cơ bản',
      'level': 'C1-C2',
    },
  ];

  Future<List<VocabModel>> fetchVocabs({
    String level = 'Tất cả',
    String category = 'Tất cả',
  }) async {
    try {
      await http.get(Uri.parse(ApiConstants.vocabEndpoint));
    } catch (_) {}

    final allVocabs =
        _curatedVocabs.map((item) => VocabModel.fromJson(item)).toList();

    return allVocabs.where((v) {
      final matchLevel = (level == 'Tất cả') || (v.level == level);
      final matchCategory = (category == 'Tất cả') || (v.category == category);
      return matchLevel && matchCategory;
    }).toList();
  }
}