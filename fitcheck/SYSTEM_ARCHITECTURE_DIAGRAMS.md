# FitCheck - Sistem Mimarisi Diyagramları

## 1. Laundry Logic (Çamaşır Sistemi) Akış Diyagramı

```
┌─────────────────────────────────────────┐
│  Kıyafet Giyildi (markAsWorn)           │
└────────────┬────────────────────────────┘
             │
             ▼
┌─────────────────────────────────────────┐
│  cleaningStatus = inLaundry             │
│  lastWornDate = DateTime.now()          │
└────────────┬────────────────────────────┘
             │
             ▼
         ⏳ 2 GÜN BEKLEME ⏳
             │
             ▼
┌─────────────────────────────────────────┐
│  updateAutoLaundryStatus() çalışır      │
│  checkLaundryStatus() kontrol eder      │
└────────────┬────────────────────────────┘
             │
             ▼
┌─────────────────────────────────────────┐
│  cleaningStatus = clean                 │
│  Kombin önerilerine dahil               │
└─────────────────────────────────────────┘
```

**Kıyafet Durumları**:
```
clean (Temiz) ─────┐
                   ├──> Kombin Önerilerine Dahil
justCleaned ───────┘

inLaundry (Çamaşırda) ───> KOMBİN ÖNERİLERİNE HARIC TUTULUYOR
needsCleaning ────────────> KOMBİN ÖNERİLERİNE HARIC TUTULUYOR
```

---

## 2. Kombin Algoritması (Outfit Suggestion) Akış

```
┌──────────────────────────────────┐
│ Kullanıcı Kategori Seçer         │
│ (work, date, casual, etc.)       │
└────────────┬─────────────────────┘
             │
             ▼
┌──────────────────────────────────────────────┐
│ Laundry Service ile Uygun Kıyafetleri Filtrele
│ (sadece clean & justCleaned)                 │
└────────────┬─────────────────────────────────┘
             │
             ▼
┌──────────────────────────────────────────────┐
│ Rastgele Seçim (Üst + Alt + Ayakkabı)       │
│                                              │
│ ├─ Üst: shirt, tshirt, sweater, blazer     │
│ ├─ Alt: pants, shorts, skirt, dress        │
│ ├─ Ayakkabı: shoes                         │
│ └─ Aksesuarlar (formal/date/party için)    │
└────────────┬─────────────────────────────────┘
             │
             ▼
┌──────────────────────────────────────────────┐
│ Uyum Puanı Hesapla (0-100)                  │
│                                              │
│ ├─ Kategoriye Uyum: %40                     │
│ ├─ Çeşitlilik: %40                          │
│ └─ Aksesuarlar: %20                         │
└────────────┬─────────────────────────────────┘
             │
             ▼
┌──────────────────────────────────────────────┐
│ Outfit Nesnesi Döndür                       │
│ ✓ Kombin Adı                                │
│ ✓ Kıyafet Listesi                           │
│ ✓ Uyum Puanı                                │
│ ✓ Favori İşareti                            │
└──────────────────────────────────────────────┘
```

**Örnek Çıktı**:
```
Outfit: "Gün - Rahat Tarz"
├─ Shirt (Mavi)
├─ Pants (Siyah)
├─ Shoes (Beyaz Sneaker)
└─ Uyum Puanı: 78/100
```

---

## 3. Background Removal Service Akış

```
┌─────────────────────────────────────┐
│ Kullanıcı Fotoğraf Seçer            │
│ (image_picker ile)                  │
└────────────┬────────────────────────┘
             │
             ▼
┌─────────────────────────────────────────────┐
│ BackgroundRemovalService Initialization    │
│ ├─ API Key: setApiKey('sk_xxxxx')          │
│ ├─ Base URL: remove.bg veya alternatif     │
│ └─ Dio Configuration                       │
└────────────┬────────────────────────────────┘
             │
             ▼
┌─────────────────────────────────────────────┐
│ removeBackgroundFromFile() veya             │
│ removeBackgroundFromUrl() Çağrı             │
└────────────┬────────────────────────────────┘
             │
             ▼
┌─────────────────────────────────────────────┐
│ FormData Hazırla (Multipart)               │
│ ├─ image_file veya image_url               │
│ └─ size: auto/hd/medium/preview            │
└────────────┬────────────────────────────────┘
             │
             ▼
┌─────────────────────────────────────────────┐
│ HTTP POST İsteği Gönder (Dio)              │
│ /removebg endpoint'ine                      │
└────────────┬────────────────────────────────┘
             │
         ┌───┴────┬──────────────────┐
         │        │                  │
         ▼        ▼                  ▼
    ✓ 200/201  ✗ 400-500       ✗ Network Error
         │        │                  │
         ▼        ▼                  ▼
    Process'  ServerFailure    NetworkFailure
    edImage'
         │        │                  │
         └────┬───┴──────────────────┘
              │
              ▼
   ┌─────────────────────────────────────┐
   │ BackgroundRemovalResponse Döndür    │
   ├─ processedImageUrl                 │
   ├─ originalImageUrl                  │
   ├─ success: true/false               │
   ├─ errorMessage: null/string         │
   └─ processedDate: DateTime           │
   └─────────────────────────────────────┘
```

---

## 4. Social Wardrobe (Sosyal Dolap) Yapısı

```
┌─────────────────────────────────────────────┐
│  CURRENT USER (Kendi Dolapım)               │
├─────────────────────────────────────────────┤
│ ├─ My Wardrobe                              │
│ │  ├─ ClothingItem 1                       │
│ │  ├─ ClothingItem 2                       │
│ │  └─ ClothingItem N                       │
│ ├─ My Outfits                               │
│ │  ├─ Outfit 1 (favorite)                  │
│ │  ├─ Outfit 2                             │
│ │  └─ Outfit N                             │
│ └─ My Profile (isPublic: true/false)       │
└─────────────────────────────────────────────┘
                     │
         ┌───────────┼───────────┐
         │           │           │
         ▼           ▼           ▼
    PUBLIC      PRIVATE     RESTRICTED
    WARDROBES   ACCESS      WARDROBES
    
    ┌──────────┐  ┌──────────┐  ┌──────────┐
    │Friend 1  │  │Friend 2  │  │Friend 3  │
    ├──────────┤  ├──────────┤  ├──────────┤
    │isPublic: │  │isPublic: │  │isPublic: │
    │true ✓    │  │false ✗   │  │true ✓    │
    │          │  │          │  │          │
    │Access:   │  │Access:   │  │Access:   │
    │Herkes    │  │İznl.     │  │Herkes    │
    │          │  │Kişiler   │  │          │
    └──────────┘  └──────────┘  └──────────┘
```

**Erişim Kontrol Mantığı**:
```
hasAccessToWardrobe(userId, currentUserId)?

┌─ userId == currentUserId? ──> YES ✓
├─ isPublic == true? ──────────> YES ✓
├─ _accessPermissions[userId]? -> YES ✓
└─ Diğer Durumlar ───────────> NO ✗
```

**Erişim Loğlama**:
```
WardrobeAccessLog
├─ friendWardrobeId
├─ accessedByUserId
├─ accessedDate
└─ action: 'view' | 'borrowed_item' | 'liked_outfit' | 'suggested_outfit'
```

---

## 5. Service Locator & Bağımlılık Yönetimi

```
┌────────────────────────────────────────────────┐
│  FitCheckServiceLocator (Singleton)            │
├────────────────────────────────────────────────┤
│                                                │
│  ┌──────────────────────────────────────────┐ │
│  │ laundry: LaundryService                  │ │
│  │ - markAsWorn()                           │ │
│  │ - updateAutoLaundryStatus()              │ │
│  │ - canBeRecommended()                     │ │
│  └──────────────────────────────────────────┘ │
│                                                │
│  ┌──────────────────────────────────────────┐ │
│  │ outfitSuggestion: OutfitSuggestionService│ │
│  │ - suggestOutfit()                        │ │
│  │ - suggestMultipleOutfits()               │ │
│  └──────────────────────────────────────────┘ │
│                                                │
│  ┌──────────────────────────────────────────┐ │
│  │ backgroundRemoval: BgRemovalService      │ │
│  │ - removeBackgroundFromFile()             │ │
│  │ - removeBackgroundFromUrl()              │ │
│  │ - healthCheck()                          │ │
│  └──────────────────────────────────────────┘ │
│                                                │
│  ┌──────────────────────────────────────────┐ │
│  │ socialWardrobe: SocialWardrobeService    │ │
│  │ - addFriendWardrobe()                    │ │
│  │ - hasAccessToWardrobe()                  │ │
│  │ - borrowClothingItem()                   │ │
│  │ - suggestOutfitToFriend()                │ │
│  └──────────────────────────────────────────┘ │
│                                                │
└────────────────────────────────────────────────┘
           ▲                      ▲
           │                      │
    FitCheckServiceLocator()  FitCheckServiceLocator()
           │                      │
    Aynı Instance! (Singleton)
```

---

## 6. Data Akış Diyagramı (Complete Flow)

```
┌──────────────────────┐
│ Presentation Layer   │
│ (UI / Pages)         │
└──────────┬───────────┘
           │
           ▼
┌──────────────────────────────────────┐
│ Provider Layer                       │
│ (State Management)                   │
└──────────┬──────────────────────────┘
           │
           ▼
┌──────────────────────────────────────┐
│ Domain Layer                         │
│ ├─ Entities                          │
│ ├─ Repositories (Abstract)           │
│ └─ UseCases                          │
└──────────┬──────────────────────────┘
           │
           ▼
┌──────────────────────────────────────┐
│ Data Layer                           │
│ ├─ Services                          │
│ │  ├─ LaundryService                │
│ │  ├─ OutfitSuggestionService       │
│ │  ├─ BackgroundRemovalService      │
│ │  └─ SocialWardrobeService         │
│ ├─ Models (JSON Serializable)       │
│ ├─ Repositories (Impl)              │
│ ├─ DataSources                      │
│ │  ├─ LocalDataSource (SQLite)      │
│ │  └─ RemoteDataSource (API)        │
│ └─ Service Locator                  │
└──────────┬──────────────────────────┘
           │
      ┌────┴─────┐
      │           │
      ▼           ▼
   SQLite      Remote API
   (Local)     (Server)
```

---

## 📊 Bileşen Bağımlılıkları

```
Presentation Layer
├── Providers (State)
│   └── depends on Domain UseCases
│
Domain Layer
├── Entities
├── Repositories (Interfaces)
└── UseCases
    └── depends on Repositories
    
Data Layer
├── Services
│   ├── LaundryService (standalone)
│   ├── OutfitSuggestionService (uses LaundryService)
│   ├── BackgroundRemovalService (uses Dio)
│   ├── SocialWardrobeService (standalone)
│   └── FitCheckServiceLocator (uses all services)
├── Models (Serializable)
├── Repositories (Implements Domain)
└── DataSources
    ├── LocalDataSource (uses sqflite)
    └── RemoteDataSource (uses http/dio)
    
Core Layer (Tüm Katmanlar tarafından kullanılır)
├── Constants
├── Errors & Failures
├── Extensions
└── Utils
```

---

## 🔄 Veri Döngüsü Örneği: Kombin Önerisi

```
1. User UI'de "Kombin Öner" butonuna basıyor
   └─> OutfitProvider.suggestOutfit() çağrısı
   
2. Provider, OutfitSuggestionUseCase'i tetikliyor
   └─> OutfitRepository.suggestOutfit()
   
3. Repository, OutfitSuggestionService'i kullanıyor
   └─> service.suggestOutfit(wardrobe, occasion)
   
4. Service:
   a) LaundryService ile temiz kıyafetleri filtrele
   b) Rastgele seçim (üst, alt, ayakkabı)
   c) Uyum puanı hesapla
   d) Outfit nesnesi oluştur
   └─> return Outfit object
   
5. Repository, Outfit nesnesi aldıktan sonra
   └─> LocalDataSource.saveOutfit() (SQLite)
   
6. UseCase tarafından Domain Entity'ye dönüştür
   └─> return Either<Failure, Outfit>
   
7. Provider, UseCase'ten sonucu alır
   └─> state.value = Outfit (success)
   
8. UI, state değişikliğini dinler ve çizer
   └─> OutfitCard(outfit) widget gösterilir
```

---

**Tüm sistemi anlamak için bu diyagramları referans alabilirsiniz! 🎉**
