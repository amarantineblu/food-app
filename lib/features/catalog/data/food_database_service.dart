import 'package:cloud_firestore/cloud_firestore.dart';

class FoodDatabaseService {
  // collection reference
  final CollectionReference foodCollection = FirebaseFirestore.instance
      .collection('foods');

  //creating product model
  Future createProductData(request) async {
    return await foodCollection.add({
      'category': request['category'],
      'description': request['description'],
      // 'image': request['image'],
      'name': request['name'],
    });
  }
}
