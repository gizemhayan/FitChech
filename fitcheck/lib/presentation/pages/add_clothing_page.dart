import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fitcheck/domain/entities/clothing_item.dart';
import 'package:fitcheck/presentation/providers/clothing_provider.dart';
import 'package:uuid/uuid.dart';

class AddClothingPage extends ConsumerStatefulWidget {
  final ClothingOccasion? initialOccasion;
  
  const AddClothingPage({super.key, this.initialOccasion});

  static const String routeName = '/add-clothing';

  @override
  ConsumerState<AddClothingPage> createState() => _AddClothingPageState();
}

class _AddClothingPageState extends ConsumerState<AddClothingPage> {
  final _formKey = GlobalKey<FormState>();
  late String _name;
  late ClothingType _selectedType;
  late ClothingOccasion _selectedOccasion;
  String? _color;
  String? _brand;

  @override
  void initState() {
    super.initState();
    _selectedType = ClothingType.tshirt;
    _selectedOccasion = widget.initialOccasion ?? ClothingOccasion.casual;
  }

  @override
  Widget build(BuildContext context) {
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Kıyafet Ekle'),
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Kıyafet Adı
              TextFormField(
                decoration: InputDecoration(
                  labelText: 'Kıyafet Adı',
                  hintText: 'Örn: Mavi Tişört',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  prefixIcon: const Icon(Icons.checkroom),
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Lütfen kıyafet adını girin';
                  }
                  return null;
                },
                onSaved: (value) => _name = value ?? '',
              ),
              const SizedBox(height: 20),

              // Kıyafet Tipi
              Text(
                'Kıyafet Tipi',
                style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
              ),
              const SizedBox(height: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                decoration: BoxDecoration(
                  border: Border.all(color: Colors.grey),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: DropdownButton<ClothingType>(
                  value: _selectedType,
                  isExpanded: true,
                  underline: const SizedBox(),
                  items: ClothingType.values.map((type) {
                    return DropdownMenuItem(
                      value: type,
                      child: Text(_getClothingTypeLabel(type)),
                    );
                  }).toList(),
                  onChanged: (value) {
                    if (value != null) {
                      setState(() => _selectedType = value);
                    }
                  },
                ),
              ),
              const SizedBox(height: 20),

              // Uygun Durum
              Text(
                'En Uygun Durum',
                style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
              ),
              const SizedBox(height: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                decoration: BoxDecoration(
                  border: Border.all(color: Colors.grey),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: DropdownButton<ClothingOccasion>(
                  value: _selectedOccasion,
                  isExpanded: true,
                  underline: const SizedBox(),
                  items: ClothingOccasion.values.map((occasion) {
                    return DropdownMenuItem(
                      value: occasion,
                      child: Text(_getOccasionLabel(occasion)),
                    );
                  }).toList(),
                  onChanged: (value) {
                    if (value != null) {
                      setState(() => _selectedOccasion = value);
                    }
                  },
                ),
              ),
              const SizedBox(height: 20),

              // Renk
              TextFormField(
                decoration: InputDecoration(
                  labelText: 'Renk',
                  hintText: 'Örn: Mavi',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  prefixIcon: const Icon(Icons.palette),
                ),
                onSaved: (value) => _color = value,
              ),
              const SizedBox(height: 20),

              // Marka
              TextFormField(
                decoration: InputDecoration(
                  labelText: 'Marka (Opsiyonel)',
                  hintText: 'Örn: Nike',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  prefixIcon: const Icon(Icons.tag),
                ),
                onSaved: (value) => _brand = value,
              ),
              const SizedBox(height: 40),

              // Kaydet Butonu
              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton.icon(
                  onPressed: () {
                    if (_formKey.currentState!.validate()) {
                      _formKey.currentState!.save();
                      
                      // Yeni kıyafet oluştur
                      final newItem = ClothingItem(
                        id: const Uuid().v4(),
                        name: _name,
                        type: _selectedType,
                        occasion: _selectedOccasion,
                        color: _color,
                        brand: _brand,
                        cleaningStatus: CleaningStatus.clean,
                        lastWornDate: DateTime.now().subtract(const Duration(days: 30)),
                        dateAdded: DateTime.now(),
                        isFavorite: false,
                      );
                      
                      // Provider'a ekle
                      ref.read(clothingProvider.notifier).addClothingItem(newItem);
                      
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text('$_name dolapınıza eklendi! ✓'),
                          backgroundColor: Colors.green,
                          behavior: SnackBarBehavior.floating,
                        ),
                      );
                      Future.delayed(const Duration(seconds: 1), () {
                        Navigator.pop(context);
                      });
                    }
                  },
                  icon: const Icon(Icons.check_circle),
                  label: const Text(
                    'Ekle',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.blue,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  String _getClothingTypeLabel(ClothingType type) {
    switch (type) {
      case ClothingType.shirt:
        return '👔 Gömlek';
      case ClothingType.pants:
        return '👖 Pantolon';
      case ClothingType.dress:
        return '👗 Elbise';
      case ClothingType.jacket:
        return '🧥 Ceket';
      case ClothingType.shoes:
        return '👞 Ayakkabı';
      case ClothingType.sweater:
        return '🧶 Kazak';
      case ClothingType.skirt:
        return '👘 Etek';
      case ClothingType.shorts:
        return '⚽ Şort';
      case ClothingType.coat:
        return '🧥 Palto';
      case ClothingType.blazer:
        return '🎩 Blazer';
      case ClothingType.tshirt:
        return '👕 T-Shirt';
      case ClothingType.undergarment:
        return '🧦 İç Giyim';
      case ClothingType.accessory:
        return '⌚ Aksesuar';
      case ClothingType.other:
        return '❓ Diğer';
    }
  }

  String _getOccasionLabel(ClothingOccasion occasion) {
    switch (occasion) {
      case ClothingOccasion.casual:
        return '👕 Rahat Tarz';
      case ClothingOccasion.formal:
        return '🎩 Resmi';
      case ClothingOccasion.sports:
        return '⚽ Spor';
      case ClothingOccasion.work:
        return '💼 İş Kıyafeti';
      case ClothingOccasion.party:
        return '🎉 Parti';
      case ClothingOccasion.date:
        return '💝 Randevu';
      case ClothingOccasion.nightOut:
        return '🌃 Gece Çıkışı';
      case ClothingOccasion.outdoor:
        return '🏕️ Dış Mekan';
      case ClothingOccasion.sleep:
        return '🛌 Uyku Kıyafeti';
      case ClothingOccasion.home:
        return '🏠 Ev Kıyafeti';
      case ClothingOccasion.beach:
        return '🏖️ Plaj';
      case ClothingOccasion.other:
        return '❓ Diğer';
    }
  }
}
