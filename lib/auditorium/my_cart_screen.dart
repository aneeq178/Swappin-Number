import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:swappin_numbers/auditorium/book_detail_screen.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:swappin_numbers/common/custom_loading_indicator.dart';
import 'package:swappin_numbers/constants/colors.dart';
import 'package:cached_network_image/cached_network_image.dart'; // Import Cached Network Image
import 'package:swappin_numbers/stripe/view/add_new_card_screen.dart';

import 'controller/auditorium_controller.dart';
import 'model/book_model.dart'; // Import Firestore

class MyCartScreen extends StatefulWidget {
  final String UserId;
  const MyCartScreen({super.key, required this.UserId});

  @override
  _MyCartScreenState createState() => _MyCartScreenState();
}

class _MyCartScreenState extends State<MyCartScreen> {
  final AuditoriumController auditoriumController =
      Get.find<AuditoriumController>();
  late Future<List<Book>> booksInCart;
  var amount = 0.0;

  Future<void> handleBuyNow() async {
    Get.to(AddNewCardPage(
        amount: amount,
        annualWithCourses: false,
        annual: false,
        occurrences: 0,
        Ebook: true));
  }

  @override
  void initState() {
    super.initState();
    booksInCart = auditoriumController.getBooksInCart();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: const Text('My Cart',
            style: TextStyle(fontWeight: FontWeight.bold)),
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(Icons.close),
          onPressed: () {
            Navigator.of(context).pop();
          },
        ),
        backgroundColor: Colors.white,
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.black),
      ),
      body: Padding(
        padding: EdgeInsets.all(8.w),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            // Fetching the list of books in cart
            FutureBuilder<List<Book>>(
              future: booksInCart,
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return Center(child: CustomLoadingIndicator(size: 25.w));
                } else if (snapshot.hasError) {
                  return Center(child: Text('Error: ${snapshot.error}'));
                } else if (!snapshot.hasData || snapshot.data!.isEmpty) {
                  return const Center(child: Text('No items in the cart.'));
                } else {
                  List<Book> books = snapshot.data!;

                  // Calculate total price and number of items dynamically
                  double totalPrice = books.fold(0, (sum, book) {
                    double price = double.tryParse(book.price) ?? 0;
                    return sum + price;
                  });
                  amount = totalPrice;

                  return Expanded(
                    child: Column(
                      children: [
                        ListView.builder(
                          shrinkWrap: true,
                          padding: const EdgeInsets.all(16),
                          itemCount: books.length,
                          itemBuilder: (context, index) {
                            return Dismissible(
                              key: Key(books[index].bookId),
                              direction: DismissDirection.endToStart,
                              onDismissed: (direction) async {
                                // Call the function in your controller to update Firestore
                                await auditoriumController.updateBookAddToCart(
                                    books[index].bookId, false);
                                // Provide feedback to the user
                                Get.snackbar("Success", "Removed From Cart.");
                                // Refresh the book list after removing the item
                                setState(() {
                                  booksInCart =
                                      auditoriumController.getBooksInCart();
                                });
                              },
                              background: Container(
                                color: Colors.red,
                                alignment: Alignment.centerRight,
                                padding:
                                    const EdgeInsets.symmetric(horizontal: 20),
                                child: const Icon(Icons.delete,
                                    color: Colors.white),
                              ),
                              child: CartItem(cartItem: books[index]),
                            );
                          },
                        ),
                        const Spacer(), // This will push the total price section to the bottom
                        Padding(
                          padding: EdgeInsets.all(18.w),
                          child: Column(
                            children: [
                              const Divider(),
                              // Display dynamic item count and total price
                              Row(
                                children: [
                                  Text(
                                    "${books.length} Items",
                                    style: TextStyle(
                                        fontSize: 16.sp,
                                        fontWeight: FontWeight.w700,
                                        color: Colors.black),
                                  ),
                                  const Spacer(),
                                  Text(
                                    "Total",
                                    style: TextStyle(
                                        fontSize: 16.sp,
                                        fontWeight: FontWeight.w700,
                                        color: Colors.black),
                                  ),
                                  SizedBox(
                                    width: 26.w,
                                  ),
                                  // Dynamically show the total price
                                  Text(
                                    "\$${totalPrice.toStringAsFixed(2)}",
                                    style: TextStyle(
                                        fontSize: 22.sp,
                                        fontWeight: FontWeight.w700,
                                        color: Colors.black),
                                  ),
                                ],
                              ),
                              SizedBox(height: 18.h),
                              // Buy Now Button
                              ElevatedButton(
                                onPressed: handleBuyNow,
                                style: ButtonStyle(
                                  backgroundColor: WidgetStateProperty.all(
                                      AppColors.primaryButtonColor),
                                  padding: WidgetStateProperty.all(
                                    EdgeInsets.symmetric(vertical: 16.h),
                                  ),
                                  minimumSize: WidgetStateProperty.all(
                                      const Size(double.infinity, 0)),
                                ),
                                child: Text(
                                  "Buy Now",
                                  style: TextStyle(
                                      fontSize: 18.sp,
                                      fontWeight: FontWeight.bold,
                                      color: Colors.white),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  );
                }
              },
            ),
          ],
        ),
      ),
    );
  }
}

class CartItem extends StatelessWidget {
  final Book cartItem;

  const CartItem({super.key, required this.cartItem});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      // onTap: () {
      //   Navigator.of(context).push(
      //       MaterialPageRoute(builder: (context) => const BookDetailScreen()));
      // },
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Book Image with cached network image
            Container(
              width: 80,
              height: 120,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(8),
                image: DecorationImage(
                  image: CachedNetworkImageProvider(
                      cartItem.image), // Cached network image
                  fit: BoxFit.cover,
                ),
              ),
            ),
            const SizedBox(width: 16),

            // Book Details
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    cartItem.name,
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  SizedBox(height: 4.h),
                  Text(
                    cartItem.description, // Display the author's name
                    style: TextStyle(
                      fontSize: 12.sp,
                      color: Colors.grey[600],
                    ),
                    maxLines: 3,
                    overflow: TextOverflow.ellipsis,
                  ),
                  SizedBox(height: 8.h),
                  // Removed bookType and added "Author"
                  Row(
                    children: [
                      Text(
                        'Author: ',
                        style: TextStyle(
                          fontSize: 14.sp,
                          color: Colors.grey[600],
                        ),
                      ),
                      Text(
                        cartItem.author,
                        style: const TextStyle(
                          fontSize: 14,
                          color: AppColors.neutralText,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),

            // Price
            Text(
              '\$${cartItem.price}', // Assuming `price` is already a string representation
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
