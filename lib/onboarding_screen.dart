import 'package:flutter/material.dart';
import 'dart:ui';
import 'package:smooth_page_indicator/smooth_page_indicator.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final PageController _controller = PageController();
  bool isLastPage = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0F111A), // ড্যাশবোর্ডের থিম কালার
      body: SafeArea(
        child: Column(
          children: [
            // লোগো সেকশন: বড় লোগো এবং ফিক্সড হাইট
            SizedBox(
              height: 180, // লোগোর জন্য বরাদ্দ জায়গা
              child: Center(
                child: Padding(
                  padding: const EdgeInsets.only(top: 20),
                  child: FittedBox(
                    fit: BoxFit.contain,
                    child: Image.asset(
                      'assets/logo_1.png',
                      width: 300,
                    ), // লোগোর সাইজ বাড়ানো হয়েছে
                  ),
                ),
              ),
            ),

            // পেজ ভিউ
            Expanded(
              child: PageView(
                controller: _controller,
                onPageChanged: (index) {
                  setState(() => isLastPage = (index == 2));
                },
                children: [
                  buildPage(
                    title: "একাডেমিক সবকিছু এক জায়গায়",
                    description:
                        "আপনার সেমিস্টার রুটিন, সিলেবাস এবং পড়াশোনার প্রয়োজনীয় সব ডকুমেন্ট এখন থাকবে আপনার হাতের মুঠোয়।",
                    image: "assets/onboarding_1.png",
                  ),
                  buildPage(
                    title: "ডিজিটাল ক্লাসরুম ও একাডেমিক আপডেট",
                    description:
                        "শিক্ষকদের সাথে সরাসরি যুক্ত থাকার পাশাপাশি আপনার ক্লাসের উপস্থিতির হার এবং পরীক্ষার মার্কস দেখে নিন।",
                    image: "assets/onboarding_2.png",
                  ),
                  buildPage(
                    title: "ক্লাসের সময় ও পরীক্ষার আপডেট",
                    description:
                        "পরীক্ষার তারিখ, কুইজ এবং ক্লাসের রুটিন পরিবর্তনসহ সব গুরুত্বপূর্ণ তথ্যের আপডেট পান নোটিফিকেশনের মাধ্যমে।",
                    image: "assets/onboarding_3.png",
                  ),
                ],
              ),
            ),

            // ইন্ডিকেটর
            SmoothPageIndicator(
              controller: _controller,
              count: 3,
              effect: ExpandingDotsEffect(
                activeDotColor: Colors.blueAccent,
                dotColor: Colors.white.withOpacity(0.2),
                dotHeight: 8,
                dotWidth: 8,
              ),
            ),
            const SizedBox(height: 40),

            // বাটন এরিয়া
            Padding(
              padding: const EdgeInsets.fromLTRB(30, 0, 30, 50),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  TextButton(
                    onPressed: () =>
                        Navigator.pushReplacementNamed(context, '/login'),
                    child: const Text(
                      "Skip",
                      style: TextStyle(color: Colors.white54, fontSize: 16),
                    ),
                  ),
                  ElevatedButton(
                    onPressed: () {
                      if (isLastPage) {
                        Navigator.pushReplacementNamed(context, '/login');
                      } else {
                        _controller.nextPage(
                          duration: const Duration(milliseconds: 300),
                          curve: Curves.easeInOut,
                        );
                      }
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.blueAccent,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 30,
                        vertical: 15,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(15),
                      ),
                    ),
                    child: Text(isLastPage ? "Get Started" : "Next"),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget buildPage({
    required String title,
    required String description,
    required String image,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 30),
      child: Column(
        children: [
          Expanded(child: Image.asset(image, fit: BoxFit.contain)),
          const SizedBox(height: 40),

          // গ্লাস ইফেক্ট বক্স
          ClipRRect(
            borderRadius: BorderRadius.circular(25),
            child: BackdropFilter(
              filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
              child: Container(
                padding: const EdgeInsets.all(25),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.05),
                  borderRadius: BorderRadius.circular(25),
                  border: Border.all(color: Colors.white.withOpacity(0.1)),
                ),
                child: Column(
                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 15),
                    Text(
                      description,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontSize: 15,
                        color: Colors.white70,
                        height: 1.5,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(height: 20),
        ],
      ),
    );
  }
}
