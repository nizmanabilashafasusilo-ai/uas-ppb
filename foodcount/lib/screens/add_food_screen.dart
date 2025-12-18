import 'dart:typed_data';
import 'dart:convert';
import 'dart:ui' as ui;
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import '../utils/platform_file.dart';
import 'package:image_picker/image_picker.dart';
import 'package:palette_generator/palette_generator.dart';
import 'package:provider/provider.dart';
import '../models/food.dart';
import '../providers/food_provider.dart';
import '../utils/helpers.dart';

class AddFoodScreen extends StatefulWidget {
  final Food? editing;
  const AddFoodScreen({this.editing, Key? key}) : super(key: key);

  @override
  State<AddFoodScreen> createState() => _AddFoodScreenState();
}

class _AddFoodScreenState extends State<AddFoodScreen> {
  final _form = GlobalKey<FormState>();
  final _nameCtrl = TextEditingController();
  final _noteCtrl = TextEditingController();
  String category = 'Unknown';
  int rating = 3;
  String imagePath = '';
  Uint8List? imageBytes;
  double? _imageAspectRatio;
  DateTime date = DateTime.now();
  bool _useContain = true; // show whole image vs cover

  @override
  void initState() {
    super.initState();
    if (widget.editing != null) {
      final e = widget.editing!;
      _nameCtrl.text = e.name;
      _noteCtrl.text = e.note;
      category = e.category;
      rating = e.rating;
      imagePath = e.imagePath;
      date = e.date;
    }
  }

  Future<void> pickImage(ImageSource src) async {
    final picker = ImagePicker();
    final picked =
        await picker.pickImage(source: src, maxWidth: 1200, imageQuality: 80);
    if (picked != null) {
      final bytes = await picked.readAsBytes();
      // compute image aspect ratio
      try {
        final codec = await ui.instantiateImageCodec(bytes);
        final frame = await codec.getNextFrame();
        _imageAspectRatio = frame.image.width / frame.image.height;
      } catch (e) {
        _imageAspectRatio = null;
      }

      if (kIsWeb) {
        final b64 = base64Encode(bytes);
        setState(() {
          imageBytes = bytes;
          imagePath = 'data:image/png;base64,' + b64;
        });
        await guessCategoryFromBytes(bytes);
      } else {
        setState(() {
          imageBytes = bytes;
          imagePath = picked.path;
        });
        // optional: extract dominant color for category guess
        await guessCategoryFromImage(picked.path);
      }
    }
  }

  Future<void> guessCategoryFromImage(String path) async {
    final f = makeFile(path);
    final imageProvider = Image.file(f as dynamic).image;
    final palette = await PaletteGenerator.fromImageProvider(imageProvider,
        size: Size(200, 200), maximumColorCount: 10);
    final dominant = palette.dominantColor?.color;
    if (dominant != null) {
      final r = dominant.red;
      final g = dominant.green;
      final b = dominant.blue;
      String guess = 'Other';
      if (g > r && g > b)
        guess = 'Sayur';
      else if (r > g && r > b)
        guess = 'Daging';
      else if (b > r && b > g) guess = 'Minuman';
      setState(() => category = guess);
    }
  }

  Future<void> guessCategoryFromBytes(Uint8List bytes) async {
    final imageProvider = Image.memory(bytes).image;
    final palette = await PaletteGenerator.fromImageProvider(imageProvider,
        size: Size(200, 200), maximumColorCount: 10);
    final dominant = palette.dominantColor?.color;
    if (dominant != null) {
      final r = dominant.red;
      final g = dominant.green;
      final b = dominant.blue;
      String guess = 'Other';
      if (g > r && g > b)
        guess = 'Sayur';
      else if (r > g && r > b)
        guess = 'Daging';
      else if (b > r && b > g) guess = 'Minuman';
      setState(() => category = guess);
    }
  }

  Future<void> doEstimateAndSave() async {
    if (!_form.currentState!.validate()) return;
    final provider = Provider.of<FoodProvider>(context, listen: false);
    final est =
        provider.estimateNutrition(name: _nameCtrl.text, category: category);
    final cals = (est['calories'] as num).toDouble();
    final carbs = (est['carbs'] as num).toDouble();
    final protein = (est['protein'] as num).toDouble();
    final fat = (est['fat'] as num).toDouble();

    final f = Food(
      id: widget.editing?.id,
      name: _nameCtrl.text,
      category: category,
      note: _noteCtrl.text,
      imagePath: imagePath,
      rating: rating,
      date: date,
      calories: round2(cals),
      carbs: round2(carbs),
      protein: round2(protein),
      fat: round2(fat),
    );

    if (widget.editing == null) {
      await provider.addFood(f);
    } else {
      await provider.updateFood(f);
    }
    Navigator.pop(context);
  }

  Widget _buildImageWidget() {
    Widget imgWidget;
    if (imageBytes != null) {
      imgWidget = Image.memory(
        imageBytes!,
        fit: _useContain ? BoxFit.contain : BoxFit.cover,
      );
    } else if (imagePath.isNotEmpty && imagePath.startsWith('data:')) {
      try {
        final comma = imagePath.indexOf(',');
        final b64 = imagePath.substring(comma + 1);
        final bytes = base64Decode(b64);
        imgWidget = Image.memory(
          bytes,
          fit: _useContain ? BoxFit.contain : BoxFit.cover,
        );
      } catch (_) {
        imgWidget = SizedBox.shrink();
      }
    } else if (!kIsWeb) {
      final f = makeFile(imagePath);
      if (imagePath.isNotEmpty && f != null && (f as dynamic).existsSync()) {
        imgWidget = Image.file(
          f as dynamic,
          fit: _useContain ? BoxFit.contain : BoxFit.cover,
        );
      } else {
        imgWidget = SizedBox.shrink();
      }
    } else {
      imgWidget = SizedBox.shrink();
    }

    if (imgWidget is SizedBox && imgWidget.child == null) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.image_outlined, size: 64, color: Colors.grey[400]),
            SizedBox(height: 8),
            Text('Tap to add image', style: TextStyle(color: Colors.grey[600])),
          ],
        ),
      );
    }

    final hasImage = !(imgWidget is SizedBox && imgWidget.child == null);

    // show the image and an overlay toggle to switch between contain/cover
    return Stack(
      children: [
        Center(child: imgWidget),
        if (hasImage)
          Positioned(
            top: 8,
            right: 8,
            child: Material(
              color: Colors.black45,
              shape: CircleBorder(),
              child: IconButton(
                icon: Icon(
                  _useContain ? Icons.fullscreen : Icons.crop_square,
                  color: Colors.white,
                  size: 20,
                ),
                padding: EdgeInsets.all(6),
                constraints: BoxConstraints(),
                onPressed: () => setState(() => _useContain = !_useContain),
              ),
            ),
          ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final isEditing = widget.editing != null;
    final screenWidth = MediaQuery.of(context).size.width;
    final screenHeight = MediaQuery.of(context).size.height;
    final isMobile = screenWidth < 800;

    return Scaffold(
      appBar: AppBar(
        title: Text(isEditing ? 'Edit Food' : 'Add Food'),
        elevation: 1,
        backgroundColor: Theme.of(context).primaryColor.withOpacity(0.95),
        foregroundColor: Colors.white,
      ),
      backgroundColor: Colors.transparent,
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFF0A4174), Color(0xFF49769F), Color(0xFF4E8EA2)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Card(
            elevation: 2,
            shape:
                RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: isMobile
                  ? _buildMobileLayout()
                  : _buildDesktopLayout(screenHeight),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildMobileLayout() {
    final isEditing = widget.editing != null;
    return Form(
      key: _form,
      child: Column(
        children: [
          GestureDetector(
            onTap: () => pickImage(ImageSource.gallery),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: Container(
                width: double.infinity,
                height: 300,
                color: Color(0xFFF5F5F5),
                child: _buildImageWidget(),
              ),
            ),
          ),
          SizedBox(height: 16),
          _buildFormFields(isEditing),
        ],
      ),
    );
  }

  Widget _buildDesktopLayout(double screenHeight) {
    final isEditing = widget.editing != null;
    final imageHeight =
        screenHeight - 180; // tinggi layar minus AppBar dan padding

    return Form(
      key: _form,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Form di kiri
          Expanded(
            flex: 1,
            child: _buildFormFields(isEditing),
          ),
          SizedBox(width: 24),
          // Gambar di kanan
          Expanded(
            flex: 1,
            child: GestureDetector(
              onTap: () => pickImage(ImageSource.gallery),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: Container(
                  width: double.infinity,
                  height: imageHeight > 400 ? imageHeight : 400,
                  color: Color(0xFFF5F5F5),
                  child: _buildImageWidget(),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFormFields(bool isEditing) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        TextFormField(
          controller: _nameCtrl,
          decoration: InputDecoration(
            labelText: 'Food name',
            border: OutlineInputBorder(),
          ),
          validator: (v) => (v == null || v.isEmpty) ? 'Enter name' : null,
        ),
        SizedBox(height: 16),
        TextFormField(
          controller: _noteCtrl,
          decoration: InputDecoration(
            labelText: 'Note',
            border: OutlineInputBorder(),
          ),
          maxLines: 3,
        ),
        SizedBox(height: 16),
        Row(
          children: [
            Text('Category: ', style: TextStyle(fontSize: 16)),
            SizedBox(width: 8),
            Expanded(
              child: DropdownButtonFormField<String>(
                value: category,
                decoration: InputDecoration(
                  border: OutlineInputBorder(),
                  contentPadding:
                      EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                ),
                items: [
                  'Unknown',
                  'Sayur',
                  'Daging',
                  'Nasi',
                  'Mie',
                  'Minuman',
                  'Dessert',
                  'Other'
                ]
                    .map((e) => DropdownMenuItem(value: e, child: Text(e)))
                    .toList(),
                onChanged: (v) => setState(() => category = v ?? 'Unknown'),
              ),
            ),
          ],
        ),
        SizedBox(height: 16),
        Row(
          children: [
            Text('Rating: ', style: TextStyle(fontSize: 16)),
            Expanded(
              child: Slider(
                value: rating.toDouble(),
                min: 1,
                max: 5,
                divisions: 4,
                label: rating.toString(),
                onChanged: (v) => setState(() => rating = v.toInt()),
              ),
            ),
            Text('$rating',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
          ],
        ),
        SizedBox(height: 24),
        Row(
          children: [
            Expanded(
              child: ElevatedButton.icon(
                icon: Icon(Icons.camera_alt),
                label: Text('Take photo'),
                style: ElevatedButton.styleFrom(
                  padding: EdgeInsets.symmetric(vertical: 12),
                ),
                onPressed: () => pickImage(ImageSource.camera),
              ),
            ),
          ],
        ),
        SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: ElevatedButton(
                onPressed: doEstimateAndSave,
                style: ElevatedButton.styleFrom(
                  padding: EdgeInsets.symmetric(vertical: 14),
                ),
                child: Text(
                  isEditing ? 'Save changes' : 'Add food & estimate nutrition',
                  style: TextStyle(fontSize: 16),
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }
}
