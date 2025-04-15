import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:get/get.dart';
import 'package:swappin_numbers/frat_houuse/models/post_model.dart';

class AdminController extends GetxController {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  Stream<List<PostModel>> getPostsStream() {
    return _firestore
        .collection('posts')
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((query) =>
            query.docs.map((doc) => PostModel.fromMap(doc.data())).toList());
  }

  Future<void> updatePostStatus(String postId, PostStatus newStatus) async {
    try {
      await _firestore.collection('posts').doc(postId).update({
        'status': newStatus.toString().split('.').last,
      });
      Get.snackbar('Success', 'Post status updated to ${newStatus.name}.');
    } catch (e) {
      Get.snackbar('Error', 'Failed to update post status: $e');
    }
  }
}
