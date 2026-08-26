# 🎨 CUSTOM WIDGET TASARIMI

## 📖 Custom Widget Nedir?

Yeniden kullanılabilir, özelleştirilebilir ve modüler UI bileşenleridir.

## 🎯 Bu Örnekte Neler Var?

### 1. **Custom Button** - Özel Buton
   - Farklı stiller (primary, secondary, outline)
   - Loading state
   - Icon desteği
   - Disabled state

### 2. **Custom Card** - Özel Kart
   - Gradient backgrounds
   - Shadow effects
   - Ripple animation
   - Custom shapes

### 3. **Custom TextField** - Özel Input
   - Label animation
   - Error handling
   - Icon support
   - Validation

### 4. **Custom Dialog** - Özel Dialog
   - Animated entrance
   - Custom buttons
   - Multiple styles

### 5. **Custom Loading** - Yükleme Animasyonu
   - Circular loader
   - Linear progress
   - Custom animations
   - Shimmer effect

### 6. **Custom Avatar** - Avatar Widget
   - Image support
   - Initials fallback
   - Size variants
   - Status indicator

## 📁 Kod Yapısı

```
lib/examples/4_custom_widgets/
├── README.md
├── main_widgets.dart
├── widgets/
│   ├── custom_button.dart
│   ├── custom_card.dart
│   ├── custom_textfield.dart
│   ├── custom_dialog.dart
│   ├── custom_loading.dart
│   └── custom_avatar.dart
└── screens/
    └── widgets_showcase_screen.dart
```

## 🔑 Widget Tasarım Prensipleri

1. **Reusability**: Yeniden kullanılabilir olmalı
2. **Customizable**: Özelleştirilebilir parametreler
3. **Composable**: Diğer widget'larla birleştirilebilir
4. **Testable**: Test edilebilir
5. **Performant**: Gereksiz rebuild'leri önle
6. **Accessible**: Erişilebilirlik desteği

## 🎓 Öğretilenler

1. ✅ StatelessWidget vs StatefulWidget
2. ✅ Custom painter
3. ✅ Animation controller
4. ✅ Theme integration
5. ✅ Gesture handling
6. ✅ Layout building
7. ✅ Widget composition
8. ✅ Performance optimization

## 💡 Best Practices

- Const constructor kullan
- Build metodunu küçük tut
- Widget'ları böl (composition)
- Theme values kullan
- Semantic labels ekle (accessibility)
