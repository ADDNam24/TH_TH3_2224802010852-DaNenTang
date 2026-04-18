import 'package:flutter/material.dart';
import '../models/weather_model.dart';
import '../services/weather_service.dart';
import 'detail_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});
  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final WeatherService _service = WeatherService();
  final TextEditingController _controller = TextEditingController();
  final FocusNode _focusNode = FocusNode();

  List<WeatherModel> _featured = [];
  List<String> _suggestions = [];
  WeatherModel? _searchResult;
  bool _isLoading = true;
  bool _isSearching = false;
  bool _showSuggestions = false;
  bool _searchError = false;

  // Danh sách gợi ý tĩnh
  final List<String> _allCities = [
    'Hà Nội',
    'Hồ Chí Minh',
    'Hải Phòng',
    'Cần Thơ',
    'Đà Nẵng',
    'Huế',
    'Nha Trang',
    'Vũng Tàu',
    'Đà Lạt',
    'Buôn Ma Thuột',
    'Tokyo',
    'Paris',
    'London',
    'New York',
    'Singapore',
    'Bangkok',
  ];

  @override
  void initState() {
    super.initState();
    _loadFeatured();
    // _focusNode.addListener(() {
    //   setState(() {
    //     _showSuggestions = _focusNode.hasFocus && _suggestions.isNotEmpty;
    //   });
    // });
  }

  Future<void> _loadFeatured() async {
    final data = await _service.getFeaturedCities();
    setState(() {
      _featured = data;
      _isLoading = false;
    });
  }

  // Hàm chuyển đổi tiếng Việt có dấu thành không dấu
  String removeDiacritics(String str) {
    const withDia =
        'àáạảãâầấậẩẫăằắặẳẵèéẹẻẽêềếệểễìíịỉĩòóọỏõôồốộổỗơờớợởỡùúụủũưừứựửữỳýỵỷỹđ';
    const withoutDia =
        'aaaaaaaaaaaaaaaaaeeeeeeeeeeeiiiiiooooooooooooooooouuuuuuuuuuuyyyyyd';
    String result = str;
    for (int i = 0; i < withDia.length; i++) {
      result = result.replaceAll(withDia[i], withoutDia[i]);
      result = result.replaceAll(
        withDia[i].toUpperCase(),
        withoutDia[i].toUpperCase(),
      );
    }
    return result;
  }

  void _onChanged(String value) {
    if (value.isEmpty) {
      setState(() {
        _suggestions = [];
        _showSuggestions = false;
        _searchResult = null;
        _searchError = false;
      });
      return;
    }

    // Ép chữ gõ vào thành không dấu và chữ thường
    final q = removeDiacritics(value.toLowerCase());

    setState(() {
      _suggestions = _allCities
          .where((c) {
            // Ép tên thành phố trong danh sách thành không dấu để so sánh
            final cityNoDia = removeDiacritics(c.toLowerCase());
            return cityNoDia.contains(q);
          })
          .take(5)
          .toList();

      _showSuggestions = _suggestions.isNotEmpty;
      _searchResult = null;
      _searchError = false;
    });
  }

  Future<void> _search(String city) async {
    FocusScope.of(context).unfocus();
    _controller.text = city;
    setState(() {
      _showSuggestions = false;
      _isSearching = true;
      _searchError = false;
      _searchResult = null;
    });
    final result = await _service.getWeatherByCity(city);
    setState(() {
      _isSearching = false;
      if (result != null)
        _searchResult = result;
      else
        _searchError = true;
    });
  }

  void _clear() {
    _controller.clear();
    setState(() {
      _searchResult = null;
      _suggestions = [];
      _showSuggestions = false;
      _searchError = false;
    });
  }

  Color _dotColor(String main) {
    switch (main.toLowerCase()) {
      case 'clear':
        return const Color(0xFFFF7043);
      case 'clouds':
        return const Color(0xFFBDBDBD);
      case 'rain':
      case 'drizzle':
        return const Color(0xFF42A5F5);
      case 'thunderstorm':
        return const Color(0xFFFFCA28);
      case 'snow':
        return Colors.lightBlueAccent;
      default:
        return const Color(0xFFFF7043);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF2F2F7),
      body: SafeArea(
        child: GestureDetector(
          onTap: () {
            FocusScope.of(context).unfocus();
            setState(() => _showSuggestions = false);
          },
          child: Stack(
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // ── Tiêu đề ──
                  const Padding(
                    padding: EdgeInsets.fromLTRB(16, 16, 16, 12),
                    child: Center(
                      child: Text(
                        'MSSV - Dự báo thời tiết',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                  // ── Thanh tìm kiếm ──
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: Row(
                      children: [
                        Expanded(
                          child: Container(
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(12),
                              boxShadow: [
                                BoxShadow(color: Colors.black12, blurRadius: 6),
                              ],
                            ),
                            child: TextField(
                              controller: _controller,
                              focusNode: _focusNode,
                              onChanged: _onChanged,
                              onSubmitted: _search,
                              decoration: InputDecoration(
                                hintText: 'Nhập tên thành phố (vd: Hà Nội)...',
                                hintStyle: const TextStyle(
                                  color: Color(0xFFAEAEB2),
                                  fontSize: 14,
                                ),
                                border: InputBorder.none,
                                contentPadding: const EdgeInsets.symmetric(
                                  horizontal: 16,
                                  vertical: 14,
                                ),
                                suffixIcon: _controller.text.isNotEmpty
                                    ? IconButton(
                                        icon: const Icon(
                                          Icons.close,
                                          color: Color(0xFFAEAEB2),
                                        ),
                                        onPressed: _clear,
                                      )
                                    : null,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),
                        GestureDetector(
                          onTap: () => _search(_controller.text),
                          child: Container(
                            width: 48,
                            height: 48,
                            decoration: BoxDecoration(
                              color: const Color(0xFF007AFF),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: const Icon(
                              Icons.search,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  // ── Nội dung chính ──
                  Expanded(child: _buildBody()),
                ],
              ),
              // ── Dropdown gợi ý ──
              if (_showSuggestions)
                Positioned(
                  top: 104,
                  left: 16,
                  right: 74,
                  child: Material(
                    elevation: 8,
                    borderRadius: BorderRadius.circular(12),
                    child: Column(
                      children: _suggestions
                          .map(
                            (s) => InkWell(
                              onTap: () => _search(s),
                              child: Container(
                                width: double.infinity,
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 16,
                                  vertical: 14,
                                ),
                                decoration: BoxDecoration(
                                  border: Border(
                                    bottom: s != _suggestions.last
                                        ? const BorderSide(
                                            color: Color(0xFFF2F2F7),
                                          )
                                        : BorderSide.none,
                                  ),
                                ),
                                child: Text(
                                  s,
                                  style: const TextStyle(fontSize: 15),
                                ),
                              ),
                            ),
                          )
                          .toList(),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildBody() {
    if (_isSearching) return const Center(child: CircularProgressIndicator());
    if (_searchError)
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.cloud_off, size: 64, color: Color(0xFFAEAEB2)),
            const SizedBox(height: 12),
            const Text(
              'Không tìm thấy thành phố',
              style: TextStyle(color: Color(0xFF8E8E93)),
            ),
            TextButton(onPressed: _clear, child: const Text('Thử lại')),
          ],
        ),
      );
    if (_searchResult != null) return _buildSearchResult(_searchResult!);
    return _buildFeatured();
  }

  Widget _buildFeatured() {
    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Thành phố nổi bật',
            style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 12),
          if (_isLoading)
            const Center(
              child: Padding(
                padding: EdgeInsets.only(top: 40),
                child: CircularProgressIndicator(),
              ),
            )
          else
            ..._featured.map(
              (w) => _CityCard(
                weather: w,
                dotColor: _dotColor(w.weatherMain),
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => DetailScreen(weather: w)),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildSearchResult(WeatherModel w) {
    return SingleChildScrollView(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const SizedBox(height: 40),
          Text(
            w.cityName,
            style: const TextStyle(fontSize: 28, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 24),
          Container(
            width: 100,
            height: 100,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: _dotColor(w.weatherMain),
              boxShadow: [
                BoxShadow(
                  color: _dotColor(w.weatherMain).withOpacity(0.4),
                  blurRadius: 20,
                  spreadRadius: 4,
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          Text(
            '${w.temperature.toStringAsFixed(1)}°C',
            style: const TextStyle(fontSize: 52, fontWeight: FontWeight.w300),
          ),
          Text(
            w.description.toUpperCase(),
            style: const TextStyle(
              fontSize: 14,
              letterSpacing: 2,
              color: Color(0xFF8E8E93),
            ),
          ),
          const SizedBox(height: 32),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: ElevatedButton(
              onPressed: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => DetailScreen(weather: w)),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF007AFF),
                minimumSize: const Size(double.infinity, 50),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
              child: const Text(
                'Xem chi tiết',
                style: TextStyle(fontSize: 16, color: Colors.white),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ── Widget card thành phố ──
class _CityCard extends StatelessWidget {
  final WeatherModel weather;
  final Color dotColor;
  final VoidCallback onTap;
  const _CityCard({
    required this.weather,
    required this.dotColor,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 8),
          ],
        ),
        child: Row(
          children: [
            Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: dotColor,
                boxShadow: [
                  BoxShadow(color: dotColor.withOpacity(0.4), blurRadius: 8),
                ],
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    weather.cityName,
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  Text(
                    weather.description,
                    style: const TextStyle(
                      fontSize: 13,
                      color: Color(0xFF8E8E93),
                    ),
                  ),
                ],
              ),
            ),
            Text(
              '${weather.temperature.toStringAsFixed(1)}°C',
              style: const TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.w500,
                color: Color(0xFF007AFF),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
