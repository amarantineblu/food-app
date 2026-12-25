import 'dart:typed_data';

import 'package:material_ui/material_ui.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';

import 'package:app_1/features/store/application/product_catalog_controller.dart';
import 'package:app_1/features/store/domain/models/demo_models.dart';

class AddFoodPage extends StatefulWidget {
  const AddFoodPage({super.key, this.product});

  final DemoProduct? product;

  @override
  State<AddFoodPage> createState() => _AddFoodPageState();
}

class _AddFoodPageState extends State<AddFoodPage> {
  static const _categories = [
    'Popular',
    'Breakfast',
    'Comfort',
    'Healthy',
    'Dessert',
  ];

  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _priceController = TextEditingController();
  String? _category;
  Uint8List? _imageBytes;
  String? _imageFileName;
  bool _isSaving = false;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    final product = widget.product;
    if (product != null) {
      _nameController.text = product.name;
      _descriptionController.text = product.description;
      _priceController.text = product.price.toStringAsFixed(2);
      _category = product.category;
      _imageBytes = product.imageBytes;
    } else {
      _category = _categories.first;
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _descriptionController.dispose();
    _priceController.dispose();
    super.dispose();
  }

  Future<void> _pickImage() async {
    try {
      final picked = await ImagePicker().pickImage(
        source: ImageSource.gallery,
        imageQuality: 85,
        maxWidth: 1400,
      );
      if (picked == null) return;
      final bytes = await picked.readAsBytes();
      if (!mounted) return;
      setState(() {
        _imageBytes = bytes;
        _imageFileName = picked.name;
        _errorMessage = null;
      });
    } catch (error) {
      if (!mounted) return;
      setState(
        () => _errorMessage = 'Unable to read the selected image: $error',
      );
    }
  }

  Future<void> _saveProduct() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() {
      _isSaving = true;
      _errorMessage = null;
    });
    try {
      final catalog = context.read<ProductCatalogController>();
      final name = _nameController.text.trim();
      final description = _descriptionController.text.trim();
      final category = _category!;
      final price = double.parse(_priceController.text.trim());
      final product = widget.product;
      if (product == null) {
        await catalog.createProduct(
          name: name,
          description: description,
          category: category,
          price: price,
          imageBytes: _imageBytes,
          imageFileName: _imageFileName,
        );
      } else {
        await catalog.updateProduct(
          product: product.copyWith(
            name: name,
            description: description,
            category: category,
            price: price,
          ),
          imageBytes: _imageBytes,
          imageFileName: _imageFileName,
        );
      }
      if (!mounted) return;
      Navigator.pop(context, true);
    } catch (error) {
      if (!mounted) return;
      setState(() => _errorMessage = 'Unable to save product: $error');
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final editing = widget.product != null;
    return Scaffold(
      appBar: AppBar(title: Text(editing ? 'Edit product' : 'Add a product')),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 900),
          child: LayoutBuilder(
            builder: (context, constraints) {
              final wide = constraints.maxWidth >= 680;
              final fields = Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    TextFormField(
                      controller: _nameController,
                      textCapitalization: TextCapitalization.sentences,
                      decoration: const InputDecoration(
                        labelText: 'Product name',
                      ),
                      validator:
                          (value) =>
                              value == null || value.trim().isEmpty
                                  ? 'Enter a product name'
                                  : null,
                    ),
                    const SizedBox(height: 14),
                    TextFormField(
                      controller: _descriptionController,
                      textCapitalization: TextCapitalization.sentences,
                      minLines: 2,
                      maxLines: 4,
                      decoration: const InputDecoration(
                        labelText: 'Description',
                        alignLabelWithHint: true,
                      ),
                      validator:
                          (value) =>
                              value == null || value.trim().isEmpty
                                  ? 'Enter a short description'
                                  : null,
                    ),
                    const SizedBox(height: 14),
                    DropdownButtonFormField<String>(
                      initialValue: _category,
                      decoration: const InputDecoration(labelText: 'Category'),
                      items:
                          _categories
                              .map(
                                (category) => DropdownMenuItem(
                                  value: category,
                                  child: Text(category),
                                ),
                              )
                              .toList(),
                      onChanged: (value) => setState(() => _category = value),
                      validator:
                          (value) => value == null ? 'Choose a category' : null,
                    ),
                    const SizedBox(height: 14),
                    TextFormField(
                      controller: _priceController,
                      keyboardType: const TextInputType.numberWithOptions(
                        decimal: true,
                      ),
                      decoration: const InputDecoration(
                        labelText: 'Price',
                        prefixText: '\$ ',
                      ),
                      validator: (value) {
                        final price = double.tryParse(value?.trim() ?? '');
                        if (price == null || price <= 0) {
                          return 'Enter a price greater than zero';
                        }
                        return null;
                      },
                    ),
                  ],
                ),
              );

              return SingleChildScrollView(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    if (wide)
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(flex: 3, child: fields),
                          const SizedBox(width: 24),
                          Expanded(flex: 2, child: _imagePicker()),
                        ],
                      )
                    else ...[
                      fields,
                      const SizedBox(height: 20),
                      _imagePicker(),
                    ],
                    if (_errorMessage != null) ...[
                      const SizedBox(height: 12),
                      Text(
                        _errorMessage!,
                        style: TextStyle(
                          color: Theme.of(context).colorScheme.error,
                        ),
                      ),
                    ],
                    const SizedBox(height: 22),
                    FilledButton(
                      onPressed: _isSaving ? null : _saveProduct,
                      child:
                          _isSaving
                              ? const SizedBox(
                                height: 20,
                                width: 20,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                ),
                              )
                              : Text(editing ? 'Save changes' : 'Add product'),
                    ),
                    const SizedBox(height: 8),
                  ],
                ),
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _imagePicker() {
    final currentProduct = widget.product;
    Widget image;
    if (_imageBytes != null) {
      image = Image.memory(_imageBytes!, fit: BoxFit.contain);
    } else if (currentProduct != null && currentProduct.image.isNotEmpty) {
      final uri = Uri.tryParse(currentProduct.image);
      image =
          uri != null && {'http', 'https'}.contains(uri.scheme)
              ? Image.network(
                currentProduct.image,
                fit: BoxFit.contain,
                errorBuilder:
                    (context, error, stackTrace) => const _ImagePlaceholder(),
              )
              : Image.asset(
                currentProduct.image,
                fit: BoxFit.contain,
                errorBuilder:
                    (context, error, stackTrace) => const _ImagePlaceholder(),
              );
    } else {
      image = const _ImagePlaceholder();
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(20),
          child: AspectRatio(
            aspectRatio: 1.55,
            child: Stack(
              fit: StackFit.expand,
              children: [
                image,
                Align(
                  alignment: Alignment.bottomCenter,
                  child: Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(9),
                    color: Colors.black54,
                    child: const Text(
                      'Product photo preview',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: Colors.white, fontSize: 12),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 10),
        OutlinedButton.icon(
          onPressed: _pickImage,
          icon: const Icon(Icons.photo_library_outlined),
          label: const Text('Choose a photo'),
        ),
      ],
    );
  }
}

class _ImagePlaceholder extends StatelessWidget {
  const _ImagePlaceholder();

  @override
  Widget build(BuildContext context) {
    return const ColoredBox(
      color: Color(0xFFF5EDE6),
      child: Center(child: Icon(Icons.add_photo_alternate_outlined, size: 42)),
    );
  }
}
