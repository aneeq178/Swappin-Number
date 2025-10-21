import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:swappin_numbers/auth/view/combined_signup.dart';
import 'package:swappin_numbers/auth/view/signup.dart';
import '../constants/colors.dart';

late PageController _pageController;

class OnBoardingScreens extends StatefulWidget {
  const OnBoardingScreens({super.key});

  @override
  State<OnBoardingScreens> createState() => _OnBoardingScreensState();
}

class _OnBoardingScreensState extends State<OnBoardingScreens> {
  // List of dummy data
  final List<PageData> pages = [
    PageData(
        image: 'assets/images/bg_1.png',
        title: 'Auditorium',
        description:
            'A combined space for learning and testing. Users can attend lectures, watch tutorials, and take quizzes or assessments all in one place to build and validate their financial knowledge.',
        vector: false,
        bottomImage: 'assets/images/bottom_1.png',
        bottomVector: 'assets/images/vector1.png'),
    PageData(
        image: 'assets/images/bg_2.png',
        title: 'The Deans Office',
        description: 'The central hub for managing key financial tasks. ',
        vector: false,
        bottomImage: 'assets/images/bottom_1.png',
        bottomVector: 'assets/images/vector1.png'),
    PageData(
        image: 'assets/images/bg_3.png',
        title: 'The Frat House',
        description:
            'A community-driven space for hands-on practice and networking.',
        vector: true,
        bottomImage: 'assets/images/bottom_3.png',
        bottomVector: 'assets/images/vector1.png'),
  ];

  int currentPage = 0;

  @override
  void initState() {
    _pageController = PageController();
    super.initState();
  }

  @override
  void dispose() {
    // _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          PageView.builder(
            controller: _pageController, // Attach the PageController
            itemCount: pages.length,
            onPageChanged: (index) {
              setState(() {
                currentPage = index;
              });
            },
            itemBuilder: (context, index) {
              final page = pages[index];
              return Stack(
                fit: StackFit.expand,
                children: [
                  BackgroundImage(image: page.image),
                  PositionedBottomContent(
                    bottomImage: page.bottomImage,
                    bottomVector: page.bottomVector,
                    vector: page.vector,
                    title: page.title,
                    description: page.description,
                    isLastPage: index ==
                        pages.length - 1, // Check if it's the last page
                    onPressed: () {
                      if (index < pages.length - 1) {
                        _pageController.animateToPage(
                          index + 1,
                          duration: const Duration(milliseconds: 300),
                          curve: Curves.easeInOut,
                        );
                      } else {
                        Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (context) => const CombinedSignUpScreen(),
                          ),
                        );
                      }
                    },
                  ),
                ],
              );
            },
          ),
          Positioned(
            bottom: 20.h,
            left: 0,
            right: 0,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(pages.length, (index) {
                return Container(
                  margin: EdgeInsets.symmetric(horizontal: 5.w),
                  width: currentPage == index ? 20.w : 10.w,
                  height: 10.h,
                  decoration: BoxDecoration(
                    color: currentPage == index
                        ? AppColors.primaryButtonColor
                        : Colors.grey,
                    borderRadius: BorderRadius.circular(10.r),
                  ),
                );
              }),
            ),
          ),
        ],
      ),
    );
  }
}

class BackgroundImage extends StatelessWidget {
  final String image;

  const BackgroundImage({
    super.key,
    required this.image,
  });

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.topCenter,
      child: Image.asset(
        image,
        fit: BoxFit.fill,
        width: 1.sw, // Full screen width
        height: 0.65.sh,
      ),
    );
  }
}

class PositionedBottomContent extends StatelessWidget {
  final String title;
  final String description;
  final String bottomImage;
  final String bottomVector;
  final bool vector;
  final bool isLastPage;
  final VoidCallback onPressed;

  const PositionedBottomContent({
    super.key,
    required this.title,
    required this.description,
    required this.onPressed,
    required this.bottomImage,
    required this.bottomVector,
    required this.vector,
    required this.isLastPage,
  });

  @override
  Widget build(BuildContext context) {
    return Positioned(
      bottom: 0,
      child: Stack(
        children: [
          SizedBox(
            width: 1.sw, // Full screen width
            height: 0.55.sh, // 55% of screen height
            child: Image.asset(
              bottomImage,
              fit: BoxFit.cover, // Ensure image covers the area
            ),
          ),
          vector
              ? Positioned(
                  top: 25.h, // 25 logical pixels scaled
                  child: SizedBox(
                    height: 0.55.sh,
                    width: 1.sw,
                    child: Image.asset(
                      bottomVector,
                      fit: BoxFit.cover,
                    ),
                  ),
                )
              : const SizedBox(),
          Positioned(
            top: 140.h, // 140 logical pixels scaled
            child: Padding(
              padding: EdgeInsets.all(20.0.r), // Scaled padding
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding: EdgeInsets.all(10.r), // Scaled padding
                    child: SizedBox(
                      width: 0.5.sw, // 50% of screen width
                      child: Text(
                        title,
                        maxLines: 2,
                        style: TextStyle(
                          decoration: TextDecoration.none,
                          textBaseline: TextBaseline.ideographic,
                          color: Colors.black,
                          fontSize: 32.sp, // Scaled font size
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ),
                  Padding(
                    padding: EdgeInsets.all(10.0.r), // Scaled padding
                    child: SizedBox(
                      width: 0.9.sw, // 90% of screen width
                      child: Text(
                        description,
                        style: TextStyle(
                          decoration: TextDecoration.none,
                          textBaseline: TextBaseline.ideographic,
                          color: Colors.black,
                          fontSize: 14.sp, // Scaled font size
                          fontWeight: FontWeight.w400,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          isLastPage
              ? Positioned(
                  top: 360.h,
                  left: 135.w,
                  child: Container(
                    width: 120.w,
                    height: 50.h,
                    decoration: BoxDecoration(
                        gradient: AppColors.primaryButtonGradient,
                        borderRadius: BorderRadius.circular(100.r)),
                    child: ElevatedButton (
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.transparent,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(100.r),
                        ),
                      ),
                      // Change color if last page
                      onPressed: onPressed,
                      child: Row(
                        children: [
                          const Text(
                            'Go Next',
                            style: TextStyle(color: Colors.white),
                          ),
                          Padding(
                            padding: EdgeInsets.symmetric(horizontal: 2.w),
                            child: Icon(
                              Icons.arrow_forward,
                              color: Colors.white,
                              size: 25.r,
                            ),
                          )
                        ],
                      ),
                    ),
                  ),
                )
              : Positioned(
                  top: 360.h,
                  left: 135.w,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primaryButtonColor,
                        shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(100.r),
                      ),
                    ),
// Change color if last page
                    onPressed: onPressed,
                    child: const Text(
                      'Get Started',
                      style: TextStyle(color: Colors.white),
                    ),
                  ),
                ),
          Positioned(
            top: 0.5.sh,
            left: 0.8.sw,
            child: GestureDetector(
              onTap: () {
                Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (context) => const CombinedSignUpScreen(),
                  ),
                );
              },
              child: Text(
                'Skip',
                style: TextStyle(
                    color: const Color(0xff8080808c),
                    fontSize: 20.sp,
                    fontWeight: FontWeight.w500),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class PageData {
  final String image;
  final String title;
  final String description;
  final String bottomImage;
  final String bottomVector;
  final bool vector;

  PageData({
    required this.bottomImage,
    required this.bottomVector,
    required this.vector,
    required this.image,
    required this.title,
    required this.description,
  });
}
