import 'package:flutter/material.dart';
import '../models/product.dart';
import '../constants/colors.dart';

class PlantCard extends StatelessWidget {
  final Plant plant;
  final VoidCallback? onScheduleTap;

  const PlantCard({
    Key? key,
    required this.plant,
    this.onScheduleTap,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: ExploreSection.cardBackground,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: ExploreSection.cardBorder,
          width: 1,
        ),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(
                      plant.name,
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w600,
                        color: ExploreSection.textPrimary,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: ExploreSection.lightGreen,
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: Text(
                        plant.size,
                        style: const TextStyle(
                          fontSize: 12,
                          color: ExploreSection.textSecondary,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  plant.description,
                  style: const TextStyle(
                    fontSize: 14,
                    color: ExploreSection.textSecondary,
                    height: 1.4,
                  ),
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    const Text(
                      'Schedule',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                        color: ExploreSection.textPrimary,
                      ),
                    ),
                    const SizedBox(width: 8),
                    InkWell(
                      onTap: onScheduleTap,
                      borderRadius: BorderRadius.circular(4),
                      child: Container(
                        width: 24,
                        height: 24,
                        decoration: BoxDecoration(
                          color: ExploreSection.scheduleButtonBackground,
                          border: Border.all(
                            color: ExploreSection.scheduleButtonBorder,
                            width: 1,
                          ),
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: const Icon(
                          Icons.add,
                          size: 16,
                          color: ExploreSection.primaryGreen,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(width: 16),
          Container(
            width: 80,
            height: 80,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(8),
              color: Colors.grey[100],
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: Image.asset(
                plant.imagePath,
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) {
                  return Container(
                    decoration: BoxDecoration(
                      color: AppColors.lightGreen,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: const Icon(
                      Icons.eco,
                      size: 40,
                      color: AppColors.primaryGreen,
                    ),
                  );
                },
              ),
            ),
          ),
        ],
      ),
    );
  }
}