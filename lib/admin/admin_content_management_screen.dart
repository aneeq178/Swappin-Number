import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:swappin_numbers/auditorium/model/book_model.dart';
import 'package:swappin_numbers/auditorium/model/course_model.dart';
import 'package:swappin_numbers/common/custom_loading_indicator.dart';

class AdminContentManagementScreen extends StatefulWidget {
  const AdminContentManagementScreen({super.key});

  @override
  State<AdminContentManagementScreen> createState() =>
      _AdminContentManagementScreenState();
}

class _AdminContentManagementScreenState
    extends State<AdminContentManagementScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseStorage _storage = FirebaseStorage.instance;

  bool isLoading = false;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  Stream<List<Book>> getBooksStream() {
    return _firestore.collection('books').snapshots().map((snapshot) =>
        snapshot.docs.map((doc) => Book.fromDocument(doc)).toList());
  }

  Stream<List<CourseModel>> getCoursesStream() {
    return _firestore.collection('courses').snapshots().map((snapshot) {
      return snapshot.docs.map((doc) {
        return CourseModel.fromFirestore(doc.data(), doc.id);
      }).toList();
    });
  }

  Future<void> deleteBook(String bookId, String title) async {
    try {
      setState(() => isLoading = true);

      // Delete book document from Firestore
      await _firestore.collection('books').doc(bookId).delete();

      // Delete associated files from Storage
      final storageRef = _storage.ref('books/$title');

      try {
        // List all files in the directory
        final ListResult result = await storageRef.listAll();

        // Delete each file
        for (var item in result.items) {
          await item.delete();
        }

        // Try to delete the directory (may not work as Firebase Storage doesn't fully support directory operations)
        await storageRef.delete();
      } catch (e) {
        // Ignore errors from trying to delete the directory
        print(
            'Note: Directory deletion may have failed, but all files were deleted: $e');
      }

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Book deleted successfully')),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error deleting book: $e')),
      );
    } finally {
      setState(() => isLoading = false);
    }
  }

  Future<void> deleteCourse(String courseId, String title) async {
    try {
      setState(() => isLoading = true);

      // Delete course document from Firestore
      await _firestore.collection('courses').doc(courseId).delete();

      // Delete associated files from Storage
      final storageRef = _storage.ref('courses/$title');

      try {
        // List all files in the directory
        final ListResult result = await storageRef.listAll();

        // Delete each file
        for (var item in result.items) {
          await item.delete();
        }

        // Try to delete the directory (may not work as Firebase Storage doesn't fully support directory operations)
        await storageRef.delete();
      } catch (e) {
        // Ignore errors from trying to delete the directory
        print(
            'Note: Directory deletion may have failed, but all files were deleted: $e');
      }

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Course deleted successfully')),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error deleting course: $e')),
      );
    } finally {
      setState(() => isLoading = false);
    }
  }

  void navigateToEditBook(Book book) {
    // Navigate to edit book screen with book data
    Get.toNamed('/admin/edit-book', arguments: book);
  }

  void navigateToEditCourse(CourseModel course) {
    // Navigate to edit course screen with course data
    Get.toNamed('/admin/edit-course', arguments: course);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Content Management'),
        bottom: TabBar(
          controller: _tabController,
          tabs: const [
            Tab(text: 'Books'),
            Tab(text: 'Courses'),
          ],
        ),
      ),
      body: isLoading
          ? Center(child: CustomLoadingIndicator(size: 50.w))
          : TabBarView(
              controller: _tabController,
              children: [
                // Books Tab
                StreamBuilder<List<Book>>(
                  stream: getBooksStream(),
                  builder: (context, snapshot) {
                    if (snapshot.connectionState == ConnectionState.waiting) {
                      return Center(child: CustomLoadingIndicator(size: 50.w));
                    }

                    if (snapshot.hasError) {
                      return Center(
                        child: Text('Error: ${snapshot.error}'),
                      );
                    }

                    final books = snapshot.data ?? [];

                    if (books.isEmpty) {
                      return const Center(
                        child: Text('No books found'),
                      );
                    }

                    return ListView.builder(
                      itemCount: books.length,
                      padding: EdgeInsets.all(16.w),
                      itemBuilder: (context, index) {
                        final book = books[index];
                        return Card(
                          margin: EdgeInsets.only(bottom: 16.h),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              // Book image
                              SizedBox(
                                height: 180.h,
                                width: double.infinity,
                                child: CachedNetworkImage(
                                  imageUrl: book.image,
                                  fit: BoxFit.contain,
                                  placeholder: (context, url) => Container(
                                    color: Colors.grey[300],
                                    
                                  ),
                                  errorWidget: (context, url, error) =>
                                      Container(
                                    color: Colors.grey[300],
                                    child: Icon(Icons.error_outline,
                                        color: Colors.red),
                                  ),
                                  maxHeightDiskCache: 300,
                                  memCacheHeight: 300,
                                ),
                              ),
                              Padding(
                                padding: EdgeInsets.all(16.w),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      book.name,
                                      style: TextStyle(
                                        fontSize: 18.sp,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                    SizedBox(height: 8.h),
                                    Text('Author: ${book.author}'),
                                    Text('Price: ${book.price}'),
                                    SizedBox(height: 16.h),
                                    Row(
                                      mainAxisAlignment: MainAxisAlignment.end,
                                      children: [
                                        // Edit button
                                        TextButton.icon(
                                          onPressed: () =>
                                              navigateToEditBook(book),
                                          icon: const Icon(Icons.edit),
                                          label: const Text('Edit'),
                                        ),
                                        SizedBox(width: 8.w),
                                        // Delete button
                                        TextButton.icon(
                                          onPressed: () {
                                            showDialog(
                                              context: context,
                                              builder: (context) => AlertDialog(
                                                title:
                                                    const Text('Delete Book'),
                                                content: Text(
                                                  'Are you sure you want to delete "${book.name}"? This action cannot be undone.',
                                                ),
                                                actions: [
                                                  TextButton(
                                                    onPressed: () =>
                                                        Navigator.pop(context),
                                                    child: const Text('Cancel'),
                                                  ),
                                                  TextButton(
                                                    onPressed: () {
                                                      Navigator.pop(context);
                                                      deleteBook(book.bookId,
                                                          book.name);
                                                    },
                                                    child: const Text(
                                                      'Delete',
                                                      style: TextStyle(
                                                          color: Colors.red),
                                                    ),
                                                  ),
                                                ],
                                              ),
                                            );
                                          },
                                          icon: const Icon(
                                            Icons.delete,
                                            color: Colors.red,
                                          ),
                                          label: const Text(
                                            'Delete',
                                            style: TextStyle(color: Colors.red),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        );
                      },
                    );
                  },
                ),

                // Courses Tab
                StreamBuilder<List<CourseModel>>(
                  stream: getCoursesStream(),
                  builder: (context, snapshot) {
                    if (snapshot.connectionState == ConnectionState.waiting) {
                      return Center(child: CustomLoadingIndicator(size: 50.w));
                    }

                    if (snapshot.hasError) {
                      return Center(
                        child: Text('Error: ${snapshot.error}'),
                      );
                    }

                    final courses = snapshot.data ?? [];

                    if (courses.isEmpty) {
                      return const Center(
                        child: Text('No courses found'),
                      );
                    }

                    return ListView.builder(
                      itemCount: courses.length,
                      padding: EdgeInsets.all(16.w),
                      itemBuilder: (context, index) {
                        final course = courses[index];
                        return Card(
                          margin: EdgeInsets.only(bottom: 16.h),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              // Course thumbnail
                              SizedBox(
                                height: 180.h,
                                width: double.infinity,
                                child: CachedNetworkImage(
                                  imageUrl: course.thumbnailUrl,
                                  fit: BoxFit.contain,
                                  placeholder: (context, url) => Container(
                                    color: Colors.grey[300],
                                  ),
                                  errorWidget: (context, url, error) =>
                                      Container(
                                    color: Colors.grey[300],
                                    child: Icon(Icons.error_outline,
                                        color: Colors.red),
                                  ),
                                  maxHeightDiskCache: 300,
                                  memCacheHeight: 300,
                                ),
                              ),
                              Padding(
                                padding: EdgeInsets.all(16.w),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      course.title,
                                      style: TextStyle(
                                        fontSize: 18.sp,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                    SizedBox(height: 8.h),
                                    Text(
                                      course.description,
                                      maxLines: 2,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                    SizedBox(height: 8.h),
                                    Text(
                                        'Number of files: ${course.files.length}'),
                                    SizedBox(height: 16.h),
                                    Row(
                                      mainAxisAlignment: MainAxisAlignment.end,
                                      children: [
                                        // Edit button
                                        TextButton.icon(
                                          onPressed: () =>
                                              navigateToEditCourse(course),
                                          icon: const Icon(Icons.edit),
                                          label: const Text('Edit'),
                                        ),
                                        SizedBox(width: 8.w),
                                        // Delete button
                                        TextButton.icon(
                                          onPressed: () {
                                            showDialog(
                                              context: context,
                                              builder: (context) => AlertDialog(
                                                title:
                                                    const Text('Delete Course'),
                                                content: Text(
                                                  'Are you sure you want to delete "${course.title}"? This action cannot be undone.',
                                                ),
                                                actions: [
                                                  TextButton(
                                                    onPressed: () =>
                                                        Navigator.pop(context),
                                                    child: const Text('Cancel'),
                                                  ),
                                                  TextButton(
                                                    onPressed: () {
                                                      Navigator.pop(context);
                                                      deleteCourse(course.id,
                                                          course.title);
                                                    },
                                                    child: const Text(
                                                      'Delete',
                                                      style: TextStyle(
                                                          color: Colors.red),
                                                    ),
                                                  ),
                                                ],
                                              ),
                                            );
                                          },
                                          icon: const Icon(
                                            Icons.delete,
                                            color: Colors.red,
                                          ),
                                          label: const Text(
                                            'Delete',
                                            style: TextStyle(color: Colors.red),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        );
                      },
                    );
                  },
                ),
              ],
            ),
    );
  }
}
