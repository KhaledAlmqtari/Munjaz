import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../../core/theme/tokens/app_colors.dart';
import '../../../../core/theme/tokens/app_radii.dart';
import '../../../../core/theme/tokens/app_spacing.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/responsive_scaffold.dart';
import '../controllers/freelancer_details_controller.dart';

class FreelancerDetailsPage extends GetView<FreelancerDetailsController> {
  const FreelancerDetailsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return ResponsiveScaffold(
      title: 'الملف المهني للمستقل',
      body: Obx(() {
        final profile = controller.freelancer.value;
        if (profile == null) {
          return const Center(child: CircularProgressIndicator());
        }
        return SingleChildScrollView(
          padding: const EdgeInsets.all(AppSpacing.md),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header Card
              AppCard(
                glow: true,
                child: Column(
                  children: [
                    Center(
                      child: Stack(
                        children: [
                          CircleAvatar(
                            radius: 40,
                            backgroundColor: AppColors.primaryCopper.withAlpha(30),
                            child: Text(
                              profile.name.isNotEmpty ? profile.name[0] : 'U',
                              style: const TextStyle(fontSize: 32, fontWeight: FontWeight.bold, color: AppColors.primaryCopper),
                            ),
                          ),
                          Positioned(
                            bottom: 0,
                            right: 0,
                            child: Container(
                              padding: const EdgeInsets.all(4),
                              decoration: const BoxDecoration(
                                color: AppColors.successGreen,
                                shape: BoxShape.circle,
                              ),
                              child: const Icon(Icons.check, size: 12, color: Colors.white),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    Text(profile.name, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
                    const SizedBox(height: 2),
                    Text(profile.title, style: TextStyle(fontSize: 13, color: Theme.of(context).textTheme.bodySmall?.color)),
                    const SizedBox(height: AppSpacing.sm),
                    Wrap(
                      alignment: WrapAlignment.center,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      spacing: 12,
                      runSpacing: 4,
                      children: [
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(Icons.star, size: 16, color: AppColors.warningAmber),
                            const SizedBox(width: 4),
                            Text('${profile.rating}', style: const TextStyle(fontWeight: FontWeight.bold)),
                            const SizedBox(width: 4),
                            Text('(${profile.completedProjects} مشروع ناجح)', style: const TextStyle(fontSize: 12, color: Colors.grey)),
                          ],
                        ),
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(Icons.schedule, size: 16, color: AppColors.infoBlue),
                            const SizedBox(width: 4),
                            Text('${profile.onTimeDeliveryRate}% التزام', style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
                          ],
                        ),
                      ],
                    ),
                    const Divider(height: 24),
                    Row(
                      children: [
                        Expanded(child: _StatItem(label: 'سعر الساعة', value: '${profile.hourlyRate.toStringAsFixed(0)} \$')),
                        Expanded(child: _StatItem(label: 'سنوات الخبرة', value: '${profile.yearsOfExperience} سنوات')),
                        Expanded(child: _StatItem(label: 'جاهزية البدء', value: profile.availability ? 'فورية' : 'مشغول')),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.lg),

              // Bio
              const Text('نبذة مهنية', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
              const SizedBox(height: AppSpacing.xs),
              AppCard(
                child: Text(
                  profile.bio,
                  style: TextStyle(fontSize: 13, height: 1.5, color: Theme.of(context).textTheme.bodyMedium?.color),
                ),
              ),
              const SizedBox(height: AppSpacing.lg),

              // Skills
              const Text('المهارات والتقنيات المتقنة', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
              const SizedBox(height: AppSpacing.xs),
              AppCard(
                child: Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: profile.skills.map((skill) {
                    return Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                      decoration: BoxDecoration(
                        color: AppColors.primaryCopper.withAlpha(20),
                        borderRadius: AppRadii.full,
                        border: Border.all(color: AppColors.primaryCopper.withAlpha(40)),
                      ),
                      child: Text(
                        skill,
                        style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: AppColors.primaryCopper),
                      ),
                    );
                  }).toList(),
                ),
              ),
              const SizedBox(height: AppSpacing.lg),

              // Verified Portfolio Highlights
              const Text('أبرز الأعمال الموثقة', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
              const SizedBox(height: AppSpacing.xs),
              AppCard(
                child: Column(
                  children: [
                    _PortfolioTile(
                      title: 'تطبيق تجارة إلكترونية متعدد المتاجر',
                      category: 'Flutter + Node.js',
                      completedDate: 'قبل شهرين',
                      rating: 5.0,
                    ),
                    const Divider(height: 16),
                    _PortfolioTile(
                      title: 'منصة حجوزات وخدمات لوجستية',
                      category: 'Mobile App + Admin Dashboard',
                      completedDate: 'قبل 4 أشهر',
                      rating: 4.9,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.xl),

              // Action Buttons
              Row(
                children: [
                  Expanded(
                    child: AppButton(
                      text: 'مراسلة خاصة',
                      type: ButtonType.secondary,
                      icon: Icons.chat_bubble_outline,
                      onPressed: () {
                        controller.openChatWithFreelancer();
                      },
                    ),
                  ),
                  const SizedBox(width: AppSpacing.md),
                  Expanded(
                    child: AppButton(
                      text: 'اختيار وتعيين للمشروع',
                      type: ButtonType.primary,
                      icon: Icons.check_circle_outline,
                      onPressed: () {
                        controller.hireFreelancer();
                      },
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.md),
            ],
          ),
        );
      }),
    );
  }
}

class _StatItem extends StatelessWidget {
  final String label;
  final String value;

  const _StatItem({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(value, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: AppColors.primaryCopper)),
        const SizedBox(height: 2),
        Text(label, style: const TextStyle(fontSize: 11, color: Colors.grey)),
      ],
    );
  }
}

class _PortfolioTile extends StatelessWidget {
  final String title;
  final String category;
  final String completedDate;
  final double rating;

  const _PortfolioTile({
    required this.title,
    required this.category,
    required this.completedDate,
    required this.rating,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 44,
          height: 44,
          decoration: BoxDecoration(
            color: AppColors.oliveGreen.withAlpha(20),
            borderRadius: AppRadii.sm,
          ),
          child: const Icon(Icons.code_outlined, color: AppColors.oliveGreen),
        ),
        const SizedBox(width: AppSpacing.md),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
              const SizedBox(height: 2),
              Text('$category • $completedDate', style: const TextStyle(fontSize: 11, color: Colors.grey)),
            ],
          ),
        ),
        Row(
          children: [
            const Icon(Icons.star, size: 14, color: AppColors.warningAmber),
            const SizedBox(width: 2),
            Text('$rating', style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
          ],
        ),
      ],
    );
  }
}
