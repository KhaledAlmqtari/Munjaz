import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../../core/theme/tokens/app_colors.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/munjiz_bottom_nav_bar.dart';
import '../../../../core/widgets/status_chip.dart';
import '../../../../core/widgets/state_views.dart';
import '../controllers/agent_workspace_controller.dart';

class AgentsWorkspacePage extends GetView<AgentsWorkspaceController> {
  const AgentsWorkspacePage({super.key});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final aiPurple = isDark ? AppColors.aiPurpleDark : AppColors.aiPurpleLight;

    return Scaffold(
      backgroundColor: isDark ? AppColors.darkBackground : AppColors.lightBackground,
      appBar: AppBar(
        title: const Text('ساحة الوكلاء الذكية (AI Workspace)'),
      ),
      bottomNavigationBar: const MunjizBottomNavBar(),
      body: SafeArea(
        child: Obx(() {
          if (controller.isLoading.value) {
            return const LoadingView(message: 'جاري تشغيل منسق الوكلاء الذكي...');
          }

          return Padding(
            padding: const EdgeInsets.all(20.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Orchestrator Card
                AppCard(
                  color: isDark ? AppColors.darkElevatedSurface : AppColors.lightSecondarySurface,
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: aiPurple.withValues(alpha: 0.15),
                          shape: BoxShape.circle,
                        ),
                        child: Icon(Icons.hub_rounded, color: aiPurple, size: 28),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'AI Orchestrator • المنسق الرئيسي',
                              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w900, color: aiPurple),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              'يدير تسلسل الوكلاء الخمسة بالترتيب المنصوص عليه ويوثق النتائج في PostgreSQL.',
                              style: TextStyle(fontSize: 12, color: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 18),
                Text(
                  'سلسلة الوكلاء المتخصصين',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: isDark ? AppColors.darkTextPrimary : AppColors.lightTextPrimary),
                ),
                const SizedBox(height: 10),

                Expanded(
                  child: ListView(
                    children: [
                      _agentCard('1. Requirements Agent (وكيل المتطلبات)', 'استخراج المتطلبات الوظيفية وغير الوظيفية وحل التناقضات', Icons.assignment_turned_in_outlined, isDark),
                      _agentCard('2. Planning Agent (وكيل التخطيط)', 'تقسيم المشروع إلى مراحل ومهام وتحديد معايير القبول', Icons.alt_route_rounded, isDark),
                      _agentCard('3. Estimation Agent (وكيل التقدير)', 'حساب ساعات العمل والتكلفة والمدة وفق معادلات دقيقة', Icons.calculate_outlined, isDark),
                      _agentCard('4. Matching Agent (وكيل المطابقة)', 'ترشيح المستقلين وتحديد نسب التوافق وفجوات المهارات', Icons.people_alt_outlined, isDark),
                      _agentCard('5. Quality Agent (وكيل الجودة)', 'فحص اكتمال الخطة وتغطية المتطلبات الحرجة وإصدار تقرير PASS', Icons.verified_outlined, isDark),
                    ],
                  ),
                ),

                const SizedBox(height: 14),
                AppButton(
                  text: 'استعراض تقرير التحليل واعتماد النتائج',
                  icon: Icons.arrow_forward_rounded,
                  onPressed: controller.proceedToReport,
                ),
              ],
            ),
          );
        }),
      ),
    );
  }

  Widget _agentCard(String title, String desc, IconData icon, bool isDark) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10.0),
      child: AppCard(
        padding: const EdgeInsets.all(14),
        child: Row(
          children: [
            Icon(icon, size: 24, color: isDark ? AppColors.darkCopper : AppColors.lightCopper),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: TextStyle(fontSize: 14, fontWeight: FontWeight.w800, color: isDark ? AppColors.darkTextPrimary : AppColors.lightTextPrimary)),
                  const SizedBox(height: 2),
                  Text(desc, style: TextStyle(fontSize: 11.5, color: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary)),
                ],
              ),
            ),
            const StatusChip(label: 'جاهز', type: StatusChipType.success),
          ],
        ),
      ),
    );
  }
}
