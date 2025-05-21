import 'package:carousel_slider/carousel_slider.dart';
import 'package:flutter/material.dart';

class AdBanner extends StatelessWidget {
  const AdBanner({super.key});

  @override
  Widget build(BuildContext context) {
    final List<String> imagePaths = [
      './assets/images/ca556c8f249545f65b819694c1f275ae.jpg',
      './assets/images/ca556c8f249545f65b819694c1f275ae.jpg',
      './assets/images/ca556c8f249545f65b819694c1f275ae.jpg',
      './assets/images/ca556c8f249545f65b819694c1f275ae.jpg',
      './assets/images/ca556c8f249545f65b819694c1f275ae.jpg',
      './assets/images/ca556c8f249545f65b819694c1f275ae.jpg',
    ];

    return Container(
      color: Colors.grey[100], // Light background color matching dashboard
      padding: const EdgeInsets.symmetric(vertical: 16.0),
      child: CarouselSlider(
        items: imagePaths.map((path) {
          return Container(
            margin: const EdgeInsets.all(6.0),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(8.0),
              image: DecorationImage(
                image: AssetImage(path),
                fit: BoxFit.cover,
              ),
            ),
          );
        }).toList(),
        options: CarouselOptions(
          height: 180.0,
          enlargeCenterPage: true,
          autoPlay: true,
          aspectRatio: 16 / 9,
          autoPlayCurve: Curves.fastOutSlowIn,
          enableInfiniteScroll: true,
          autoPlayAnimationDuration: const Duration(milliseconds: 800),
          viewportFraction: 0.8,
        ),
      ),
    );
  }
}