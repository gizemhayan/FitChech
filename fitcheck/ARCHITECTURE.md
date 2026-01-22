# FitCheck - Temel Servisleri Dokümantasyonu

Bu dokümantasyon, FitCheck uygulamasının 4 temel servisinin nasıl çalıştığını açıklar.

---

## 1. 🧺 Laundry Logic (Çamaşır Sistemi)

### Amaç
Kullanıcı bir kıyafet giydiğinde, otomatik olarak **2 gün boyunca** çamaşırda (`inLaundry`) olarak işaretlenir ve bu sürede kombin önerilerinden hariç tutulur.

### Dosyalar
- **Entity**: `lib/domain/entities/laundry_status.dart`
- **Service**: `lib/data/services/laundry_service.dart`

### Temel Fonksiyonlar

#### 1. `markAsWorn(ClothingItem item)`
```dart
// Kıyafet giyildiğini işaretle
final wornClothing = laundryService.markAsWorn(myShirt);
// Sonuç: cleaningStatus = CleaningStatus.inLaundry
```

#### 2. `checkLaundryStatus(ClothingItem item)`
```dart
// Kıyafetin mevcut çamaşır durumunu kontrol et
final status = laundryService.checkLaundryStatus(myShirt);
print(status.daysInLaundry); // Kaç gün çamaşırda?
print(status.shouldReturnToClean); // 2 gün geçti mi?
```

#### 3. `updateAutoLaundryStatus(List<ClothingItem> wardrobe)`
```dart
// 2 günü geçmiş inLaundry kıyafetleri otomatik clean yap
final updatedWardrobe = laundryService.updateAutoLaundryStatus(myWardrobe);
```

#### 4. `canBeRecommended(ClothingItem item)`
```dart
// Bu kıyafet kombin önerilerinde kullanılabilir mi?
if (laundryService.canBeRecommended(myShirt)) {
  // Kombinlerde önerilecek
}
```

#### 5. `getLaundryStatusMessage(ClothingItem item)`
```dart
// İnsan dostu mesaj al
final message = laundryService.getLaundryStatusMessage(myShirt);
// Örnek: "Çamaşırda (1 gün kaldı) ⏳"
```

### Durum Akışı
```
Temiz (clean)
    ↓ (Giyildi)
Çamaşırda (inLaundry) ← 2 gün boyunca
    ↓ (2 gün sonra otomatik)
Tekrar Temiz (clean)
    ↓ veya
Temizleme Gerekli (needsCleaning)
```

---

## 2. 🎯 Kombin Algoritması (Outfit Suggestion)

### Amaç
Kullanıcının seçtiği kategoriye (Okul, Date, Günlük vb.) göre, dolabındaki **temiz** kıyafetlerden rastgele ama uyumlu kombinler önerir.

### Dosyalar
- **Entity**: `lib/domain/entities/outfit.dart`
- **Service**: `lib/data/services/outfit_suggestion_service.dart`
- **Model**: `lib/data/models/outfit_model.dart`

### Temel Fonksiyonlar

#### 1. `suggestOutfit()`
```dart
final outfit = outfitService.suggestOutfit(
  wardrobe: myWardrobe,
  occasion: OutfitOccasion.date,
  preferredColor: 'black',
);

if (outfit != null) {
  print('${outfit.name} - Uyum Puanı: ${outfit.compatibilityScore}');
  for (var item in outfit.items) {
    print('- ${item.name} (${item.type.name})');
  }
}
```

#### 2. `suggestMultipleOutfits()`
```dart
// Belirtilen kategoriye göre 3 farklı kombin önerisi al
final outfits = outfitService.suggestMultipleOutfits(
  wardrobe: myWardrobe,
  occasion: OutfitOccasion.work,
  suggestionCount: 3,
);

// Uyum puanına göre otomatik sıralanmıştır
for (var outfit in outfits) {
  print('${outfit.name} - Score: ${outfit.compatibilityScore}');
}
```

### Desteklenen Kategoriler
```dart
enum OutfitOccasion {
  casual,      // Rahat giyim
  work,        // İş kıyafeti
  school,      // Okul
  date,        // Buluşma
  party,       // Parti
  outdoor,     // Dış mekan
  sport,       // Spor
  formal,      // Resmi tarz
  weekend,     // Hafta sonu
  other,       // Diğer
}
```

### Uyum Puanı Hesaplaması
Algoritma aşağıdaki faktörleri dikkate alır:
- **Kategoriye Uyum**: Kıyafetlerin kategori tarafından işaretlenmesi
- **Çeşitlilik**: Farklı tipte kıyafet kombinasyonu (üst, alt, ayakkabı vb.)
- **Aksesuarlar**: Formal/Date/Party için otomatik aksesuvar ekleme

**Skor Aralığı**: 0-100 (yüksek skor = daha uyumlu kombin)

---

## 3. 🖼️ Background Removal Service

### Amaç
Kullanıcının çektiği kıyafet fotoğraflarının arka planını kaldırmak için **remove.bg** veya benzer API'lere istek gönderir. Şu an iskelet halinde, API anahtarı daha sonra environment'dan yüklenecek.

### Dosyalar
- **Service**: `lib/data/services/background_removal_service.dart`

### API Desteği
```
remove.bg (Varsayılan)
clipdrop
bgremover
```

### Temel Fonksiyonlar

#### 1. `removeBackgroundFromFile()`
```dart
final service = BackgroundRemovalService(
  apiKey: 'YOUR_REMOVE_BG_API_KEY',
);

final result = await service.removeBackgroundFromFile(
  '/path/to/shirt.jpg',
  apiType: BackgroundRemovalService.removeImageBg,
);

if (result.success) {
  print('İşlenen resim: ${result.processedImageUrl}');
} else {
  print('Hata: ${result.errorMessage}');
}
```

#### 2. `removeBackgroundFromUrl()`
```dart
final result = await service.removeBackgroundFromUrl(
  'https://example.com/shirt.jpg',
);
```

#### 3. `healthCheck()`
```dart
// API'nin kullanılabilir olup olmadığını kontrol et
bool isAvailable = await service.healthCheck();
```

#### 4. `getRemainingApiCredits()`
```dart
// Kalan API kullanım hakkını kontrol et
int? credits = await service.getRemainingApiCredits();
```

### API Anahtarını Ayarlama
```dart
// Başlatma sırasında
final service = BackgroundRemovalService(
  apiKey: 'sk_xxxxxxxxxxxxx',
  baseUrl: 'https://api.remove.bg/v1.0',
);

// Veya sonradan
service.setApiKey('sk_new_key');
service.setBaseUrl('https://api.new-service.com');
```

### Response Modeli
```dart
class BackgroundRemovalResponse {
  final String processedImageUrl;      // İşlenen görsel
  final String originalImageUrl;        // Orijinal görsel
  final bool success;                   // Başarılı mı?
  final String? errorMessage;           // Hata mesajı
  final DateTime processedDate;         // İşlem tarihi
}
```

---

## 4. 👥 Social Wardrobe (Sosyal Dolap)

### Amaç
Arkadaşların dolaplarına erişim, kombinlerini görüntüleme, ödünç alma ve öneriler almak için veri yapısını sağlar.

### Dosyalar
- **Entity**: `lib/domain/entities/friend_wardrobe.dart`
- **Service**: `lib/data/services/social_wardrobe_service.dart`
- **Model**: `lib/data/models/friend_wardrobe_model.dart`

### Temel Fonksiyonlar

#### 1. `addFriendWardrobe()`
```dart
final friendWardrobe = FriendWardrobe(
  userId: 'user123',
  username: 'aylin_fashion',
  profileImageUrl: 'https://...',
  addedDate: DateTime.now(),
  isPublic: true,
  bio: 'Fashion & Style Enthusiast',
);

service.addFriendWardrobe(friendWardrobe);
```

#### 2. `hasAccessToWardrobe()`
```dart
// Arkadaşın dolapına erişim izni var mı?
bool canAccess = service.hasAccessToWardrobe(
  friendUserId,
  currentUserId,
);

if (canAccess) {
  // Kombinleri göster
}
```

#### 3. `getPublicFriendWardrobes()`
```dart
// Herkese açık arkadaş dolaplarını listele
final publicWardrobes = service.getPublicFriendWardrobes();
```

#### 4. `borrowClothingItem()`
```dart
// Arkadaştan kıyafet ödünç al
service.borrowClothingItem(
  fromUserId: 'aylin123',
  clothingItemId: 'shirt_456',
  currentUserId: 'myCurrent UserId',
);
```

#### 5. `suggestOutfitToFriend()`
```dart
// Arkadaşa bir kombini öner
service.suggestOutfitToFriend(
  toUserId: 'best_friend',
  outfitId: 'outfit_789',
  fromUserId: 'myUserId',
  message: 'Bu kombin sana harika gözükecek!',
);
```

#### 6. `searchWardrobes()`
```dart
// Dolapları arama
final results = service.searchWardrobes('fashion');
```

#### 7. `getMostVisitedWardrobes()`
```dart
// En sık ziyaret edilen dolaplar
final popular = service.getMostVisitedWardrobes(limit: 5);
```

#### 8. `getAccessLogs()`
```dart
// Belirtilen arkadaşın dolapına ne zaman erişildi?
final logs = service.getAccessLogs('friend_id');

for (var log in logs) {
  print('${log.action} - ${log.accessedDate}');
}
```

### İzin Yönetimi
```dart
// Erişim izni ver
service.grantWardrobeAccess('friend_id');

// Erişim izni kaldır
service.revokeWardrobeAccess('friend_id');
```

### Dolaplar Arası Özellikler
```
Kendi Dolapım
├── Kıyafetler
├── Kombinler
└── Tasarısız

Arkadaş Dolapları
├── Herkese Açık Dolaplar (isPublic = true)
│   ├── Kombinleri göz at
│   ├── Kıyafet ödünç al
│   └── Çıkışlarını beğen
├── İzin Verilen Dolaplar
│   └── (Aynı özellikleri)
└── Erişim İzni Yok
    └── (Görüntülenemiyor)
```

---

## 5. 🔗 Service Locator (Merkezi Yönetim)

### Dosya
`lib/data/services/fitcheck_service_locator.dart`

### Kullanım
```dart
final services = FitCheckServiceLocator();

// Tüm servislere erişim
services.laundry.markAsWorn(item);
services.outfitSuggestion.suggestOutfit(...);
services.backgroundRemoval.removeBackgroundFromFile(...);
services.socialWardrobe.addFriendWardrobe(...);
```

### Singleton Pattern
Service Locator, Singleton pattern kullanarak uygulamada sadece bir instance oluşturur.

```dart
final sl1 = FitCheckServiceLocator();
final sl2 = FitCheckServiceLocator();

assert(identical(sl1, sl2)); // true - aynı instance
```

---

## 🚀 Entegrasyon Örneği

```dart
import 'package:fitcheck/data/services/fitcheck_service_locator.dart';
import 'package:fitcheck/domain/entities/outfit.dart';

void exampleUsage() {
  final services = FitCheckServiceLocator();

  // Dolabı güncelle (çamaşırları otomatik durumlandır)
  var wardrobe = myWardrobeList;
  wardrobe = services.laundry.updateAutoLaundryStatus(wardrobe);

  // İş kombinleri öner
  final workOutfits = services.outfitSuggestion.suggestMultipleOutfits(
    wardrobe: wardrobe,
    occasion: OutfitOccasion.work,
    suggestionCount: 5,
  );

  // Arkadaşların dolaplarını gözat
  final friendWardrobes = services.socialWardrobe.getPublicFriendWardrobes();

  // Bir kıyafet fotoğrafını işle
  final bgRemoved = await services.backgroundRemoval.removeBackgroundFromFile(
    '/photos/my_shirt.jpg',
  );
}
```

---

## 📝 Sonraki Adımlar

- [ ] API Repository'leri implement et (data/repositories/)
- [ ] Use Cases oluştur (domain/usecases/)
- [ ] Provider'lar ekle (presentation/providers/)
- [ ] UI Pages tasarla (presentation/pages/)
- [ ] Real API entegrasyonlarını ekle
- [ ] Database persistence'ı kur
- [ ] Authentication servisi oluştur

---

**Happy Coding! 🎉**
