import 'dart:convert';
import '../storage/local_preferences.dart';

/// ProjectIdeaAnalyzer - محرك التحليل الذكي المبني على فكرة المشروع الفعلية
///
/// يقرأ عنوان المشروع، الوصف، المجال، نوع المنصة، الملاحظات، الميزانية، الموعد،
/// وإجابات الأسئلة التوضيحية ليولّد تحليلاً مخصصاً بالكامل لفكرة المستخدم:
/// - أسئلة توضيحية مرتبطة بمجال وفكرة المشروع
/// - متطلبات وظيفية وغير وظيفية مستخرجة من الوصف الفعلي
/// - خطة تنفيذ ومراحل ومهام مخصصة للمشروع
/// - تقدير مالي وزمني محسوب من الميزانية والموعد وعدد المتطلبات
/// - ترشيح مستقلين بمهارات مطابقة لنوع المنصة والمجال
class ProjectIdeaAnalyzer {
  static String _contextKey(String projectId) => 'project_analysis_ctx_$projectId';

  /// حفظ سياق المشروع عند إنشائه أو تحديثه
  static Future<void> saveProjectContext(
    String projectId,
    Map<String, dynamic> contextData,
  ) async {
    final existing = getProjectContext(projectId) ?? {};
    final merged = <String, dynamic>{...existing, ...contextData};
    await LocalPreferences.setString(_contextKey(projectId), jsonEncode(merged));
  }

  /// استرجاع سياق المشروع المحفوظ
  static Map<String, dynamic>? getProjectContext(String projectId) {
    final raw = LocalPreferences.getString(_contextKey(projectId));
    if (raw != null && raw.isNotEmpty) {
      try {
        return Map<String, dynamic>.from(jsonDecode(raw) as Map);
      } catch (_) {}
    }

    // محاولة البحث في المشاريع المحفوظة محلياً
    final projects = LocalPreferences.getLocalProjects();
    for (final p in projects) {
      if (p['id']?.toString() == projectId) {
        return p;
      }
    }
    return null;
  }

  /// استخراج الميزات والسمات من نص الفكرة الفعلي
  static List<_DetectedFeature> _detectFeatures(Map<String, dynamic> ctx) {
    final title = (ctx['title'] ?? 'المشروع').toString();
    final desc = (ctx['description'] ?? '').toString();
    final notes = (ctx['notes'] ?? '').toString();
    final category = (ctx['category'] ?? '').toString();
    final text = '$title $desc $notes $category'.toLowerCase();

    final features = <_DetectedFeature>[];

    bool hasAny(List<String> keys) => keys.any((k) => text.contains(k));

    if (hasAny(['دفع', 'متجر', 'تجارة', 'شراء', 'سلة', 'طلب', 'بيع', 'منتج', 'فاتورة', 'payment', 'shop', 'store', 'cart', 'ecommerce'])) {
      features.add(_DetectedFeature(
        code: 'COMMERCE',
        title: 'إدارة المنتجات والطلبات والدفع الإلكتروني',
        detail: 'بناء سلة المشتريات، تتبع الطلبات، وربط بوابات الدفع الإلكتروني وإصدار الفواتير لمشروع "$title".',
        hours: 28,
        critical: true,
        skill: 'Payment Gateway & E-Commerce',
      ));
    }

    if (hasAny(['حجز', 'موعد', 'مواعيد', 'عيادة', 'طبيب', 'مريض', 'صحة', 'مستشفى', 'فندق', 'مطعم', 'booking', 'appointment', 'clinic'])) {
      features.add(_DetectedFeature(
        code: 'BOOKING',
        title: 'نظام الحجوزات وجدولة المواعيد الذكي',
        detail: 'إدارة الأوقات المتاحة، تأكيد الحجوزات، ومنع التعارض الزمني مع تذكيرات تلقائية في "$title".',
        hours: 24,
        critical: true,
        skill: 'Scheduling & Calendar Systems',
      ));
    }

    if (hasAny(['عقار', 'عقارات', 'شقة', 'شقق', 'إيجار', 'مستأجر', 'أرض', 'real estate', 'property'])) {
      features.add(_DetectedFeature(
        code: 'REALESTATE',
        title: 'إدارة الوحدات العقارية والعقود والتحصيل',
        detail: 'فهرسة العقارات، توثيق عقود الإيجار، ومتابعة الدفعات والتنبيهات في "$title".',
        hours: 26,
        critical: true,
        skill: 'Property Management & CRM',
      ));
    }

    if (hasAny(['تعليم', 'دورة', 'دورات', 'طالب', 'طلاب', 'مدرسة', 'جامعة', 'درس', 'اختبار', 'course', 'learning', 'education'])) {
      features.add(_DetectedFeature(
        code: 'ELEARNING',
        title: 'إدارة المحتوى التعليمي والاختبارات والشهادات',
        detail: 'عرض الدروس التفاعلية، تقييم الطلاب عبر اختبارات آلية، وتتبع نسبة الإنجاز في "$title".',
        hours: 26,
        critical: true,
        skill: 'LMS & Interactive Media',
      ));
    }

    if (hasAny(['توصيل', 'سائق', 'خريطة', 'خرائط', 'تتبع', 'موقع', 'شحن', 'gps', 'delivery', 'map', 'tracking'])) {
      features.add(_DetectedFeature(
        code: 'TRACKING',
        title: 'التتبع الجغرافي اللحظي وإدارة التوصيل',
        detail: 'ربط الخرائط وتحديد المواقع GPS وتوزيع المهام وتتبع المسار مباشرة داخل "$title".',
        hours: 24,
        critical: true,
        skill: 'Google Maps & Geolocation',
      ));
    }

    if (hasAny(['ذكاء', 'اصطناعي', 'تحليل', 'توصية', 'بوت', 'ai', 'chatbot', 'ml', 'llm'])) {
      features.add(_DetectedFeature(
        code: 'AI_CORE',
        title: 'محرك التحليل والتوصيات بالذكاء الاصطناعي',
        detail: 'دمج نماذج الذكاء الاصطناعي لمعالجة البيانات وتوليد نتائج وتوصيات ذكية في "$title".',
        hours: 30,
        critical: true,
        skill: 'AI / LLM Integration',
      ));
    }

    if (hasAny(['دردشة', 'محادثة', 'تواصل', 'رسائل', 'إشعار', 'تنبيه', 'chat', 'message', 'notification'])) {
      features.add(_DetectedFeature(
        code: 'COMMS',
        title: 'نظام المحادثات الفورية والإشعارات',
        detail: 'توفير قناة تواصل فورية بين المستخدمين مع إشعارات لحظية لحالات العمل في "$title".',
        hours: 18,
        critical: false,
        skill: 'WebSockets & Push Notifications',
      ));
    }

    if (hasAny(['إدارة', 'لوحة', 'تقارير', 'موظف', 'صلاحيات', 'مستخدم', 'admin', 'dashboard', 'report', 'hr'])) {
      features.add(_DetectedFeature(
        code: 'ADMIN_BI',
        title: 'لوحة التحكم والتقارير وإدارة الصلاحيات',
        detail: 'بناء لوحة تحكم شاملة للمشرفين مع تقارير إحصائية وتصدير البيانات وإدارة الأدوار في "$title".',
        hours: 22,
        critical: false,
        skill: 'Admin Dashboard & Analytics',
      ));
    }

    // استخراج ميزة مخصصة من نص وصف المستخدم نفسه حتى لو كانت الفكرة فريدة تماماً
    final cleanSentences = desc
        .split(RegExp(r'[.\n،؛]+'))
        .map((s) => s.trim())
        .where((s) => s.length >= 10)
        .toList();

    if (cleanSentences.isNotEmpty) {
      final primaryIdeaSnippet = cleanSentences.first.length > 90
          ? '${cleanSentences.first.substring(0, 90)}...'
          : cleanSentences.first;
      features.insert(
        0,
        _DetectedFeature(
          code: 'CORE_IDEA',
          title: 'النواة الوظيفية الأساسية لمشروع "$title"',
          detail: 'تنفيذ الفكرة المحورية الموصوفة: "$primaryIdeaSnippet".',
          hours: 24,
          critical: true,
          skill: (ctx['project_type'] ?? 'Full-Stack').toString(),
        ),
      );
    }

    // ضمان وجود إدارة الحسابات والأمان كمتطلب أساسي لأي مشروع
    features.add(_DetectedFeature(
      code: 'AUTH_SECURITY',
      title: 'نظام المصادقة وحماية الحسابات في "$title"',
      detail: 'تسجيل الدخول، إنشاء الحساب، استعادة كلمة المرور عبر OTP، وتشفير الجلسات.',
      hours: 14,
      critical: true,
      skill: 'Auth & Security',
    ));

    if (features.length < 3) {
      features.add(_DetectedFeature(
        code: 'UX_FLOW',
        title: 'واجهة المستخدم وتجربة الاستخدام المخصصة لـ "$title"',
        detail: 'تصميم وتنفيذ شاشات متجاوبة تدعم الوضعين الفاتح والداكن باللغة العربية (RTL) في مجال $category.',
        hours: 20,
        critical: false,
        skill: 'UI/UX & Responsive Design',
      ));
    }

    return features;
  }

  /// توليد الأسئلة التوضيحية بناءً على فكرة المشروع ومجاله
  static List<Map<String, dynamic>> generateClarificationQuestions(String projectId) {
    final ctx = getProjectContext(projectId) ?? {};
    final title = (ctx['title'] ?? 'مشروعك').toString();
    final category = (ctx['category'] ?? 'تطبيقات الجوال').toString();
    final projectType = (ctx['project_type'] ?? 'تطبيق جوال Flutter').toString();
    final features = _detectFeatures(ctx);
    final hasCommerce = features.any((f) => f.code == 'COMMERCE');
    final hasBooking = features.any((f) => f.code == 'BOOKING');
    final hasTracking = features.any((f) => f.code == 'TRACKING');

    final questions = <Map<String, dynamic>>[
      {
        'id': 'q1',
        'question': 'ما هي الأولوية الرئيسية عند إطلاق "$title" في نسخته الأولى (MVP)؟',
        'options': [
          'إطلاق الوظيفة الأساسية بسرعة ثم التوسع تدريجياً',
          'إطلاق شامل بجميع الميزات المذكورة في الوصف من اليوم الأول',
          'التركيز على لوحة التحكم والتقارير أولاً قبل تطبيق المستخدمين',
        ],
      },
      {
        'id': 'q2',
        'question': 'بالنسبة لمنصة التنفيذ ($projectType) في مجال $category، ما هي الفئة المستهدفة؟',
        'options': [
          'المستخدمون عبر الهواتف الذكية (Android و iOS) بشكل أساسي',
          'استخدام مزدوج عبر الجوال ولوحة تحكم الويب للإدارة',
          'تطبيق داخلي لفريق العمل والمؤسسة عبر الويب والجوال',
        ],
      },
    ];

    if (hasCommerce) {
      questions.add({
        'id': 'q3',
        'question': 'كيف تفضّل إتمام عمليات الدفع المالي في "$title"؟',
        'options': [
          'بوابات الدفع الإلكتروني (بطاقات بنكية / Apple Pay / مدى)',
          'الدفع عند الاستلام والتحويل البنكي اليدوي',
          'دعم الخيارين معاً مع إصدار فواتير تلقائية',
        ],
      });
    } else if (hasBooking) {
      questions.add({
        'id': 'q3',
        'question': 'كيف ترغب في إدارة وتأكيد المواعيد داخل "$title"؟',
        'options': [
          'حجز فوري تلقائي مع إشعار تذكير قبل الموعد',
          'حجز يتطلب موافقة المشرف/مقدم الخدمة قبل التأكيد',
          'دعم الحجز الفوري وإمكانية إعادة الجدولة والإلغاء',
        ],
      });
    } else if (hasTracking) {
      questions.add({
        'id': 'q3',
        'question': 'ما مستوى التتبع الجغرافي المطلوب في "$title"؟',
        'options': [
          'تتبع لحظي حي على الخريطة (Live GPS)',
          'تحديد الموقع عند إنشاء الطلب وتحديث الحالة يدوياً',
          'تتبع حي مع إشعارات عند الاقتراب من الوجهة',
        ],
      });
    } else {
      questions.add({
        'id': 'q3',
        'question': 'ما هي مستويات الصلاحيات والأدوار المطلوبة في "$title"؟',
        'options': [
          'مستخدم عادي ومشرف عام فقط',
          'عدة أدوار (عميل، مقدم خدمة، مشرف نظام)',
          'نظام صلاحيات مرن وقابل للتخصيص لكل فريق',
        ],
      });
    }

    questions.add({
      'id': 'q4',
      'question': 'هل يحتاج "$title" إلى تكامل مع أنظمة خارجية أو واجهات برمجية (APIs)؟',
      'options': [
        'لا، نظام متكامل مستقل بقاعدة بياناته الخاصة',
        'نعم، ربط مع خدمات إشعارات/رسائل SMS أو بريد إلكتروني',
        'نعم، ربط مع أنظمة خارجية متعددة (ERP / بوابات دفع / خرائط)',
      ],
    });

    return questions;
  }

  /// توليد تقرير المتطلبات الوظيفية وغير الوظيفية بناءً على الفكرة + الإجابات
  static List<Map<String, dynamic>> generateRequirements(String projectId) {
    final ctx = getProjectContext(projectId) ?? {};
    final title = (ctx['title'] ?? 'المشروع').toString();
    final notes = (ctx['notes'] ?? '').toString().trim();
    final projectType = (ctx['project_type'] ?? 'تطبيق جوال').toString();
    final answers = (ctx['answers'] is Map)
        ? Map<String, dynamic>.from(ctx['answers'] as Map)
        : <String, dynamic>{};

    final features = _detectFeatures(ctx);
    final reqs = <Map<String, dynamic>>[];

    for (var i = 0; i < features.length; i++) {
      final f = features[i];
      reqs.add({
        'code': 'REQ-${(i + 1).toString().padLeft(3, '0')}',
        'type': 'functional',
        'is_critical': f.critical,
        'title': f.title,
        'description': f.detail,
      });
    }

    // إضافة متطلب مبني على إجابات المستخدم في الأسئلة التوضيحية إذا وُجدت
    if (answers.isNotEmpty) {
      final answerSummary = answers.values.take(3).join(' • ');
      reqs.add({
        'code': 'REQ-${(reqs.length + 1).toString().padLeft(3, '0')}',
        'type': 'functional',
        'is_critical': true,
        'title': 'تخصيصات النطاق المعتمدة من إجاباتك لمشروع "$title"',
        'description': 'الالتزام بالخيارات المحددة: $answerSummary.',
      });
    }

    // إضافة متطلب من الملاحظات الخاصة إذا كتبها المستخدم
    if (notes.isNotEmpty) {
      reqs.add({
        'code': 'REQ-${(reqs.length + 1).toString().padLeft(3, '0')}',
        'type': 'functional',
        'is_critical': false,
        'title': 'القيود والملاحظات التقنية المحددة',
        'description': 'تطبيق المتطلبات الخاصة المذكورة: "$notes".',
      });
    }

    // متطلبات غير وظيفية مرتبطة بنوع المنصة
    reqs.addAll([
      {
        'code': 'NFR-001',
        'type': 'non_functional',
        'is_critical': true,
        'title': 'الأمان وحماية البيانات لمشروع "$title"',
        'description': 'تشفير كلمات المرور والاتصالات (TLS/HTTPS) وحماية بيانات المستخدمين وفق أفضل المعايير.',
      },
      {
        'code': 'NFR-002',
        'type': 'non_functional',
        'is_critical': false,
        'title': 'الأداء وسرعة الاستجابة على منصة $projectType',
        'description': 'ضمان استجابة الواجهات بأقل من 300ms ودعم العمل السلس عبر الأجهزة المختلفة.',
      },
      {
        'code': 'NFR-003',
        'type': 'non_functional',
        'is_critical': false,
        'title': 'تجربة الاستخدام العربية (RTL) والوضع الليلي',
        'description': 'دعم كامل للغة العربية من اليمين لليسار مع الثيمين الفاتح والداكن.',
      },
    ]);

    return reqs;
  }

  /// توليد خطة تنفيذ ومراحل ومهام مخصصة لفكرة المشروع
  static List<Map<String, dynamic>> generatePlan(String projectId) {
    final ctx = getProjectContext(projectId) ?? {};
    final title = (ctx['title'] ?? 'المشروع').toString();
    final projectType = (ctx['project_type'] ?? 'تطبيق جوال').toString();
    final features = _detectFeatures(ctx);
    final totalDays = _computeTargetDays(ctx);

    final phase1Days = (totalDays * 0.22).round().clamp(3, 14);
    final phase2Days = (totalDays * 0.53).round().clamp(5, 30);
    final phase3Days = (totalDays - phase1Days - phase2Days).clamp(3, 14);

    final coreTasks = features.map((f) {
      return {
        'title': f.title,
        'estimated_hours': f.hours,
        'priority': f.critical ? 'حرجة' : 'عالية',
        'status': 'TODO',
      };
    }).toList();

    return [
      {
        'title': 'المرحلة 1: تحليل وتصميم بنية "$title"',
        'duration_days': phase1Days,
        'is_completed': false,
        'tasks': [
          {
            'title': 'توثيق متطلبات "$title" ونمذجة قاعدة البيانات',
            'estimated_hours': 12,
            'priority': 'حرجة',
            'status': 'IN_PROGRESS',
          },
          {
            'title': 'تصميم واجهات المستخدم (UI/UX) لمنصة $projectType',
            'estimated_hours': 16,
            'priority': 'عالية',
            'status': 'TODO',
          },
        ],
      },
      {
        'title': 'المرحلة 2: تطوير وبناء الميزات الأساسية لـ "$title"',
        'duration_days': phase2Days,
        'is_completed': false,
        'tasks': coreTasks,
      },
      {
        'title': 'المرحلة 3: فحص الجودة والاختبار وإطلاق "$title"',
        'duration_days': phase3Days,
        'is_completed': false,
        'tasks': [
          {
            'title': 'اختبار جميع مسارات العمل والتأكد من تغطية المتطلبات',
            'estimated_hours': 12,
            'priority': 'حرجة',
            'status': 'TODO',
          },
          {
            'title': 'اختبار الأمان والأداء وتسليم النسخة النهائية لـ "$title"',
            'estimated_hours': 10,
            'priority': 'عالية',
            'status': 'TODO',
          },
        ],
      },
    ];
  }

  /// حساب التقدير المالي والزمني بناءً على الميزانية والموعد والميزات المستخرجة
  static Map<String, dynamic> generateEstimate(String projectId) {
    final ctx = getProjectContext(projectId) ?? {};
    final features = _detectFeatures(ctx);

    final budgetMin = (ctx['budget_min'] as num?)?.toDouble() ?? 3000.0;
    final budgetMax = (ctx['budget_max'] as num?)?.toDouble() ?? 5000.0;

    final featureHours = features.fold<int>(0, (sum, f) => sum + f.hours);
    final totalHours = (featureHours + 50).clamp(60, 480);
    final totalDays = _computeTargetDays(ctx);

    // التقدير المالي يستند مباشرة لنطاق ميزانية المستخدم وتعقيد المتطلبات
    final complexityRatio = ((features.length - 2) / 6.0).clamp(0.25, 0.85);
    final estimatedCost = budgetMin + (budgetMax - budgetMin) * complexityRatio;
    final minCost = (estimatedCost * 0.85).clamp(budgetMin * 0.9, estimatedCost);

    return {
      'total_cost': estimatedCost.roundToDouble(),
      'min_cost': minCost.roundToDouble(),
      'total_hours': totalHours,
      'total_days': totalDays,
      'contingency_percent': features.length >= 5 ? 15 : 10,
    };
  }

  /// ترشيح مستقلين بمهارات مطابقة لفكرة المشروع ونوع المنصة والمجال
  static List<Map<String, dynamic>> generateMatches(String projectId) {
    final ctx = getProjectContext(projectId) ?? {};
    final title = (ctx['title'] ?? 'المشروع').toString();
    final category = (ctx['category'] ?? 'تطبيقات الجوال').toString();
    final projectType = (ctx['project_type'] ?? 'تطبيق جوال Flutter').toString();
    final features = _detectFeatures(ctx);
    final extractedSkills = features.map((f) => f.skill).toSet().take(4).toList();
    final estimate = generateEstimate(projectId);
    final hours = (estimate['total_hours'] as int?) ?? 140;
    final cost = (estimate['total_cost'] as double?) ?? 3500.0;
    final targetHourly = (cost / hours).clamp(18.0, 65.0).roundToDouble();

    final isWeb = projectType.contains('ويب') || category.contains('ويب');
    final isAi = projectType.contains('ذكاء') || category.contains('ذكاء');
    final isDesign = category.contains('تصميم');

    final primaryRoleTitle = isAi
        ? 'مهندس ذكاء اصطناعي وتكامل أنظمة'
        : isWeb
            ? 'مطور منصات ويب وواجهات برمجية متكاملة'
            : isDesign
                ? 'مصمم واجهات وتجربة مستخدم UI/UX أول'
                : 'مطور تطبيقات $projectType أول';

    return [
      {
        'freelancer_id': 'fl_01',
        'freelancer_name': 'أحمد محمود السالمي',
        'title': primaryRoleTitle,
        'overall_score': 0.95,
        'skills_score': 0.97,
        'experience_score': 0.90,
        'timeliness_score': 0.96,
        'rating': 4.9,
        'hourly_rate': targetHourly,
        'is_available': true,
        'skills': extractedSkills,
        'rationale':
            'تطابق عالٍ مع متطلبات "$title" في مجال $category مع خبرة في ${extractedSkills.take(2).join(' و')}.',
      },
      {
        'freelancer_id': 'fl_02',
        'freelancer_name': 'سارة أحمد المهندس',
        'title': 'مهندسة Full-Stack و$projectType',
        'overall_score': 0.89,
        'skills_score': 0.88,
        'experience_score': 0.91,
        'timeliness_score': 0.93,
        'rating': 4.8,
        'hourly_rate': (targetHourly + 5).clamp(20.0, 75.0),
        'is_available': true,
        'skills': extractedSkills,
        'rationale':
            'سجل مشاريع ناجح في $category مع التزام عالٍ بالمواعيد وجودة الكود.',
      },
      {
        'freelancer_id': 'fl_03',
        'freelancer_name': 'خالد عبدالله النبهاني',
        'title': 'متخصص $category وتكامل الـ APIs',
        'overall_score': 0.84,
        'skills_score': 0.86,
        'experience_score': 0.82,
        'timeliness_score': 0.88,
        'rating': 4.6,
        'hourly_rate': (targetHourly - 5).clamp(15.0, 55.0),
        'is_available': false,
        'skills': extractedSkills,
        'rationale':
            'سعر ساعة مناسب ضمن ميزانية "$title" وخبرة عملية في تنفيذ مشاريع مشابهة.',
      },
    ];
  }

  static int _computeTargetDays(Map<String, dynamic> ctx) {
    final deadlineStr = (ctx['deadline'] ?? '').toString().trim();
    if (deadlineStr.isNotEmpty) {
      final parsed = DateTime.tryParse(deadlineStr);
      if (parsed != null) {
        final diff = parsed.difference(DateTime.now()).inDays;
        if (diff > 5) {
          return diff.clamp(10, 180);
        }
      }
    }
    return 28;
  }
}

class _DetectedFeature {
  final String code;
  final String title;
  final String detail;
  final int hours;
  final bool critical;
  final String skill;

  _DetectedFeature({
    required this.code,
    required this.title,
    required this.detail,
    required this.hours,
    required this.critical,
    required this.skill,
  });
}
