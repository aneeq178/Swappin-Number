import 'dart:developer';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../auth/model/User_model.dart';
import '../model/book_model.dart';
import '../model/course_model.dart';

class AuditoriumController extends GetxController {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;
  var userModel = Rxn<UserModel>();

  // To indicate loading state
  var isLoading = false.obs;
  var otpVerified = false.obs;

  @override
  void onInit() {
    super.onInit();
    fetchUser();
  }

  /// Fetch current user data from Firestore and set isEmailVerified
  Future<void> fetchUser() async {
    try {
      isLoading.value = true;
      String uid = _auth.currentUser!.uid;
      DocumentSnapshot userDoc =
          await _firestore.collection('users').doc(uid).get();

      if (userDoc.exists) {
        Map<String, dynamic> data = userDoc.data() as Map<String, dynamic>;
        bool emailVerified = _auth.currentUser!.emailVerified;
        userModel.value = UserModel.fromMap(data);
      }
    } catch (e) {
      log(e.toString());
    } finally {
      isLoading.value = false;
    }
  }

  Future<List<Book>> getBooksInCart() async {
    try {
      QuerySnapshot snapshot = await _firestore
          .collection('books')
          .where('addToCart', isEqualTo: true)
          .get();

      return snapshot.docs.map((doc) => Book.fromDocument(doc)).toList();
    } catch (e) {
      throw Exception('Error fetching books: $e');
    }
  }

  Future<void> clearCart() async {
    try {
      // Fetch all books currently in the cart
      List<Book> booksInCart = await getBooksInCart();

      // Batch operation for efficiency
      WriteBatch batch = _firestore.batch();

      for (Book book in booksInCart) {
        DocumentReference bookRef =
            _firestore.collection('books').doc(book.bookId);
        batch.update(bookRef, {'addToCart': false});
      }

      // Commit the batch operation
      await batch.commit();

      print('Cart cleared successfully!');
    } catch (e) {
      throw Exception('Error clearing cart: $e');
    }
  }

  Future<void> updateBookAddToCart(String bookId, bool value) async {
    try {
      await _firestore.collection('books').doc(bookId).update({
        'addToCart': value,
      });
    } catch (e) {
      throw Exception('Error updating addToCart: $e');
    }
  }

  static Future<void> addToCart(String bookId) async {
    try {
      FirebaseFirestore firestore = FirebaseFirestore.instance;

      await firestore.collection('books').doc(bookId).update({
        'addToCart': true,
      });

      log('Book with ID $bookId added to cart successfully.');
      Get.snackbar("Success", "Added To Cart.");
    } catch (e) {
      log('Error adding book to cart: $e');
    }
  }

  Stream<List<Book>> getBooksStream() {
    return FirebaseFirestore.instance
        .collection('books')
        .snapshots()
        .map((snapshot) =>
            snapshot.docs.map((doc) => Book.fromDocument(doc)).toList())
        .handleError((error) {
      print("Error fetching books: $error");
      return <Book>[];
    });
  }

  Stream<List<CourseModel>> getCourses() {
    return _firestore.collection('courses').snapshots().map((snapshot) {
      return snapshot.docs.map((doc) {
        return CourseModel.fromFirestore(doc.data(), doc.id);
      }).toList();
    }).handleError((error) {
      print("Error fetching courses: $error");
      return <CourseModel>[];
    });
  }

  Future<void> buyBooks(List<String> bookIds, userId) async {
    final userDoc = FirebaseFirestore.instance.collection('users').doc(userId);

    try {
      // Add all book IDs to the user's purchased books
      await userDoc.set({
        'booksPurchased': FieldValue.arrayUnion(bookIds),
      }, SetOptions(merge: true));

      Get.snackbar("Success", "Books purchased successfully!");

      // Optionally, clear the cart after purchase
      await clearCart();
    } catch (e) {
      Get.snackbar("Error", 'Error purchasing books: $e');
    }
  }

  // New method for handling the buyNow functionality
  Future<String> buyNow(String userId) async {
    try {
      // Fetch books in the cart
      final List<Book> books = await getBooksInCart();

      // Extract book IDs
      final List<String> bookIds = books.map((book) => book.bookId).toList();

      if (bookIds.isNotEmpty) {
        // Call the buyBooks method to process the purchase
        await buyBooks(bookIds, userId);

        // Return a success message
        return 'Purchase successful!';
      } else {
        // Return a message if the cart is empty
        return 'No items in the cart to purchase.';
      }
    } catch (e) {
      // Handle errors
      return 'Error during purchase: $e';
    }
  }
}
