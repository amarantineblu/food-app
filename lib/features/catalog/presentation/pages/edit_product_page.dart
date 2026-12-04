import 'package:app_1/core/constants/app_constants.dart';
import 'package:material_ui/material_ui.dart';

class EditProduct extends StatefulWidget {
  final Map<String, dynamic>? details;
  const EditProduct({super.key, required this.details});
  @override
  State<EditProduct> createState() => _EditProductState();
}

class _EditProductState extends State<EditProduct> {
  final TextEditingController _foodName = TextEditingController();
  final TextEditingController _category = TextEditingController();
  final TextEditingController _description = TextEditingController();

  @override
  void initState() {
    super.initState();
    loadDetails;
  }

  void loadDetails() async {
    final detail = widget.details;
    _foodName.text = detail?['name'];
    _category.text = detail?['category'];
    _description.text = detail?['description'];
  }

  final GlobalKey _formKey = GlobalKey<FormState>();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Form(
          key: _formKey,
          child: Padding(
            padding: const EdgeInsets.all(8.0),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Edit Food',
                  style: TextStyle(color: Colors.white, fontSize: 25.0),
                ),
                TextFormField(
                  controller: _foodName,
                  validator: (value) {
                    if (value == null) {
                      return 'Please Enter a Product Name';
                    }
                    return null;
                  },
                  decoration: InputDecoration(
                    labelText: 'Add Food Name',
                    border: OutlineInputBorder(),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 8.0),
                  child: Row(
                    children: [
                      Expanded(
                        child: GestureDetector(
                          onTap: () {
                            // pickImage();
                          },
                          child: Container(
                            decoration: BoxDecoration(
                              // border: Border.all(color: Colors.grey, width: 1.0),
                            ),
                            child: Row(
                              children: [
                                Text(
                                  'Add Food Image',
                                  style: TextStyle(color: Colors.white),
                                ),
                                Expanded(child: Icon(Icons.image)),
                              ],
                            ),
                          ),
                        ),
                      ),

                      Expanded(
                        child: DropdownButtonFormField(
                          // value: selectedValue,
                          items:
                              AppConstants.foodCategories
                                  .map(
                                    (foodCategory) => DropdownMenuItem(
                                      value: foodCategory,
                                      child: Text(foodCategory),
                                    ),
                                  )
                                  .toList(),
                          decoration: InputDecoration(
                            label: Text('Select Category'),
                            border: OutlineInputBorder(),
                          ),
                          onChanged: (value) {
                            setState(() {
                              // selectedValue = value;
                            });
                            // print(value)
                          },
                          validator: (value) {
                            if (value == null) {
                              return 'Please select one of the Above';
                            }
                            return null;
                          },
                        ),
                      ),
                    ],
                  ),
                ),
                // _imageBytes != null
                //     ? Image.memory(_imageBytes!, height: 200)
                //     : Text('Please Select an Image'),
                TextFormField(
                  controller: _description,
                  maxLines: 5,
                  validator: (value) {
                    if (value == null) {
                      return 'Please Enter a Product Name';
                    }
                    return null;
                  },
                  decoration: InputDecoration(
                    labelText: 'Description',
                    border: OutlineInputBorder(),
                  ),
                ),
                ElevatedButton(
                  onPressed: () {
                    setState(() {
                      // formDetails();
                    });
                    // _formKey.currentState!.reset();
                  },
                  child: Text('Edit Product'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
