import 'package:flutter/material.dart';
import '../services/api_service.dart';
import '../widgets/food_card.dart';
import '../models/food.dart';
import 'food_detail_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final TextEditingController _searchController = TextEditingController();
  final String _defaultImage = 'https://via.placeholder.com/150';

  List<Food> _foods = [];
  bool _isLoading = true;
  String? _errorMessage;
  String _searchKeyword = '';

  @override
  void initState() {
    super.initState();
    _loadFoods();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _loadFoods() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final foods = await ApiService.fetchFoods();
      setState(() {
        _foods = foods;
        _isLoading = false;
      });
    } catch (_) {
      setState(() {
        _errorMessage = 'Lỗi kết nối mạng';
        _isLoading = false;
      });
    }
  }

  void _addFood({
    required String name,
    required String category,
    required String area,
    required String image,
  }) {
    final newFood = Food(
      id: 'local_${DateTime.now().microsecondsSinceEpoch}',
      name: name,
      category: category.isEmpty ? 'Khac' : category,
      area: area.isEmpty ? 'Tu them' : area,
      image: image.isEmpty ? _defaultImage : image,
    );

    setState(() {
      _foods.insert(0, newFood);
    });
  }

  void _deleteFood(String id) {
    setState(() {
      _foods.removeWhere((food) => food.id == id);
    });
  }

  void _openFoodDetail(Food food) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => FoodDetailScreen(food: food),
      ),
    );
  }

  List<Food> get _filteredFoods {
    if (_searchKeyword.trim().isEmpty) {
      return _foods;
    }

    final keyword = _searchKeyword.toLowerCase();
    return _foods.where((food) {
      return food.name.toLowerCase().contains(keyword) ||
          food.category.toLowerCase().contains(keyword) ||
          food.area.toLowerCase().contains(keyword);
    }).toList();
  }

  Future<void> _showAddFoodDialog() async {
    final nameController = TextEditingController();
    final categoryController = TextEditingController();
    final areaController = TextEditingController();
    final imageController = TextEditingController();

    await showDialog<void>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Them mon an'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: nameController,
                  decoration: const InputDecoration(labelText: 'Ten mon *'),
                ),
                TextField(
                  controller: categoryController,
                  decoration: const InputDecoration(labelText: 'Loai mon'),
                ),
                TextField(
                  controller: areaController,
                  decoration: const InputDecoration(labelText: 'Khu vuc'),
                ),
                TextField(
                  controller: imageController,
                  decoration: const InputDecoration(labelText: 'URL hinh anh'),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(context);
              },
              child: const Text('Huy'),
            ),
            ElevatedButton(
              onPressed: () {
                final name = nameController.text.trim();
                if (name.isEmpty) {
                  return;
                }

                _addFood(
                  name: name,
                  category: categoryController.text.trim(),
                  area: areaController.text.trim(),
                  image: imageController.text.trim(),
                );

                Navigator.pop(context);
              },
              child: const Text('Them'),
            ),
          ],
        );
      },
    );

    nameController.dispose();
    categoryController.dispose();
    areaController.dispose();
    imageController.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("TH3 - Trinh Thi Van - 2351160564")),
      floatingActionButton: FloatingActionButton(
        onPressed: _showAddFoodDialog,
        child: const Icon(Icons.add),
      ),
      body: _buildBody(),
    );
  }

  Widget _buildBody() {
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (_errorMessage != null) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(_errorMessage!),
            const SizedBox(height: 10),
            ElevatedButton(onPressed: _loadFoods, child: const Text('Thu lai')),
          ],
        ),
      );
    }

    final foods = _filteredFoods;

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(12),
          child: TextField(
            controller: _searchController,
            decoration: const InputDecoration(
              hintText: 'Tim kiem theo ten, loai, khu vuc...',
              prefixIcon: Icon(Icons.search),
              border: OutlineInputBorder(),
            ),
            onChanged: (value) {
              setState(() {
                _searchKeyword = value;
              });
            },
          ),
        ),
        Expanded(
          child: foods.isEmpty
              ? const Center(child: Text('Khong co du lieu phu hop'))
              : ListView.builder(
                  itemCount: foods.length,
                  itemBuilder: (context, index) {
                    final food = foods[index];
                    return FoodCard(
                      food: food,
                      onDelete: () => _deleteFood(food.id),
                      onTap: () => _openFoodDetail(food),
                    );
                  },
                ),
        ),
      ],
    );
  }
}
