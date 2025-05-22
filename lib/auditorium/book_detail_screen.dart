import 'dart:developer';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:share_plus/share_plus.dart';
import 'package:swappin_numbers/auditorium/bookpdfviewer.dart';
import 'package:swappin_numbers/constants/colors.dart';

import '../frat_houuse/controller/frat_house_controller.dart';
import 'controller/auditorium_controller.dart';

const String _bookDetailScreenDefaultImageUrl = 'https://cdn3.iconfinder.com/data/icons/it-and-ui-mixed-filled-outlines/48/default_image-1024.png';

class BookDetailScreen extends StatefulWidget {
  final String id;
  final String title;
  final String author;
  final String price;
  final String image;
  final String description;
  final String bookUrl;
  final String userId;

  const BookDetailScreen({
    super.key,
    required this.id,
    required this.image,
    required this.title,
    required this.author,
    required this.description,
    required this.price,
    required this.bookUrl,
    required this.userId,
  });

  @override
  State<BookDetailScreen> createState() => _BookDetailScreenState();
}

class _BookDetailScreenState extends State<BookDetailScreen> {
  bool isPurchased = false;

  Future<bool> isBookPurchased(String bookId) async {
    log("isBookPurchased");

    final userDoc =
        FirebaseFirestore.instance.collection('users').doc(widget.userId);

    try {
      final snapshot = await userDoc.get();
      if (snapshot.exists) {
        final booksPurchased =
            List<String>.from(snapshot.data()?['booksPurchased'] ?? []);
        return booksPurchased.contains(bookId);
      }
    } catch (e) {
      print('Error checking book purchase: $e');
    }

    return false;
  }

  void onBookImageClick() async {
    log("onBookImageClick");
   
      Navigator.of(context).push(MaterialPageRoute(
        builder: (context) => BookPdfViewer(pdfUrl: widget.bookUrl, bookName: widget.title),
      ));
    
  }

  @override
  void initState() {
    // TODO: implement initState
    log(widget.userId);
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Book Detail',
          style: TextStyle(
            color: Colors.black,
            fontWeight: FontWeight.bold,
            fontSize: 18.sp, // Responsive font size
          ),
        ),
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.arrow_back, color: Colors.black, size: 24.r),
          onPressed: () {
            Navigator.of(context).pop();
          },
        ),
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.all(16.w), // Responsive padding
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Book Image
            Row(
              children: [
                GestureDetector(
                  onTap: () {
                    onBookImageClick();
                  },
                  child: Container(
                    decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(10.r),
                        color: Colors.black,
                        ),
                    height: 0.3.sh,
                    width: 0.45.sw, // Responsive height
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(10.r),
                      child: CachedNetworkImage(
                        fit: BoxFit.fill,
                        imageUrl: widget.image,
                        placeholder: (context, url) => Container(
                          color: Colors.grey[200],
                          child: Center(
                            child: CupertinoActivityIndicator(
                              color: AppColors.primaryButtonColor,
                            ),
                          ),
                        ),
                        errorWidget: (context, url, error) => 
                          CachedNetworkImage(
                            imageUrl: _bookDetailScreenDefaultImageUrl, // Use the constant here
                            fit: BoxFit.cover,
                            placeholder: (context, url) => Container(
                              color: Colors.grey[200],
                              child: Center(
                                child: CupertinoActivityIndicator(
                                  color: AppColors.primaryButtonColor,
                                ),
                              ),
                            ),
                            errorWidget: (context, url, error) => Container(
                              color: Colors.grey[300],
                              child: Icon(
                                Icons.image_not_supported_outlined,
                                color: Colors.grey[500],
                                size: 50.sp,
                              ),
                            ),
                        ),
                      ),
                    ),
                  ),
                ),
                SizedBox(width: 16.w), // Responsive spacing
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Book Title and Author
                      SizedBox(
                        width: 0.55.sw,
                        child: Text(
                          widget.title,
                          style: TextStyle(
                            fontSize: 18.sp, // Responsive font size
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      Text(
                        'By ${widget.author} (Author)',
                        style: TextStyle(
                          fontSize: 14.sp, // Responsive font size
                          color: Colors.grey[700],
                        ),
                      ),
                      SizedBox(height: 16.h), // Responsive spacing
                      Row(
                        children: [
                          _buildTag('Books'),
                          SizedBox(width: 8.w), // Responsive spacing
                        ],
                      ),
                      // SizedBox(height: 8.h), // Responsive spacing
                      // const Text(
                      //   'In Stock',
                      //   style: TextStyle(
                      //     color: Colors.green,
                      //     fontWeight: FontWeight.bold,
                      //   ),
                      // ),
                      SizedBox(height: 16.h), // Responsive spacing
                      Text(
                        'Category: Literature & Fictions',
                        style: TextStyle(
                          fontSize: 12.sp, // Responsive font size
                          color: Colors.grey[600],
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            SizedBox(height: 16.h), // Responsive spacing

            // Detail Section
            Text(
              'Detail:',
              style: TextStyle(
                fontSize: 16.sp, // Responsive font size
                fontWeight: FontWeight.bold,
              ),
            ),
            SizedBox(height: 8.h), // Responsive spacing
            Text(
              widget.description,
              style: TextStyle(
                fontSize: 14.sp, // Responsive font size
                color: Colors.grey[700],
              ),
            ),
            SizedBox(height: 16.h), // Responsive spacing

            // Seller Info
            Row(
              children: [
                Text(
                  'Seller: ',
                  style: TextStyle(
                    fontSize: 14.sp, // Responsive font size
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  'Cordon',
                  style: TextStyle(
                    fontSize: 14.sp, // Responsive font size
                    color: Colors.black,
                  ),
                ),
              ],
            ),
            SizedBox(height: 16.h), // Responsive spacing

            // Share Button
            Align(
              alignment: Alignment.bottomRight,
              child: Container(
                width: 0.42.sw, // Responsive width
                decoration: BoxDecoration(
                  gradient: AppColors.primaryButtonGradient,
                  borderRadius:
                      BorderRadius.circular(100.r), // Responsive radius
                ),
                child: ElevatedButton(
                  onPressed: () {
                    String linkToShare = "https://example.com/some-page";

                    // Share the link
                    Share.share(
                      "Check out this amazing link: $linkToShare",
                      subject: "Share in Community",
                    );
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.transparent,
                    elevation: 0,
                    padding: EdgeInsets.symmetric(
                      horizontal: 15.w, // Responsive padding
                      vertical: 10.h, // Responsive padding
                    ),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        Icons.share,
                        size: 20.r, // Responsive icon size
                        color: Colors.white,
                      ),
                      SizedBox(width: 10.w), // Responsive spacing
                      Text(
                        'Share in Community',
                        style: TextStyle(
                          fontSize: 12.sp, // Responsive font size
                          color: Colors.white,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            SizedBox(height: 16.h), // Responsive spacing

            // Price Section
            // Row(
            //   children: [
            //     Text(
            //       'New Price: ',
            //       style: TextStyle(
            //         fontSize: 14.sp, // Responsive font size
            //         fontWeight: FontWeight.bold,
            //       ),
            //     ),
            //     Text(
            //       '${widget.price}\$',
            //       style: TextStyle(
            //         fontSize: 14.sp, // Responsive font size
            //         color: Colors.black,
            //       ),
            //     ),
            //   ],
            // ),
            SizedBox(height: 24.h), // Responsive spacing

            // Add to Cart Button
            Align(
              alignment: Alignment.center,
              child: Container(
                width: 0.9.sw, // Responsive width
                decoration: BoxDecoration(
                  gradient: AppColors.primaryButtonGradient,
                  borderRadius:
                      BorderRadius.circular(10.r), // Responsive radius
                ),
                child: ElevatedButton(
                  onPressed: () {
                
                      onBookImageClick();
                    
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.transparent,
                    elevation: 0,
                    padding: EdgeInsets.symmetric(
                      horizontal: 15.w, // Responsive padding
                      vertical: 12.h, // Responsive padding
                    ),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      // Icon(
                      //   Icons.add_shopping_cart,
                      //   size: 20.r, // Responsive icon size
                      //   color: Colors.white,
                      // ),
                      SizedBox(width: 10.w), // Responsive spacing
                      Text(
                        
                       "View Book" ,
                        style: TextStyle(
                          fontSize: 16.sp,
                          fontWeight: FontWeight.bold, // Responsive font size
                          color: Colors.white,
                        ),
                      ),

                    ],
                    
                  ),
                ),
              ),
            ),
                      SizedBox(height: 30.h), // Responsive spacing

          ],
        ),
      ),
    );
  }

  // Helper method to build category tags
  Widget _buildTag(String label) {
    return Container(
      padding: EdgeInsets.symmetric(
        vertical: 6.h, // Responsive padding
        horizontal: 12.w, // Responsive padding
      ),
      decoration: BoxDecoration(
        color: Colors.grey[200],
        borderRadius: BorderRadius.circular(12.r), // Responsive radius
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 12.sp, // Responsive font size
          color: Colors.grey[600],
        ),
      ),
    );
  }
}
