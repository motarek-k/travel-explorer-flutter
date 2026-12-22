import 'package:flutter/material.dart';
import '../services/trip_service.dart';
import '../theme/app_theme.dart';

class AddTripScreen extends StatefulWidget {
  const AddTripScreen({super.key});

  @override
  State<AddTripScreen> createState() => _AddTripScreenState();
}

class _AddTripScreenState extends State<AddTripScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleC = TextEditingController();
  final _locationC = TextEditingController();
  final _imageUrlC = TextEditingController(
    text:
        'https://images.unsplash.com/photo-1507525428034-b723cf961d3e?w=800&q=80',
  );
  final _priceC = TextEditingController();
  final _daysC = TextEditingController(text: '4');
  final _ratingC = TextEditingController(text: '4.7');
  final _descC = TextEditingController();

  final List<String> _categories = const [
    'islamic',
    'beach',
    'nature',
    'city',
    'family',
    'friends',
  ];

  String _selectedCategory = 'beach';
  bool _isSubmitting = false;

  @override
  void dispose() {
    _titleC.dispose();
    _locationC.dispose();
    _imageUrlC.dispose();
    _priceC.dispose();
    _daysC.dispose();
    _ratingC.dispose();
    _descC.dispose();
    super.dispose();
  }

  Future<void> _saveTrip() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isSubmitting = true);

    try {
      final price = double.tryParse(_priceC.text.trim()) ?? 500;
      final days = int.tryParse(_daysC.text.trim()) ?? 3;
      final rating = (double.tryParse(_ratingC.text.trim()) ?? 4.7).clamp(
        1.0,
        5.0,
      );

      await TripService.addTrip(
        title: _titleC.text,
        location: _locationC.text,
        imageUrl: _imageUrlC.text,
        rating: rating.toDouble(),
        category: _selectedCategory,
        days: days,
        price: price,
        description: _descC.text.trim().isEmpty
            ? 'Enjoy an unforgettable $_selectedCategory trip to ${_locationC.text.trim()}.'
            : _descC.text,
      );

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('تمت إضافة الرحلة بنجاح.'),
          backgroundColor: Colors.green,
        ),
      );
      Navigator.pop(context);
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('تعذر حفظ الرحلة، تحقق من الاتصال وصلاحيات Firestore.'),
          backgroundColor: AppTheme.dangerColor,
        ),
      );
    } finally {
      if (mounted) {
        setState(() => _isSubmitting = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final previewUrl = _imageUrlC.text.trim();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Add New Trip'),
        backgroundColor: AppTheme.surface,
        foregroundColor: AppTheme.textPrimary,
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                height: 180,
                width: double.infinity,
                decoration: BoxDecoration(
                  color: AppTheme.softTint,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: previewUrl.startsWith('http')
                    ? ClipRRect(
                        borderRadius: BorderRadius.circular(16),
                        child: Image.network(
                          previewUrl,
                          fit: BoxFit.cover,
                          errorBuilder: (_, __, ___) => const Center(
                            child: Icon(
                              Icons.broken_image_outlined,
                              size: 42,
                              color: AppTheme.primary,
                            ),
                          ),
                        ),
                      )
                    : const Center(
                        child: Icon(
                          Icons.image_outlined,
                          size: 42,
                          color: AppTheme.primary,
                        ),
                      ),
              ),
              const SizedBox(height: 14),
              TextFormField(
                controller: _imageUrlC,
                onChanged: (_) => setState(() {}),
                decoration: InputDecoration(
                  labelText: 'Image URL',
                  filled: true,
                  fillColor: Colors.grey[100],
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide.none,
                  ),
                ),
                validator: (v) {
                  final text = v?.trim() ?? '';
                  if (text.isEmpty || !text.startsWith('http')) {
                    return 'أدخل رابط صورة صحيح يبدأ بـ http';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _titleC,
                decoration: InputDecoration(
                  labelText: 'Trip Title',
                  filled: true,
                  fillColor: Colors.grey[100],
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide.none,
                  ),
                ),
                validator: (v) => (v == null || v.trim().isEmpty)
                    ? 'عنوان الرحلة مطلوب'
                    : null,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _locationC,
                decoration: InputDecoration(
                  labelText: 'Location',
                  filled: true,
                  fillColor: Colors.grey[100],
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide.none,
                  ),
                ),
                validator: (v) =>
                    (v == null || v.trim().isEmpty) ? 'الموقع مطلوب' : null,
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: TextFormField(
                      controller: _priceC,
                      keyboardType: TextInputType.number,
                      decoration: InputDecoration(
                        labelText: 'Price (\$)',
                        filled: true,
                        fillColor: Colors.grey[100],
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: BorderSide.none,
                        ),
                      ),
                      validator: (v) {
                        final parsed = double.tryParse(v?.trim() ?? '');
                        if (parsed == null || parsed <= 0) {
                          return 'سعر غير صالح';
                        }
                        return null;
                      },
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: TextFormField(
                      controller: _daysC,
                      keyboardType: TextInputType.number,
                      decoration: InputDecoration(
                        labelText: 'Days',
                        filled: true,
                        fillColor: Colors.grey[100],
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: BorderSide.none,
                        ),
                      ),
                      validator: (v) {
                        final parsed = int.tryParse(v?.trim() ?? '');
                        if (parsed == null || parsed <= 0) {
                          return 'عدد أيام غير صالح';
                        }
                        return null;
                      },
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: DropdownButtonFormField<String>(
                      value: _selectedCategory,
                      decoration: InputDecoration(
                        labelText: 'Category',
                        filled: true,
                        fillColor: Colors.grey[100],
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: BorderSide.none,
                        ),
                      ),
                      items: _categories
                          .map(
                            (c) => DropdownMenuItem(
                              value: c,
                              child: Text(c[0].toUpperCase() + c.substring(1)),
                            ),
                          )
                          .toList(),
                      onChanged: (val) {
                        if (val != null) {
                          setState(() => _selectedCategory = val);
                        }
                      },
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: TextFormField(
                      controller: _ratingC,
                      keyboardType: const TextInputType.numberWithOptions(
                        decimal: true,
                      ),
                      decoration: InputDecoration(
                        labelText: 'Rating (1 - 5)',
                        filled: true,
                        fillColor: Colors.grey[100],
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: BorderSide.none,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _descC,
                maxLines: 3,
                decoration: InputDecoration(
                  labelText: 'Description',
                  filled: true,
                  fillColor: Colors.grey[100],
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide.none,
                  ),
                ),
              ),
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _isSubmitting ? null : _saveTrip,
                  child: _isSubmitting
                      ? const SizedBox(
                          height: 20,
                          width: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2.2,
                            color: Colors.white,
                          ),
                        )
                      : const Text('Save Trip', style: TextStyle(fontSize: 16)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
