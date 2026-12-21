# Flutter Images, SVG, Fonts, Caching & Asset Resolution

## Topics Covered

```txt
Images
SVG using flutter_svg
Custom fonts
cached_network_image
Asset variants
Resolution-aware images
Common mistakes
Best practices
Practice tasks
```

---

# 1. Introduction

In Flutter, visual assets are commonly used for:

```txt
App logos
Profile images
Product images
Banners
Icons
Illustrations
Background images
SVG vector graphics
Custom fonts
```

Flutter supports asset images, network images, file images, memory images, and resolution-aware image variants. Flutter’s official assets guide explains how to add assets and images in `pubspec.yaml`, including resolution-aware image variants. ([Flutter][1])

---

# 2. Image Widget

## What is `Image`?

`Image` is used to display images in Flutter.

Simple meaning:

```txt
Image = widget used to show picture/image on screen
```

Flutter’s `Image` widget supports common formats such as JPEG, PNG, GIF, animated GIF, WebP, animated WebP, BMP, and WBMP. SVG is not listed among the built-in `Image` formats, so SVG usually needs a package like `flutter_svg`. ([Flutter API Docs][2])

---

# 3. Types of Images in Flutter

Flutter provides different image constructors.

| Constructor            | Use                                        |
| ---------------------- | ------------------------------------------ |
| `Image.asset()`        | Load image from project assets             |
| `Image.network()`      | Load image from internet URL               |
| `Image.file()`         | Load image from device file                |
| `Image.memory()`       | Load image from bytes                      |
| `CachedNetworkImage()` | Load and cache network image using package |
| `SvgPicture.asset()`   | Load SVG asset using `flutter_svg`         |
| `SvgPicture.network()` | Load SVG from internet using `flutter_svg` |

---

# 4. `Image.asset`

## What is `Image.asset`?

`Image.asset` displays an image stored inside your Flutter project.

Example folder:

```txt
project/
├── assets/
│   └── images/
│       ├── logo.png
│       ├── banner.jpg
│       └── profile.png
└── pubspec.yaml
```

---

## Declare Assets in `pubspec.yaml`

```yaml
flutter:
  assets:
    - assets/images/
```

Important:

```txt
Spacing in pubspec.yaml is very important.
Wrong indentation can break asset loading.
```

---

## Basic Example

```dart
Image.asset(
  'assets/images/logo.png',
)
```

---

## Image with Size

```dart
Image.asset(
  'assets/images/logo.png',
  width: 120,
  height: 120,
)
```

---

## Image with `BoxFit`

```dart
Image.asset(
  'assets/images/banner.jpg',
  width: double.infinity,
  height: 180,
  fit: BoxFit.cover,
)
```

---

# 5. Important Image Properties

```dart
Image.asset(
  'assets/images/product.png',
  width: 200,
  height: 160,
  fit: BoxFit.cover,
  alignment: Alignment.center,
)
```

| Property         | Use                          |
| ---------------- | ---------------------------- |
| `width`          | Image width                  |
| `height`         | Image height                 |
| `fit`            | How image fits inside box    |
| `alignment`      | Image position inside box    |
| `color`          | Apply color tint             |
| `errorBuilder`   | UI when image fails          |
| `frameBuilder`   | UI while image frame loads   |
| `loadingBuilder` | Loading UI for network image |

---

# 6. `BoxFit`

`BoxFit` controls how an image fits inside available space.

| `BoxFit`           | Meaning                                |
| ------------------ | -------------------------------------- |
| `BoxFit.cover`     | Fill box, may crop image               |
| `BoxFit.contain`   | Show full image, may leave empty space |
| `BoxFit.fill`      | Stretch image to fill box              |
| `BoxFit.fitWidth`  | Fit based on width                     |
| `BoxFit.fitHeight` | Fit based on height                    |
| `BoxFit.none`      | Do not resize                          |
| `BoxFit.scaleDown` | Like contain, but only scales down     |

---

## Example: Product Image

```dart
ClipRRect(
  borderRadius: BorderRadius.circular(16),
  child: Image.asset(
    'assets/images/biryani.png',
    width: double.infinity,
    height: 180,
    fit: BoxFit.cover,
  ),
)
```

Use `ClipRRect` when you want rounded image corners.

---

# 7. `Image.network`

## What is `Image.network`?

`Image.network` loads image from an internet URL.

```dart
Image.network(
  'https://example.com/product.png',
  width: 200,
  height: 160,
  fit: BoxFit.cover,
)
```

Use it for:

```txt
User profile images from server
Product images from API
Firebase Storage image URLs
Banners from backend
Blog/news images
```

---

## Network Image with Loading UI

```dart
Image.network(
  'https://example.com/banner.jpg',
  width: double.infinity,
  height: 180,
  fit: BoxFit.cover,
  loadingBuilder: (context, child, loadingProgress) {
    if (loadingProgress == null) {
      return child;
    }

    return const SizedBox(
      height: 180,
      child: Center(
        child: CircularProgressIndicator(),
      ),
    );
  },
)
```

---

## Network Image with Error UI

```dart
Image.network(
  'https://example.com/wrong-image.jpg',
  width: double.infinity,
  height: 180,
  fit: BoxFit.cover,
  errorBuilder: (context, error, stackTrace) {
    return Container(
      height: 180,
      color: Colors.grey.shade300,
      alignment: Alignment.center,
      child: const Icon(
        Icons.broken_image,
        size: 50,
      ),
    );
  },
)
```

---

# 8. `Image.file`

## What is `Image.file`?

`Image.file` displays an image from the device file system.

Commonly used after `image_picker`.

```dart
import 'dart:io';

Image.file(
  File(imagePath),
  width: 200,
  height: 200,
  fit: BoxFit.cover,
)
```

Use it for:

```txt
Picked gallery image
Camera image
Downloaded local image
Profile image preview before upload
```

---

# 9. `Image.memory`

## What is `Image.memory`?

`Image.memory` displays an image from bytes.

```dart
Image.memory(
  imageBytes,
  width: 200,
  height: 200,
)
```

---

## Memory Optimization (`cacheWidth` / `cacheHeight`) & `precacheImage`

1. **Resize decoded images in memory** using `cacheWidth` / `cacheHeight` when showing large photos inside small thumbnails:

```dart
Image.network(
  'https://example.com/4k_photo.jpg',
  width: 80,
  height: 80,
  cacheWidth: 160, // Decodes at 160px wide instead of full 4K bitmap in RAM
)
```

2. **Preload images** before navigating or showing onboarding slides using `precacheImage` inside `didChangeDependencies()`:

```dart
@override
void didChangeDependencies() {
  super.didChangeDependencies();
  precacheImage(const AssetImage('assets/images/hero_banner.png'), context);
}
```

Use it for:

```txt
Image bytes from API
Base64 decoded image
Generated image bytes
File picker web bytes
```

---

# 10. SVG in Flutter

## What is SVG?

SVG means **Scalable Vector Graphics**.

Simple meaning:

```txt
SVG = image made using paths/shapes, not pixels
```

SVG is useful for:

```txt
Icons
Logos
Illustrations
Empty state graphics
Simple vector images
```

Main advantage:

```txt
SVG stays sharp at any size.
PNG/JPG may become blurry when scaled too much.
```

Flutter’s normal `Image` widget does not list SVG as a built-in supported format, while the `flutter_svg` package describes itself as an SVG rendering and widget library for painting and displaying SVG 1.1 files. ([Flutter API Docs][2])

---

# 11. `flutter_svg`

## What is `flutter_svg`?

`flutter_svg` is a package used to display SVG files in Flutter.

Package description:

```txt
An SVG rendering and widget library for Flutter.
```

The package supports painting and displaying Scalable Vector Graphics 1.1 files. ([Dart packages][3])

---

## Add Package

Use command:

```bash
flutter pub add flutter_svg
```

Or add in `pubspec.yaml`:

```yaml
dependencies:
  flutter_svg: ^latest
```

Use the latest version shown on pub.dev.

---

## Import Package

```dart
import 'package:flutter_svg/flutter_svg.dart';
```

---

## Display SVG Asset

Folder:

```txt
assets/
└── svg/
    └── logo.svg
```

Declare in `pubspec.yaml`:

```yaml
flutter:
  assets:
    - assets/svg/
```

Use in Flutter:

```dart
SvgPicture.asset(
  'assets/svg/logo.svg',
  width: 120,
  height: 120,
)
```

---

## Display SVG from Network

```dart
SvgPicture.network(
  'https://example.com/icon.svg',
  width: 80,
  height: 80,
)
```

---

## Change SVG Color

```dart
SvgPicture.asset(
  'assets/svg/home.svg',
  width: 32,
  height: 32,
  colorFilter: const ColorFilter.mode(
    Colors.blue,
    BlendMode.srcIn,
  ),
)
```

Use this when SVG is a single-color icon.

---

## SVG Button Example

```dart
IconButton(
  onPressed: () {},
  icon: SvgPicture.asset(
    'assets/svg/cart.svg',
    width: 28,
    height: 28,
  ),
)
```

---

# 12. SVG Best Practices

```txt
Use SVG for icons, logos, and vector illustrations.
Use PNG/JPG/WebP for photos and complex images.
Keep SVG files clean and optimized.
Avoid very complex SVG files with many filters/effects.
Use colorFilter for simple icon recoloring.
Use normal Image.asset for PNG/JPG/WebP images.
```

---

# 13. Fonts in Flutter

## What are Custom Fonts?

Custom fonts allow your app to use your own font style instead of default system fonts.

Examples:

```txt
Poppins
Roboto
Inter
Montserrat
Lato
Nunito
Open Sans
```

Flutter’s official font cookbook explains that a font can be applied across an entire app or to individual widgets. ([Flutter][4])

---

# 14. Adding Custom Fonts

## Folder Structure

```txt
project/
├── assets/
│   └── fonts/
│       ├── Poppins-Regular.ttf
│       ├── Poppins-Bold.ttf
│       └── Poppins-SemiBold.ttf
└── pubspec.yaml
```

---

## Declare Fonts in `pubspec.yaml`

```yaml
flutter:
  fonts:
    - family: Poppins
      fonts:
        - asset: assets/fonts/Poppins-Regular.ttf
        - asset: assets/fonts/Poppins-SemiBold.ttf
          weight: 600
        - asset: assets/fonts/Poppins-Bold.ttf
          weight: 700
```

Important:

```txt
family is the font name used in Flutter.
asset is the path of the font file.
weight tells Flutter which file belongs to which font weight.
```

---

## Use Font in Entire App

```dart
MaterialApp(
  theme: ThemeData(
    fontFamily: 'Poppins',
  ),
  home: const HomeScreen(),
)
```

---

## Use Font in One Text

```dart
const Text(
  'Hello Flutter',
  style: TextStyle(
    fontFamily: 'Poppins',
    fontSize: 24,
    fontWeight: FontWeight.bold,
  ),
)
```

---

## Use Font with `TextTheme`

```dart
ThemeData(
  textTheme: const TextTheme(
    headlineLarge: TextStyle(
      fontFamily: 'Poppins',
      fontSize: 32,
      fontWeight: FontWeight.bold,
    ),
    bodyMedium: TextStyle(
      fontFamily: 'Poppins',
      fontSize: 14,
    ),
  ),
)
```

---

# 15. Font Weight Mapping

If you use this:

```dart
Text(
  'Title',
  style: TextStyle(
    fontWeight: FontWeight.w700,
  ),
)
```

Flutter tries to use the font file declared with:

```yaml
weight: 700
```

Example:

```yaml
- asset: assets/fonts/Poppins-Bold.ttf
  weight: 700
```

If that weight is not declared, Flutter may use another available font weight.

---

# 16. Common Font Mistakes

## Mistake 1: Wrong indentation

Wrong:

```yaml
flutter:
fonts:
  - family: Poppins
```

Correct:

```yaml
flutter:
  fonts:
    - family: Poppins
      fonts:
        - asset: assets/fonts/Poppins-Regular.ttf
```

---

## Mistake 2: Wrong font path

Wrong:

```yaml
- asset: asset/fonts/Poppins-Regular.ttf
```

Correct:

```yaml
- asset: assets/fonts/Poppins-Regular.ttf
```

---

## Mistake 3: Using wrong family name

Declared:

```yaml
family: Poppins
```

Used wrongly:

```dart
fontFamily: 'Poppins-Regular'
```

Correct:

```dart
fontFamily: 'Poppins'
```

---

# 17. `cached_network_image`

## What is `cached_network_image`?

`cached_network_image` is a Flutter package used to load and cache network images. It supports placeholder and error widgets. ([Dart packages][5])

Simple meaning:

```txt
cached_network_image = Image.network + local cache + placeholder + error UI
```

---

## Why Use Cached Network Image?

`Image.network` loads image from the internet.

`CachedNetworkImage` loads image and stores it in cache.

Benefits:

```txt
Better user experience
Shows placeholder while loading
Shows error widget when failed
May reduce repeated network loading
Useful for lists and product grids
```

The package metadata says it loads and caches network images and can be used with placeholder and error widgets. ([Dart packages][5])

---

## Add Package

Use command:

```bash
flutter pub add cached_network_image
```

Or in `pubspec.yaml`:

```yaml
dependencies:
  cached_network_image: ^latest
```

Use the latest version from pub.dev.

---

## Import

```dart
import 'package:cached_network_image/cached_network_image.dart';
```

---

## Basic Example

```dart
CachedNetworkImage(
  imageUrl: 'https://example.com/product.jpg',
)
```

---

## Cached Image with Placeholder and Error

```dart
CachedNetworkImage(
  imageUrl: 'https://example.com/product.jpg',
  width: double.infinity,
  height: 180,
  fit: BoxFit.cover,
  placeholder: (context, url) {
    return Container(
      height: 180,
      color: Colors.grey.shade200,
      alignment: Alignment.center,
      child: const CircularProgressIndicator(),
    );
  },
  errorWidget: (context, url, error) {
    return Container(
      height: 180,
      color: Colors.grey.shade300,
      alignment: Alignment.center,
      child: const Icon(
        Icons.broken_image,
        size: 50,
      ),
    );
  },
)
```

---

## Cached Image in CircleAvatar

`CircleAvatar` uses `ImageProvider`, so use `CachedNetworkImageProvider`.

```dart
CircleAvatar(
  radius: 40,
  backgroundImage: CachedNetworkImageProvider(
    'https://example.com/profile.jpg',
  ),
)
```

---

## Product Card with Cached Image

```dart
Card(
  clipBehavior: Clip.antiAlias,
  shape: RoundedRectangleBorder(
    borderRadius: BorderRadius.circular(16),
  ),
  child: Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      CachedNetworkImage(
        imageUrl: 'https://example.com/biryani.jpg',
        height: 160,
        width: double.infinity,
        fit: BoxFit.cover,
        placeholder: (context, url) {
          return Container(
            height: 160,
            alignment: Alignment.center,
            child: const CircularProgressIndicator(),
          );
        },
        errorWidget: (context, url, error) {
          return Container(
            height: 160,
            color: Colors.grey.shade300,
            alignment: Alignment.center,
            child: const Icon(Icons.broken_image),
          );
        },
      ),
      const Padding(
        padding: EdgeInsets.all(12),
        child: Text(
          'Chicken Biryani',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    ],
  ),
)
```

---

# 18. `Image.network` vs `CachedNetworkImage`

| Feature              | `Image.network`                          | `CachedNetworkImage`                                   |
| -------------------- | ---------------------------------------- | ------------------------------------------------------ |
| Built into Flutter   | Yes                                      | No, package needed                                     |
| Loads internet image | Yes                                      | Yes                                                    |
| Placeholder support  | Manual using `loadingBuilder`            | Built-in `placeholder`                                 |
| Error widget         | `errorBuilder`                           | `errorWidget`                                          |
| Disk cache behavior  | Basic Flutter image caching is different | Package focuses on network image caching               |
| Best for             | Simple network image                     | Product lists, profile images, repeated network images |

---

# 19. Asset Variants and Resolution

## What are Asset Variants?

Asset variants are multiple versions of the same image for different screen pixel densities.

Simple meaning:

```txt
Asset variants = same image in different resolutions
```

Example:

```txt
1.0x image → normal density
2.0x image → high density
3.0x image → extra high density
```

Flutter’s asset guide says resolution-aware asset image variants are an exception to the normal rule for declaring assets in subdirectories, and Flutter can choose an appropriate image variant based on device pixel ratio. ([Flutter][1])

---

# 20. Why Do We Need Resolution-Aware Images?

Different devices have different pixel densities.

Example:

```txt
Normal screen  → 1.0x
High DPI screen → 2.0x
Very high DPI screen → 3.0x
```

If you use only a small image on a high-density screen, it may look blurry.

Resolution variants help Flutter choose the best image automatically.

---

# 21. Asset Variant Folder Structure

```txt
assets/
└── images/
    ├── logo.png
    ├── 2.0x/
    │   └── logo.png
    └── 3.0x/
        └── logo.png
```

Declare only the main asset:

```yaml
flutter:
  assets:
    - assets/images/logo.png
```

Use normally:

```dart
Image.asset('assets/images/logo.png')
```

Flutter automatically chooses:

```txt
assets/images/logo.png       → for 1.0x
assets/images/2.0x/logo.png  → for 2.0x devices
assets/images/3.0x/logo.png  → for 3.0x devices
```

---

# 22. Important Rule for Asset Variants

File names must match.

Correct:

```txt
assets/images/logo.png
assets/images/2.0x/logo.png
assets/images/3.0x/logo.png
```

Wrong:

```txt
assets/images/logo.png
assets/images/2.0x/logo_2x.png
assets/images/3.0x/logo_3x.png
```

The variant file should keep the same file name.

---

# 23. Asset Image vs Resolution Variant

| Type         | Example                         |
| ------------ | ------------------------------- |
| Normal asset | `assets/images/banner.png`      |
| 2x variant   | `assets/images/2.0x/banner.png` |
| 3x variant   | `assets/images/3.0x/banner.png` |

Code stays same:

```dart
Image.asset('assets/images/banner.png')
```

Flutter selects the correct variant.

---

# 24. Complete Example: Assets, SVG, Font, Cached Image

## `pubspec.yaml`

```yaml
dependencies:
  flutter:
    sdk: flutter

  flutter_svg: ^latest
  cached_network_image: ^latest

flutter:
  assets:
    - assets/images/
    - assets/svg/

  fonts:
    - family: Poppins
      fonts:
        - asset: assets/fonts/Poppins-Regular.ttf
        - asset: assets/fonts/Poppins-SemiBold.ttf
          weight: 600
        - asset: assets/fonts/Poppins-Bold.ttf
          weight: 700
```

---

## Full Flutter Example

> **Assembly note** — Install cached_network_image and flutter_svg. Verify the asset paths in your own pubspec.yaml.

```dart
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

void main() {
  runApp(const AssetsDemoApp());
}

class AssetsDemoApp extends StatelessWidget {
  const AssetsDemoApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Assets Demo',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        fontFamily: 'Poppins',
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.deepOrange,
        ),
      ),
      home: const AssetsDemoScreen(),
    );
  }
}

class AssetsDemoScreen extends StatelessWidget {
  const AssetsDemoScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Images, SVG, Fonts'),
        actions: [
          IconButton(
            onPressed: () {},
            icon: SvgPicture.asset(
              'assets/svg/cart.svg',
              width: 24,
              height: 24,
              colorFilter: ColorFilter.mode(
                Theme.of(context).colorScheme.primary,
                BlendMode.srcIn,
              ),
            ),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(16),
            child: Image.asset(
              'assets/images/banner.png',
              height: 180,
              width: double.infinity,
              fit: BoxFit.cover,
            ),
          ),

          const SizedBox(height: 20),

          Row(
            children: [
              SvgPicture.asset(
                'assets/svg/flutter_logo.svg',
                width: 60,
                height: 60,
              ),
              const SizedBox(width: 12),
              const Expanded(
                child: Text(
                  'SVG logo stays sharp at any size.',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: 20),

          Card(
            clipBehavior: Clip.antiAlias,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                CachedNetworkImage(
                  imageUrl: 'https://example.com/product.jpg',
                  height: 180,
                  width: double.infinity,
                  fit: BoxFit.cover,
                  placeholder: (context, url) {
                    return const SizedBox(
                      height: 180,
                      child: Center(
                        child: CircularProgressIndicator(),
                      ),
                    );
                  },
                  errorWidget: (context, url, error) {
                    return Container(
                      height: 180,
                      color: Colors.grey.shade300,
                      alignment: Alignment.center,
                      child: const Icon(
                        Icons.broken_image,
                        size: 50,
                      ),
                    );
                  },
                ),
                const Padding(
                  padding: EdgeInsets.all(16),
                  child: Text(
                    'Cached Network Product Image',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
```

---

# 25. Common Beginner Mistakes

## Mistake 1: Forgetting asset declaration

Wrong:

```dart
Image.asset('assets/images/logo.png')
```

without:

```yaml
flutter:
  assets:
    - assets/images/logo.png
```

or:

```yaml
flutter:
  assets:
    - assets/images/
```

---

## Mistake 2: Wrong path

Wrong:

```dart
Image.asset('asset/images/logo.png')
```

Correct:

```dart
Image.asset('assets/images/logo.png')
```

---

## Mistake 3: Wrong YAML indentation

Wrong:

```yaml
flutter:
assets:
  - assets/images/
```

Correct:

```yaml
flutter:
  assets:
    - assets/images/
```

---

## Mistake 4: Trying to load SVG using `Image.asset`

Wrong:

```dart
Image.asset('assets/svg/logo.svg')
```

Better:

```dart
SvgPicture.asset('assets/svg/logo.svg')
```

---

## Mistake 5: Using huge images without resizing

Problem:

```txt
Large image files increase APK size.
Large image files consume more memory.
Huge images can slow down UI.
```

Better:

```txt
Resize images before adding to assets.
Use WebP where suitable.
Use imageQuality/maxWidth/maxHeight when picking/uploading images.
Use cached images for network images.
```

---

## Mistake 6: Font family mismatch

Declared:

```yaml
family: Poppins
```

Wrong:

```dart
fontFamily: 'Poppins-Regular'
```

Correct:

```dart
fontFamily: 'Poppins'
```

---

## Mistake 7: Asset variant file names do not match

Wrong:

```txt
assets/images/logo.png
assets/images/2.0x/logo_2x.png
```

Correct:

```txt
assets/images/logo.png
assets/images/2.0x/logo.png
```

---

# 26. Best Practices

```txt
Use Image.asset for local PNG/JPG/WebP assets.
Use Image.network for simple online images.
Use cached_network_image for repeated network images.
Use flutter_svg for SVG icons and vector illustrations.
Use SVG for logos/icons, not complex photos.
Use WebP/optimized PNG/JPG for product and banner images.
Declare assets and fonts correctly in pubspec.yaml.
Use resolution-aware asset variants for important raster images.
Use BoxFit.cover for banners/cards when cropping is acceptable.
Use BoxFit.contain when the full image must be visible.
Use ClipRRect for rounded image corners.
Use errorBuilder/errorWidget for failed images.
Use placeholders for network images.
Use custom fonts through ThemeData for app-wide consistency.
```

---

# 27. Quick Comparison Table

| Concept                | Main Use                    |
| ---------------------- | --------------------------- |
| `Image.asset`          | Local app image             |
| `Image.network`        | Online image                |
| `Image.file`           | Device file image           |
| `Image.memory`         | Image from bytes            |
| `flutter_svg`          | SVG/vector image            |
| `cached_network_image` | Cached online image         |
| Custom fonts           | App typography              |
| Asset variants         | Different resolution images |
| `BoxFit.cover`         | Fill box, crop if needed    |
| `BoxFit.contain`       | Show full image             |

---

# 28. Practice Tasks

## Task 1: Local Image Card

Create a product card using:

```txt
Image.asset
Card
Text
BoxFit.cover
ClipRRect
```

Show:

```txt
Product image
Product name
Price
```

---

## Task 2: SVG Icons

Add `flutter_svg`.

Create a row with 3 SVG icons:

```txt
Home
Cart
Profile
```

Use `SvgPicture.asset`.

---

## Task 3: Custom Font

Add a custom font called `Poppins`.

Apply it app-wide using:

```dart
ThemeData(
  fontFamily: 'Poppins',
)
```

---

## Task 4: Cached Network Image

Add `cached_network_image`.

Create a product list where each item has:

```txt
Cached image
Placeholder
Error widget
Product title
```

---

## Task 5: Resolution Variants

Create this folder structure:

```txt
assets/images/logo.png
assets/images/2.0x/logo.png
assets/images/3.0x/logo.png
```

Use:

```dart
Image.asset('assets/images/logo.png')
```

Observe that Flutter automatically chooses the correct image based on device pixel ratio.

---

# 29. Final Summary

Use this decision guide:

```txt
Need local image?
Use Image.asset.

Need online image?
Use Image.network.

Need online image with caching, placeholder, and error UI?
Use cached_network_image.

Need SVG icon/logo/vector illustration?
Use flutter_svg.

Need user-selected image from file path?
Use Image.file.

Need image from bytes?
Use Image.memory.

Need custom typography?
Declare fonts in pubspec.yaml and use ThemeData.

Need sharp raster images on different screens?
Use 1.0x, 2.0x, and 3.0x asset variants.
```

Most real Flutter apps use this combination:

```txt
PNG/JPG/WebP → product photos, banners, profile pictures
SVG → icons, logos, illustrations
Custom fonts → app branding
cached_network_image → server/Firebase/API images
Resolution variants → sharp assets on different screen densities
```

[1]: https://docs.flutter.dev/ui/assets/assets-and-images "Adding assets and images"
[2]: https://api.flutter.dev/flutter/widgets/Image-class.html "Image class - widgets library - Dart API"
[3]: https://pub.dev/packages/flutter_svg "flutter_svg | Flutter package"
[4]: https://docs.flutter.dev/cookbook/design/fonts "Use a custom font"
[5]: https://pub.dev/packages/cached_network_image "cached_network_image | Flutter package"

---

⬅️ [Previous: Module 19](../19-Themeing&Styling/Readme.md) | 🏠 [Curriculum Index](../README.md) | [Next: Module 21](../21-Responsive&AdaptiveUI/Readme.md) ➡️
