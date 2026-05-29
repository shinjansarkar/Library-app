import 'dart:io';
import 'package:flutter/material.dart';
import '../models/book.dart';
import '../utils/constants.dart';

class BookCoverWidget extends StatelessWidget {
  final Book book;
  final double width;
  final double height;
  final double borderRadius;
  final bool showText;

  const BookCoverWidget({
    super.key,
    required this.book,
    required this.width,
    required this.height,
    this.borderRadius = 8.0,
    this.showText = true,
  });

  @override
  Widget build(BuildContext context) {
    final hasCustomImage = book.coverImagePath != null && book.coverImagePath!.isNotEmpty;
    final imageFile = hasCustomImage ? File(book.coverImagePath!) : null;
    final exists = imageFile != null && imageFile.existsSync();

    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(borderRadius),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.15),
            blurRadius: 6,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(borderRadius),
        child: exists
            ? Image.file(
                imageFile,
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) => _buildGradientCover(),
              )
            : _buildGradientCover(),
      ),
    );
  }

  Widget _buildGradientCover() {
    final gradient = AppColors.bookGradients[book.coverColorIndex % AppColors.bookGradients.length];
    final initials = book.name.trim().isNotEmpty
        ? book.name.trim().split(' ').map((e) => e[0]).take(2).join('').toUpperCase()
        : 'BK';

    return Container(
      decoration: BoxDecoration(
        gradient: gradient,
      ),
      child: Stack(
        children: [
          // Elegant Book Spine/Texture overlay
          Positioned(
            left: 0,
            top: 0,
            bottom: 0,
            width: width * 0.08,
            child: Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    Colors.black.withOpacity(0.25),
                    Colors.black.withOpacity(0.0),
                    Colors.white.withOpacity(0.1),
                    Colors.black.withOpacity(0.15),
                  ],
                  stops: const [0.0, 0.3, 0.7, 1.0],
                ),
              ),
            ),
          ),
          // Cover Typography
          if (showText)
            Padding(
              padding: EdgeInsets.symmetric(
                horizontal: width * 0.12,
                vertical: height * 0.1,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  // Book category chip style text
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.15),
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: Text(
                      book.category.toUpperCase(),
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: width * 0.07,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 0.5,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  // Large Title Initials or Icon
                  Center(
                    child: Container(
                      width: width * 0.45,
                      height: width * 0.45,
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.12),
                        shape: BoxShape.circle,
                      ),
                      alignment: Alignment.center,
                      child: Text(
                        initials,
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: width * 0.18,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 1,
                        ),
                      ),
                    ),
                  ),
                  // Title and Author
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        book.name,
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: width * 0.09,
                          fontWeight: FontWeight.bold,
                          height: 1.1,
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 2),
                      Text(
                        book.writer,
                        style: TextStyle(
                          color: Colors.white.withOpacity(0.75),
                          fontSize: width * 0.08,
                          fontStyle: FontStyle.italic,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
