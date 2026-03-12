# TechStore v2.0 — Advanced Flutter E-Commerce

![Flutter](https://img.shields.io/badge/Flutter-3.x-02569B?logo=flutter)
![Riverpod](https://img.shields.io/badge/Riverpod-2.x-00B4D8)
![Go Router](https://img.shields.io/badge/GoRouter-13.x-7C3AED)
![Hive](https://img.shields.io/badge/Hive-2.x-FFB547)

Production-grade Flutter e-ticaret kataloğu. Riverpod state management, Go Router navigasyon, Hive local storage ve gelişmiş UI özellikleri içerir.

---

## ✨ Özellikler

### Sayfalar
| Sayfa | Açıklama |
|---|---|
| 🏠 **Ana Sayfa** | Banner carousel, kategori filtresi, ürün grid |
| 🔍 **Keşfet** | Karşılaştırma destekli ürün listesi |
| ❤️ **Favoriler** | Kalıcı favoriler (Hive) |
| 👤 **Profil** | Tema toggle, istatistikler, ayarlar |
| 📦 **Ürün Detayı** | Görsel galerisi, spec tablosu, tags |
| 🛒 **Sepet** | Kalıcı sepet (Hive), miktar kontrolü, KDV |
| ⚖️ **Karşılaştır** | 3 ürüne kadar yan yana karşılaştırma |

### Teknik Özellikler
- **Riverpod 2.x** — AsyncNotifier, NotifierProvider, Provider
- **Go Router 13.x** — ShellRoute, custom transitions, named routes
- **Hive** — Kalıcı sepet, favoriler, tema tercihi
- **Gelişmiş Filtre** — Fiyat aralığı, rating, kategori, stok, sıralama
- **Dark/Light Tema** — Hive'da kalıcı, canlı geçiş

---

## 📁 Proje Yapısı (Feature-based)

```
lib/
├── main.dart                          # Uygulama başlangıcı, Hive init
├── core/
│   ├── constants/app_constants.dart   # Sabitler (box isimleri, limitler)
│   ├── router/app_router.dart         # Go Router yapılandırması
│   ├── shell/main_shell.dart          # Bottom nav bar shell
│   └── theme/app_theme.dart           # Dark + Light tema
├── shared/
│   ├── models/product_model.dart      # Product, CartItem, ProductFilter, SortOption
│   ├── providers/app_providers.dart   # Tüm Riverpod providers
│   └── widgets/
│       ├── shared_widgets.dart        # ProductCard, StarRating, Shimmer...
│       └── filter_sheet.dart          # Gelişmiş filtre bottom sheet
└── features/
    ├── home/
    │   ├── screens/home_screen.dart
    │   └── widgets/
    │       ├── home_header.dart
    │       └── banner_carousel.dart
    ├── discover/screens/discover_screen.dart
    ├── favorites/screens/favorites_screen.dart
    ├── profile/screens/profile_screen.dart
    ├── product/screens/product_detail_screen.dart
    ├── cart/screens/cart_screen.dart
    └── compare/screens/compare_screen.dart
```

---

## 🛠️ Paketler

| Paket | Versiyon | Kullanım |
|---|---|---|
| `flutter_riverpod` | ^2.5.1 | State Management |
| `go_router` | ^13.2.0 | Navigasyon |
| `hive_flutter` | ^1.1.0 | Local Storage |
| `http` | ^1.2.0 | API çağrıları |
| `cached_network_image` | ^3.3.1 | Görsel cache |
| `google_fonts` | ^6.2.1 | Plus Jakarta Sans |
| `shimmer` | ^3.0.0 | Loading placeholder |
| `badges` | ^3.1.2 | Sepet badge |
| `flutter_staggered_animations` | ^1.1.1 | Grid animasyonları |
| `animate_do` | ^3.3.4 | FadeIn/SlideIn |

---

## ⚙️ Kurulum

```bash
# 1. Klonla
git clone https://github.com/USERNAME/techstore.git
cd techstore

# 2. Bağımlılıkları yükle
flutter pub get

# 3. Çalıştır
flutter run
```

> **Not:** Hive adapter'ları elle yazılmıştır. Build runner çalıştırmana gerek yok.

---

## 🌐 API

- **DummyJSON:** `https://dummyjson.com/products?limit=50`
- Bağlantı yoksa mock veriler otomatik yüklenir

---

## 📱 Ekran Akışı

```
Ana Sayfa ──→ Ürün Detayı ──→ Sepet
    │               │
    │         Karşılaştır
    ↓
Bottom Nav: [Home] [Keşfet] [Favoriler] [Profil] [Sepet]
```

---

## 🎓 Kapsanan Flutter Konuları

- ✅ Widget ağacı ve build lifecycle
- ✅ Stateless / Stateful / ConsumerWidget
- ✅ Riverpod ile reactive state
- ✅ Go Router ile tip-safe navigasyon
- ✅ Hive ile kalıcı yerel veri
- ✅ REST API + JSON modelleme
- ✅ CustomScrollView + SliverAppBar
- ✅ AnimatedContainer + staggered animations
- ✅ ShellRoute ile shared layout

---

*TechStore v2.0 — Flutter Günlük Eğitim Projesi*
