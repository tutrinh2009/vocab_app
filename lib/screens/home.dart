import 'package:flutter/material.dart';
import 'package:flutter_tts/flutter_tts.dart';
import '../models/vocab.dart';
import '../services/service.dart';
import 'flashcard.dart';
import 'login.dart';

class MainLayout extends StatefulWidget {
  final String userName;
  final String? avatarUrl;

  const MainLayout({super.key, required this.userName, this.avatarUrl});

  @override
  State<MainLayout> createState() => _MainLayoutState();
}

class _MainLayoutState extends State<MainLayout> {
  final _apiService = VocabApiService();
  final _tts = FlutterTts();

  int _selectedIndex = 0;
  List<VocabModel> _vocabs = [];
  bool _isLoading = true;
  String? _error;

  String _selectedLevel = 'Tất cả';
  String _selectedCategory = 'Tất cả';
  double _speechRate = 0.5;

  @override
  void initState() {
    super.initState();
    _tts.setSpeechRate(_speechRate);
    _fetchData();
  }

  @override
  void dispose() {
    _tts.stop();
    super.dispose();
  }

  Future<void> _fetchData() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });
    try {
      final data = await _apiService.fetchVocabs(
        level: _selectedLevel,
        category: _selectedCategory,
      );
      if (!mounted) return;
      setState(() {
        _vocabs = data;
        _isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = e.toString();
        _isLoading = false;
      });
    }
  }

  Future<void> _speakWordAndMeaning(VocabModel v) async {
    await _tts.stop();
    await _tts.setLanguage('en-US');
    await _tts.setSpeechRate(_speechRate);
    await _tts.awaitSpeakCompletion(true);
    await _tts.speak(v.word);

    await _tts.setLanguage('vi-VN');
    await _tts.speak(v.meaning);
  }

  void _logout() {
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (_) => const LoginScreen()),
    );
  }

  void _openSettingsDialog() {
    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          title: const Text('Cài đặt'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Tốc độ phát âm: ${_speechRate.toStringAsFixed(1)}x'),
              Slider(
                value: _speechRate,
                min: 0.2,
                max: 1.0,
                divisions: 8,
                onChanged: (v) {
                  setDialogState(() => _speechRate = v);
                  _tts.setSpeechRate(v);
                },
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () async {
                await _tts.stop();
                await _tts.setLanguage('en-US');
                await _tts.setSpeechRate(_speechRate);
                await _tts.speak('Hello, welcome to vocabulary app');
              },
              child: const Text('Nghe thử'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Đóng'),
            ),
          ],
        ),
      ),
    );
  }

  void _openStatsDialog() {
    final learned = _vocabs.where((v) => v.isLearned).length;
    final bookmarked = _vocabs.where((v) => v.isBookmarked).length;
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Thống kê học tập'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Tổng số từ đang hiển thị: ${_vocabs.length}'),
            const SizedBox(height: 6),
            Text('Số từ đã thuộc: $learned'),
            const SizedBox(height: 6),
            Text('Số từ đã đánh dấu (Bookmark): $bookmarked'),
          ],
        ),
        actions: [
          FilledButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Đóng'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final bool isDesktop = MediaQuery.of(context).size.width >= 768;

    final pages = [
      HomeScreen(
        userName: widget.userName,
        avatarUrl: widget.avatarUrl,
        vocabs: _vocabs,
        isLoading: _isLoading,
        error: _error,
        selectedLevel: _selectedLevel,
        selectedCategory: _selectedCategory,
        onLevelChanged: (lv) {
          _selectedLevel = lv;
          _fetchData();
        },
        onCategoryChanged: (cat) {
          _selectedCategory = cat;
          _fetchData();
        },
        onSpeak: _speakWordAndMeaning,
        onToggleBookmark: (v) => setState(() => v.isBookmarked = !v.isBookmarked),
        onToggleLearned: (v) => setState(() => v.isLearned = !v.isLearned),
        onOpenStats: _openStatsDialog,
        onLogout: _logout,
      ),
      FlashcardScreen(
        vocabs: _vocabs,
        onDataChanged: () => setState(() {}),
      ),
    ];

    return Scaffold(
      body: Row(
        children: [
          if (isDesktop) _buildSidebar(),
          Expanded(child: pages[_selectedIndex]),
        ],
      ),
      bottomNavigationBar: isDesktop
          ? null
          : NavigationBar(
              selectedIndex: _selectedIndex,
              onDestinationSelected: (i) => setState(() => _selectedIndex = i),
              destinations: const [
                NavigationDestination(
                  icon: Icon(Icons.menu_book_outlined),
                  selectedIcon: Icon(Icons.menu_book),
                  label: 'Từ vựng',
                ),
                NavigationDestination(
                  icon: Icon(Icons.style_outlined),
                  selectedIcon: Icon(Icons.style),
                  label: 'Flashcard',
                ),
              ],
            ),
    );
  }

  Widget _buildSidebar() {
    return Container(
      width: 92,
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(right: BorderSide(color: Color(0xFFE5E9F2))),
      ),
      child: Column(
        children: [
          const SizedBox(height: 20),
          const Icon(Icons.auto_stories_rounded, color: Color(0xFF2F55D4), size: 36),
          const SizedBox(height: 36),
          _sidebarItem(0, Icons.menu_book_rounded, 'Từ vựng'),
          const SizedBox(height: 16),
          _sidebarItem(1, Icons.style_outlined, 'Flashcard'),
          const Spacer(),
          IconButton(
            tooltip: 'Cài đặt',
            onPressed: _openSettingsDialog,
            icon: const Icon(Icons.settings_outlined, color: Color(0xFF4B5563)),
          ),
          IconButton(
            tooltip: 'Đăng xuất',
            onPressed: _logout,
            icon: const Icon(Icons.logout_rounded, color: Color(0xFF4B5563)),
          ),
          const SizedBox(height: 20),
        ],
      ),
    );
  }

  Widget _sidebarItem(int index, IconData icon, String label) {
    final bool selected = _selectedIndex == index;
    return InkWell(
      onTap: () => setState(() => _selectedIndex = index),
      borderRadius: BorderRadius.circular(12),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 8),
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 8),
              decoration: BoxDecoration(
                color: selected ? const Color(0xFFE3E9FF) : Colors.transparent,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Icon(
                icon,
                color: selected ? const Color(0xFF2F55D4) : const Color(0xFF4B5563),
              ),
            ),
            const SizedBox(height: 6),
            Text(
              label,
              style: TextStyle(
                fontSize: 12,
                fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
                color: selected ? const Color(0xFF2F55D4) : const Color(0xFF4B5563),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class HomeScreen extends StatefulWidget {
  final String userName;
  final String? avatarUrl;
  final List<VocabModel> vocabs;
  final bool isLoading;
  final String? error;
  final String selectedLevel;
  final String selectedCategory;
  final ValueChanged<String> onLevelChanged;
  final ValueChanged<String> onCategoryChanged;
  final ValueChanged<VocabModel> onSpeak;
  final ValueChanged<VocabModel> onToggleBookmark;
  final ValueChanged<VocabModel> onToggleLearned;
  final VoidCallback onOpenStats;
  final VoidCallback onLogout;

  const HomeScreen({
    super.key,
    required this.userName,
    this.avatarUrl,
    required this.vocabs,
    required this.isLoading,
    this.error,
    required this.selectedLevel,
    required this.selectedCategory,
    required this.onLevelChanged,
    required this.onCategoryChanged,
    required this.onSpeak,
    required this.onToggleBookmark,
    required this.onToggleLearned,
    required this.onOpenStats,
    required this.onLogout,
  });

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  String _searchQuery = '';
  final _levels = const ['Tất cả', 'A1-A2', 'B1-B2', 'C1-C2'];
  final _categories = const ['Tất cả', 'Cơ bản', 'TOEIC', 'IELTS', 'Công nghệ', 'Giao tiếp'];

  @override
  Widget build(BuildContext context) {
    final bool isDesktop = MediaQuery.of(context).size.width >= 900;

    return Scaffold(
      backgroundColor: const Color(0xFFF6F8FC),
      body: Column(
        children: [
          _buildHeader(isDesktop),
          Expanded(
            child: SingleChildScrollView(
              padding: EdgeInsets.symmetric(horizontal: isDesktop ? 28 : 16, vertical: 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildSearchAndFilters(isDesktop),
                  const SizedBox(height: 24),
                  _buildVocabGrid(),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeader(bool isDesktop) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.symmetric(horizontal: isDesktop ? 28 : 16, vertical: 12),
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(bottom: BorderSide(color: Color(0xFFE5E9F2))),
      ),
      child: Row(
        children: [
          // Nhóm bên trái: Tiêu đề + Dropdown Level
          const Text(
            'Học Từ Vựng Tiếng Anh',
            overflow: TextOverflow.ellipsis,
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
          ),
          const SizedBox(width: 12),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
            decoration: BoxDecoration(
              color: const Color(0xFFEEF2FF),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: const Color(0xFFC7D2FE)),
            ),
            child: DropdownButtonHideUnderline(
              child: DropdownButton<String>(
                value: widget.selectedLevel,
                isDense: true,
                icon: const Icon(Icons.keyboard_arrow_down, size: 18, color: Color(0xFF3730A3)),
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: Color(0xFF3730A3),
                ),
                items: _levels
                    .map((lv) => DropdownMenuItem(value: lv, child: Text('Level: $lv')))
                    .toList(),
                onChanged: (v) {
                  if (v != null && v != widget.selectedLevel) {
                    widget.onLevelChanged(v);
                  }
                },
              ),
            ),
          ),

          // Đẩy toàn bộ cụm bên dưới sát về góc phải
          const Spacer(),

          // Nhóm bên phải: Avatar + Tên + Chuông thông báo
          if (isDesktop) ...[
            CircleAvatar(
              radius: 16,
              backgroundColor: const Color(0xFF2F55D4),
              backgroundImage: widget.avatarUrl != null ? NetworkImage(widget.avatarUrl!) : null,
              child: widget.avatarUrl == null
                  ? Text(
                      widget.userName.isNotEmpty ? widget.userName[0] : 'U',
                      style: const TextStyle(color: Colors.white, fontSize: 12),
                    )
                  : null,
            ),
            const SizedBox(width: 8),
            Text(
              widget.userName,
              style: const TextStyle(fontWeight: FontWeight.w500),
            ),
            const SizedBox(width: 8),
          ],
          IconButton(
            tooltip: 'Thống kê học tập',
            onPressed: widget.onOpenStats,
            icon: const Icon(Icons.notifications_none_rounded, color: Color(0xFF374151)),
          ),
          if (!isDesktop)
            IconButton(
              onPressed: widget.onLogout,
              icon: const Icon(Icons.logout_rounded),
            ),
        ],
      ),
    );
  }

  Widget _buildSearchAndFilters(bool isDesktop) {
    final search = Container(
      constraints: BoxConstraints(maxWidth: isDesktop ? 400 : double.infinity),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: const Color(0xFF2F55D4), width: 1.5),
      ),
      child: TextField(
        onChanged: (v) => setState(() => _searchQuery = v.toLowerCase()),
        decoration: const InputDecoration(
          hintText: 'Tìm kiếm từ vựng hoặc chủ đề...',
          prefixIcon: Icon(Icons.search),
          border: InputBorder.none,
          contentPadding: EdgeInsets.symmetric(vertical: 12),
        ),
      ),
    );

    final chips = SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: _categories.map((cat) {
          final selected = widget.selectedCategory == cat;
          return Padding(
            padding: const EdgeInsets.only(right: 8),
            child: ChoiceChip(
              label: Text(cat),
              selected: selected,
              selectedColor: const Color(0xFFE0E7FF),
              onSelected: (_) {
                if (widget.selectedCategory != cat) {
                  widget.onCategoryChanged(cat);
                }
              },
            ),
          );
        }).toList(),
      ),
    );

    return isDesktop
        ? Row(children: [Flexible(child: search), const SizedBox(width: 16), chips])
        : Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [search, const SizedBox(height: 12), chips],
          );
  }

  Widget _buildVocabGrid() {
    if (widget.isLoading) {
      return const Padding(
        padding: EdgeInsets.only(top: 60),
        child: Center(child: CircularProgressIndicator()),
      );
    }
    if (widget.error != null) {
      return Center(child: Text('Lỗi: ${widget.error}'));
    }

    final items = widget.vocabs.where((v) {
      return v.word.toLowerCase().contains(_searchQuery) ||
          v.meaning.toLowerCase().contains(_searchQuery) ||
          v.tags.any((t) => t.toLowerCase().contains(_searchQuery));
    }).toList();

    if (items.isEmpty) {
      return const Padding(
        padding: EdgeInsets.only(top: 60),
        child: Center(child: Text('Không có từ vựng phù hợp cho Level / Chủ đề này.')),
      );
    }

    return LayoutBuilder(
      builder: (context, constraints) {
        final cols = constraints.maxWidth >= 1100 ? 3 : (constraints.maxWidth >= 700 ? 2 : 1);
        return GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: cols,
            crossAxisSpacing: 16,
            mainAxisSpacing: 16,
            mainAxisExtent: 270,
          ),
          itemCount: items.length,
          itemBuilder: (_, i) => _buildVocabCard(items[i]),
        );
      },
    );
  }

  Widget _buildVocabCard(VocabModel v) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFDCE2EE)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  v.word,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontSize: 19, fontWeight: FontWeight.bold),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: const Color(0xFFEEF2FF),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  v.level,
                  style: const TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFF3730A3),
                  ),
                ),
              ),
            ],
          ),
          Text(
            '${v.phonetic} ${v.partOfSpeech}',
            style: const TextStyle(fontSize: 12, color: Color(0xFF4B5563)),
          ),
          const SizedBox(height: 8),
          Text(
            v.meaning,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: Color(0xFF1E3A8A),
            ),
          ),
          const SizedBox(height: 4),
          Text(
            v.example,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(fontSize: 12.5, color: Color(0xFF374151)),
          ),
          Text(
            v.viExample,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontSize: 12,
              fontStyle: FontStyle.italic,
              color: Color(0xFF6B7280),
            ),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: v.tags.take(3).map((tag) {
              return Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: const Color(0xFFD1D5DB)),
                ),
                child: Text('#$tag', style: const TextStyle(fontSize: 11, color: Color(0xFF374151))),
              );
            }).toList(),
          ),
          const Spacer(),
          Row(
            children: [
              _smallIconBtn(
                icon: Icons.volume_up_outlined,
                onTap: () => widget.onSpeak(v),
              ),
              const SizedBox(width: 8),
              _smallIconBtn(
                icon: v.isBookmarked ? Icons.bookmark : Icons.bookmark_border,
                color: v.isBookmarked ? const Color(0xFF2F55D4) : const Color(0xFF374151),
                onTap: () => widget.onToggleBookmark(v),
              ),
              const Spacer(),
              TextButton(
                onPressed: () => widget.onToggleLearned(v),
                child: Text(
                  v.isLearned ? 'Đã thuộc' : 'Đang học',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                    color: v.isLearned ? const Color(0xFF15803D) : const Color(0xFF4B5563),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _smallIconBtn({
    required IconData icon,
    required VoidCallback onTap,
    Color color = const Color(0xFF374151),
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: Container(
        width: 34,
        height: 34,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: const Color(0xFFD1D5DB)),
        ),
        child: Icon(icon, size: 18, color: color),
      ),
    );
  }
}