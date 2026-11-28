# مشروع مُنجز MUNJIZ - التطبيق المتكامل والجاهز للتشغيل

> **منصة هندسية ذكية لإدارة دورة حياة المشاريع البرمجية بمساعدة 5 وكلاء ذكاء اصطناعي متخصصين، ونظام مطابقة دقيق، ومراقبة جودة آلية، ومساحات عمل تفاعلية.**

---

## 🏛️ المعمارية العامة للمشروع (System Architecture)

تم بناء المشروع بالكامل وفق أحدث المعايير البرمجية:
1. **Frontend**: تطبيق **Flutter** متكامل وفق معمارية **Clean Architecture** وإدارة الحالة وحقن الاعتماديات عبر **GetX**.
   - تطبيق كامل لكل الشاشات الثلاثين (30 شاشة) بدون أي شاشات فارغة أو قوالب وهمية.
   - دعم كامل للوضعين **الفاتح (Light Mode)** و**الداكن (Dark Mode)** وفق درجات الألوان الرسمية: درجات النحاسي والبيج الدافئ والفحم الليلي.
   - دعم أصيل للغة العربية واتجاه **RTL**.
   - تصميم مستوحى من لغة **iOS Human Interface Guidelines** (بطاقات ناعمة، تأثيرات Glow، زوايا Squircle، ومؤشرات حالة تفاعلية).
2. **Backend**: خادم فائق السرعة مبني بواسطة **FastAPI** و **SQLAlchemy 2.0**.
   - 19 جدولاً علائقياً في قاعدة بيانات **PostgreSQL 18** تغطي كافة الكيانات: المستخدمين، المشاريع، الإصدارات، المتطلبات، الأسئلة التوضيحية، المراحل، المهام، التقديرات، التوصيات، الرسائل، والمخرجات.
   - نظام حماية وإدارة جلسات وتشفير كلمات المرور.
3. **AI Orchestrator**: خط إنتاج متعدد الوكلاء يضم 5 وكلاء متخصصين:
   - **RequirementsAgent**: استخراج المتطلبات وتوليد الأسئلة التوضيحية.
   - **PlanningAgent**: توليد خطة العمل التفصيلية ومخطط WBS.
   - **EstimationAgent**: التقدير المالي والزمني وفق دوال رياضية حتمية ودقيقة.
   - **MatchingAgent**: مطابقة وتصنيف المستقلين وفق معادلة: `(Skills 40% + Exp 20% + Rating 15% + Timeliness 15% + Availability 10%)`.
   - **QualityAgent**: فحص المخرجات والتحقق من نسبة التغطية (Coverage >= 80%) وحالات (PASS / NEEDS_REVISION / BLOCKED).

---

## 📱 فهرس الواجهات الثلاثين (The 30 Screens Index)

### مسار المصادقة والهوية المشتركة (01 - 06)
- **01. Splash Screen** (`AppRoutes.splash`): شاشة البداية مع شعار مُنجز والهوية النحاسية والتحقق التلقائي من الجلسة.
- **02. Onboarding Screen** (`AppRoutes.onboarding`): استعراض مزايا المنصة، الوكلاء الذكاء الاصطناعي، وضمان الجودة.
- **03. Choose Account Type** (`AppRoutes.chooseAccountType`): اختيار نوع الحساب (صاحب مشروع Client أو مستقل Freelancer).
- **04. Login Screen** (`AppRoutes.login`): تسجيل الدخول مع التحقق وتذكر الجلسة.
- **05. Register Screen** (`AppRoutes.register`): إنشاء حساب جديد وربطه بالدور المختار.
- **06. Password Recovery** (`AppRoutes.passwordRecovery`): استعادة وتعيين كلمة المرور بخطوات آمنة.

### مسار صاحب المشروع (Client Journey) (07 - 18)
- **07. Client Dashboard** (`AppRoutes.clientDashboard`): لوحة معلومات العميل، المشاريع النشطة، الإحصائيات، والإجراءات السريعة.
- **08. Create Project** (`AppRoutes.createProject`): إدخال تفاصيل المشروع والمتطلبات ونطاق العمل.
- **09. Clarification Questions** (`AppRoutes.clarificationQuestions`): إجابة الأسئلة التوضيحية المولدة آلياً بواسطة وكيل المتطلبات.
- **10. AI Agents Workspace** (`AppRoutes.agentsWorkspace`): المراقبة الحية لعمل الوكلاء الخمسة أثناء تحليل وبناء الخطة.
- **11. Analysis Report** (`AppRoutes.analysisReport`): تقرير التحليل النهائي للمتطلبات والتوصيات الفنية والمعمارية.
- **12. Project Plan (WBS)** (`AppRoutes.projectPlan`): خطة العمل التفاعلية المقسمة إلى مراحل ومهام هندسية.
- **13. Estimation Screen** (`AppRoutes.estimation`): التقدير الحسابي الذكي للتكلفة وساعات العمل ونسبة الطوارئ.
- **14. Freelancer Matching** (`AppRoutes.freelancerMatching`): قائمة المستقلين المرشحين ومعدلات التوافق الذكي.
- **15. Freelancer Profile Details** (`AppRoutes.freelancerDetails`): السيرة الذاتية للمستقل، المهارات، وسابقة الأعمال الموثقة.
- **16. Project Workspace** (`AppRoutes.projectWorkspace`): مساحة العمل المشتركة لمتابعة الإنجاز والمراحل والمهام.
- **17. Deliverables Review** (`AppRoutes.deliverablesReview`): مراجعة المخرجات المرفوعة مع تقرير فحص الجودة الآلي وقرارات الاعتماد والتعديل.
- **18. Project Chat** (`AppRoutes.projectChat`): المحادثة الفورية المشفرة بين العميل والمستقل لتبادل الملاحظات.

### مسار المستقل المهني (Freelancer Journey) (19 - 25)
- **19. Freelancer Dashboard** (`AppRoutes.freelancerDashboard`): لوحة المستقل، الدعوات الواردة، المشاريع الحالية، والأرباح.
- **20. Freelancer Profile Setup** (`AppRoutes.freelancerProfileSetup`): تخصيص المهارات، سعر الساعة، النبذة، وحالة التفرغ.
- **21. Opportunities Screen** (`AppRoutes.opportunities`): استكشاف المشاريع المطابقة لمهارات المستقل وفق نسب التوافق.
- **22. Opportunity Details** (`AppRoutes.opportunityDetails`): تفاصيل نطاق المشروع والمراحل والميزانية وتقديم العرض.
- **23. Task Board (Kanban)** (`AppRoutes.taskBoard`): لوحة كانبان التفاعلية (قيد الانتظار، جاري التنفيذ، قيد المراجعة، مكتملة).
- **24. Task Details & Submission** (`AppRoutes.taskDetails`): تفاصيل المهمة ورفع رابط المخرج الهندسي لفحص الجودة.
- **25. Freelancer Performance** (`AppRoutes.freelancerPerformance`): مؤشرات الأداء، تقييم الجودة QA، الالتزام بالموعد، وتحليل العائدات.

### مسار الإدارة والتحكم (Admin Journey) (26 - 28)
- **26. Admin Dashboard** (`AppRoutes.adminDashboard`): إحصائيات النظام الشاملة، سلامة الخوادم، والمشاريع المسجلة.
- **27. Management Center** (`AppRoutes.adminManagement`): إدارة وتفعيل/تعليق حسابات المستخدمين وصلاحيات المشاريع.
- **28. Agent Monitoring** (`AppRoutes.adminAgentMonitoring`): مراقبة زمن الاستجابة ونسب نجاح كل وكيل ذكاء اصطناعي مع إمكانية إعادة التشغيل.

### الشاشات العامة المشتركة (29 - 30)
- **29. Notifications Center** (`AppRoutes.notifications`): مركز الإشعارات والتنبيهات المباشرة لجميع الأحداث.
- **30. Profile & Settings** (`AppRoutes.profileSettings`): الملف الشخصي، مبدل الوضع الفاتح والداكن، خيارات اللغة، وتسجيل الخروج.

---

## 🛠️ متطلبات التشغيل السريع (How to Run)

### 1. تشغيل قاعدة البيانات PostgreSQL 18
قاعدة البيانات تعمل محلياً على المنفذ `5432` باسم `munjiz_db` والمستخدم `postgres`:
- للتأكد من حالة الخدمة في Windows:
  ```powershell
  Get-Service -Name postgresql-x64-18
  ```

### 2. تشغيل الـ Backend (FastAPI)
```powershell
Set-Location E:\munjiz_app\backend
.\venv\Scripts\Activate.ps1
uvicorn app.main:app --host 0.0.0.0 --port 8000 --reload
```
- واجهة التوثيق التفاعلية (Swagger API Docs): `http://localhost:8000/docs`

### 3. تشغيل تطبيق Flutter
```powershell
Set-Location E:\munjiz_app
flutter run -d chrome  # أو -d windows أو على محاكي Android
```

---

## 🧪 نتائج الاختبارات (Testing & Quality)
- **Backend Tests**: نجاح جميع اختبارات نقاط النهاية والاتصال بـ PostgreSQL عبر `python tests/test_api.py`.
- **Frontend Code Analysis**: تم الالتزام الكامل بمعايير النظافة البرمجية وخلو الكود من التعارضات.
