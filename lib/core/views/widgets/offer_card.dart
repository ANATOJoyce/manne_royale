import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:manne_royale/core/utils/app_colors.dart';

class OfferCard extends StatelessWidget {
  final String image;
  final Color color;
  final String title;
  final String description;
  final String price;
  final String bonus;
  final bool premium;
  final VoidCallback onTap;

  const OfferCard({
    super.key,
    required this.image,
    required this.color,
    required this.title,
    required this.description,
    required this.price,
    required this.bonus,
    this.premium = false,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        height: 100,
        decoration: BoxDecoration(
          color: AppColors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: AppColors.border),
        ),
        clipBehavior: Clip.antiAlias,
        child: Row(
          children: [
            Expanded(
              flex: 5,
              child: Image.asset(
                image,
                width: double.infinity,
                height: double.infinity,
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) {
                  return Container(
                    color: color.withValues(alpha: 0.15),
                    child: const Icon(
                      Icons.restaurant,
                      color: AppColors.olive,
                      size: 35,
                    ),
                  );
                },
              ),
            ),

            Expanded(
              flex: 5,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 8),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            title,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: GoogleFonts.poppins(
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                              color: AppColors.ink,
                            ),
                          ),
                        ),
                        if (premium)
                          Text(
                            'Premium',
                            style: GoogleFonts.poppins(
                              fontSize: 10,
                              color: AppColors.olive,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                      ],
                    ),

                    const SizedBox(height: 5),
                    //DESCRIPTION
                    Text(
                      description,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: GoogleFonts.poppins(
                        fontSize: 11,
                        height: 1.3,
                        color: AppColors.muted,
                      ),
                    ),

                    const Spacer(),
                    //PRIX
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Flexible(
                          child: Text(
                            price,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: GoogleFonts.poppins(
                              fontSize: 16,
                              fontWeight: FontWeight.w700,
                              color: AppColors.ink,
                            ),
                          ),
                        ),
                        Flexible(
                          child: Text(
                            bonus,
                            maxLines: 1,
                            textAlign: TextAlign.end,
                            overflow: TextOverflow.ellipsis,
                            style: GoogleFonts.poppins(
                              fontSize: 11,
                              color: AppColors.red,
                              fontWeight: FontWeight.w400,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
