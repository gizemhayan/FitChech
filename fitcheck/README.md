# FitCheck - Dijital Gardırop & Kombin Asistanı

FitCheck, kişisel gardırobunuzu dijital ortamda yönetmenizi ve günlük kombinler oluşturmanıza yardımcı olan bir Flutter uygulamasıdır.

## 🎯 Proje Özellikleri

- **Kıyafet Yönetimi**: Tüm kıyafetlerinizi fotoğraflar ve detaylarla ekleyin
- **Kombin Asistanı**: Uyumlu kombinler önerisi alın
- **Giyim Takibi**: Son giyilme tarihini ve temizlik durumunu takip edin
- **Kategorilendirme**: Kıyafetleri türü, rengi, markası ve kullanım amacına göre düzenleyin
- **Favoriler**: En sevdiğiniz kıyafetleri işaretleyin

## 📁 Proje Yapısı (Clean Architecture)

```
lib/
├── core/
│   ├── constants/        # Sabitler
│   ├── error/           # Hata yönetimi
│   ├── extensions/      # Dart extensions
│   └── utils/           # Yardımcı fonksiyonlar
├── data/
│   ├── datasources/     # Local & Remote data sources
│   ├── models/          # Data modelleri (JSON serializable)
│   └── repositories/    # Repository implementasyonları
├── domain/
│   ├── entities/        # İş mantığı objeleri
│   ├── repositories/    # Repository abstractions
│   └── usecases/        # İş kuralları
└── presentation/
    ├── pages/           # Ekranlar
    ├── widgets/         # Tekrar kullanılabilir widgets
    └── providers/       # State management
```

## 📦 Kullanılan Paketler

| Paket | Amaç |
|-------|------|
| **provider** | State management |
| **image_picker** | Galeriden fotoğraf seçme |
| **cached_network_image** | Ağdan resim indirme ve cache'leme |
| **http** | HTTP istekleri |
| **dio** | Gelişmiş HTTP istemcisi |
| **sqflite** | Yerel SQLite veritabanı |
| **json_serializable** | JSON serileştirmesi |
| **build_runner** | Code generation |
| **get_it** | Dependency injection |
| **dartz** | Fonksiyonel programlama (Either/Result) |
| **equatable** | Nesne karşılaştırması |
| **intl** | Tarih ve saat formatlaması |
| **uuid** | Unique ID oluşturma |

## 🚀 Başlarken

### 1. Paketleri Yükle
```bash
flutter pub get
```

### 2. Code Generation (JSON serialization)
```bash
flutter pub run build_runner build
```

Veya watch modunda:
```bash
flutter pub run build_runner watch
```

### 3. Uygulamayı Çalıştır
```bash
flutter run
```

## 📝 ClothingItem Modeli

### Domain Entity
```dart
ClothingItem {
  id: String
  name: String
  type: ClothingType (shirt, pants, dress, jacket, shoes, etc.)
  imagePath: String?
  color: String?
  brand: String?
  size: String?
  occasion: ClothingOccasion (casual, formal, work, party, etc.)
  cleaningStatus: CleaningStatus (clean, needsCleaning, inLaundry, justCleaned)
  lastWornDate: DateTime
  dateAdded: DateTime
  isFavorite: bool
  tags: List<String>?
}
```

### Enum Değerleri

**ClothingType**: shirt, pants, dress, jacket, shoes, sweater, skirt, shorts, coat, blazer, tshirt, undergarment, accessory, other

**ClothingOccasion**: casual, formal, sports, work, party, outdoor, sleep, home, beach, other

**CleaningStatus**: clean, needsCleaning, inLaundry, justCleaned

## 🔧 Yapılandırma Adımları

1. **Veritabanı Oluşturun**: `lib/data/datasources/clothing_local_datasource.dart`
2. **Repository Implement Edin**: `lib/data/repositories/clothing_repository_impl.dart`
3. **Use Cases Yazın**: `lib/domain/usecases/`
4. **Providers Oluşturun**: `lib/presentation/providers/`
5. **UI Pages Tasarlayın**: `lib/presentation/pages/`

## 🎨 Sonraki Adımlar

- [ ] Kıyafet ekleme sayfası
- [ ] Kıyafet listesi görüntüleme
- [ ] Kombin önerileri algoritması
- [ ] Ayarlar sayfası
- [ ] Çoklu dil desteği
- [ ] Dark mode desteği

---

**Happy Coding! 👕👖👗**
