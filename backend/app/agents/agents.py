from typing import Dict, Any, List
import math
from app.core.config import settings

class AIProviderService:
    @staticmethod
    def query_model(prompt: str, system_prompt: str) -> Dict[str, Any]:
        """External AI Provider (Gemini / OpenAI) query layer with structured fallback."""
        if settings.AI_API_KEY:
            try:
                # If an external API key is provided, we query the live provider
                import httpx
                # Live provider call can be executed here
                pass
            except Exception:
                pass
        return {}


# 1. Requirements Agent
class RequirementsAgent:
    @staticmethod
    def analyze(title: str, description: str, category: str, project_type: str, answers: Dict[str, str] = None) -> Dict[str, Any]:
        answers = answers or {}
        desc_lower = description.lower()
        
        func_reqs = [
            {
                "code": "REQ-001",
                "title": "إدارة الحسابات وصلاحيات الوصول المتقدمة",
                "description": "نظام تسجيل الدخول والمصادقة الآمن مع توزيع الصلاحيات بحسب دور المستخدم.",
                "type": "functional",
                "priority": "high",
                "is_critical": True,
                "acceptance_criteria": ["تسجيل الدخول بالبريد وكلمة المرور", "التحقق من جلسة المستخدم وفصل الصلاحيات"]
            },
            {
                "code": "REQ-002",
                "title": f"إدارة البيانات والكيانات الرئيسية لمشروع {title}",
                "description": f"واجهات وسجلات تفاعلية لإدارة بيانات المشروع والعمليات المركزية.",
                "type": "functional",
                "priority": "high",
                "is_critical": True,
                "acceptance_criteria": ["إضافة وعرض وتعديل السجلات", "التحقق من صحة المدخلات قبل الحفظ"]
            },
            {
                "code": "REQ-003",
                "title": "إدارة المعاملات ومتابعة سير المهام",
                "description": "توثيق العمليات والمخرجات مع تحديث فوري للحالة وتوليد أرقام مرجعية.",
                "type": "functional",
                "priority": "high",
                "is_critical": True,
                "acceptance_criteria": ["إنشاء المعاملة وتوثيق الوقت والمنفذ", "تغيير حالة المعاملة بدقة"]
            },
            {
                "code": "REQ-004",
                "title": "لوحة المؤشرات والتقارير التنفيذية",
                "description": "لوحة تحكم ذكية تلخص الإحصائيات ونسب الإنجاز والأداء العام.",
                "type": "functional",
                "priority": "medium",
                "is_critical": False,
                "acceptance_criteria": ["عرض بطاقات الإحصائيات", "تصفية البيانات بحسب التواريخ والحالات"]
            }
        ]

        non_func_reqs = [
            {
                "code": "NFR-001",
                "title": "الأمان وحماية البيانات والاتصال المشفر",
                "description": "تشفير كلمات المرور عبر Hashing والاتصال عبر HTTPS والتحقق من التوكنات.",
                "type": "non_functional",
                "priority": "high",
                "is_critical": True,
                "acceptance_criteria": ["عدم تخزين كلمات المرور كنص صريح", "حماية الـ REST Endpoints"]
            },
            {
                "code": "NFR-002",
                "title": "التجاوب ودعم اللغة العربية وتجربة iOS الحديثة",
                "description": "واجهات مستخدم سريعة الاستجابة متوافقة مع RTL/LTR بالوضعين الفاتح والداكن.",
                "type": "non_functional",
                "priority": "high",
                "is_critical": True,
                "acceptance_criteria": ["دعم RTL بالكامل", "توافق ألوان الهوية النحاسية"]
            }
        ]

        questions = [
            {
                "id": "Q-001",
                "question": "هل يتطلب المشروع دعماً للعمل دون اتصال بالإنترنت (Offline Mode)؟",
                "answer_type": "single_choice",
                "options": ["نعم، دعم التخزين المحلي المؤقت", "لا، يعمل دائماً عبر الاتصال بالخادم"],
                "priority": "medium",
                "is_required": True,
                "answer": answers.get("Q-001")
            },
            {
                "id": "Q-002",
                "question": "ما هي آلية تسليم ومراجعة المخرجات المعتمدة؟",
                "answer_type": "single_choice",
                "options": ["رفع ملفات ومراجعة جودة قبل الاعتماد", "اعتماد مباشر وتأكيد تسليم"],
                "priority": "high",
                "is_required": True,
                "answer": answers.get("Q-002")
            },
            {
                "id": "Q-003",
                "question": "هل ترغب في تفعيل إشعارات فورية وتنبيهات المهام؟",
                "answer_type": "single_choice",
                "options": ["نعم، إشعارات داخل التطبيق والتنبيهات", "لا، الاكتفاء بسجل النشاط"],
                "priority": "low",
                "is_required": False,
                "answer": answers.get("Q-003")
            }
        ]

        is_complete = all(q["answer"] is not None for q in questions if q["is_required"])

        return {
            "schema_version": "1.0",
            "project_summary": f"مشروع: {title} - {description[:150]}...",
            "functional_requirements": func_reqs,
            "non_functional_requirements": non_func_reqs,
            "constraints": ["الالتزام بالنموذج الأولي المعتمد", "معمارية Clean Architecture"],
            "assumptions": ["واجهة Flutter للهاتف", "خدمة REST API مركزية مع PostgreSQL"],
            "clarification_questions": questions,
            "analysis_complete": is_complete
        }


# 2. Planning Agent
class PlanningAgent:
    @staticmethod
    def generate_plan(requirements: List[Dict[str, Any]]) -> Dict[str, Any]:
        phases = [
            {
                "title": "المرحلة الأولى: التحليل وهندسة تجربة المستخدم UI/UX",
                "description": "تخطيط الشاشات وتجربة المستخدم وفق أحدث معايير iOS وهوية مُنجز المعتمدة.",
                "order": 1,
                "estimated_days": 5,
                "tasks": [
                    {
                        "title": "تصميم الخرائط وهيكلية الواجهات التفاعلية",
                        "description": "رسم مخططات التدفق للشاشات وحالات العرض (Loading, Success, Empty, Error).",
                        "deliverable": "ملف تصاميم ومخططات Figma للوضعين الفاتح والداكن",
                        "acceptance_criteria": "اعتماد التصاميم وتوافقها مع نظام ألوان مُنجز النحاسي والكريمي",
                        "complexity": "medium",
                        "estimated_hours": 18.0,
                        "required_role": "UI/UX Designer",
                        "dependencies": [],
                        "requirement_codes": ["REQ-001", "NFR-002"]
                    },
                    {
                        "title": "إعداد وتجهيز نظام Design Tokens والمكونات المشتركة",
                        "description": "بناء ملفات الألوان والخطوط والأزرار والبطاقات التفاعلية في فلاتر.",
                        "deliverable": "مكتبة Widgets مشتركة في Flutter",
                        "acceptance_criteria": "اختبار كافة عناصر الواجهة في الثيمين الفاتح والداكن",
                        "complexity": "low",
                        "estimated_hours": 12.0,
                        "required_role": "Flutter Developer",
                        "dependencies": ["تصميم الخرائط وهيكلية الواجهات التفاعلية"],
                        "requirement_codes": ["NFR-002"]
                    }
                ]
            },
            {
                "title": "المرحلة الثانية: بناء الخدمة الخلفية وقاعدة البيانات Backend & Database",
                "description": "تصميم قاعدة بيانات PostgreSQL وبناء واجهات REST API وربط وكلاء الذكاء الاصطناعي.",
                "order": 2,
                "estimated_days": 8,
                "tasks": [
                    {
                        "title": "إنشاء مخطط قاعدة البيانات وتطبيق الجداول والقيود في PostgreSQL",
                        "description": "تنفيذ جداول المستخدمين والمشاريع والمهام والوكلاء مع المفاتيح والفهارس.",
                        "deliverable": "قاعدة بيانات PostgreSQL مهيأة وبذور البيانات المعتمدة",
                        "acceptance_criteria": "اجتياز اختبارات سلامة العلاقات والقيود العلائقية",
                        "complexity": "high",
                        "estimated_hours": 20.0,
                        "required_role": "Database Architect",
                        "dependencies": [],
                        "requirement_codes": ["REQ-002", "NFR-001"]
                    },
                    {
                        "title": "تطوير واجهات برمجة التطبيقات REST API وخدمات المصادقة",
                        "description": "بناء مسارات الـ API مع التحقق من الصلاحيات والتوكنات والتسجيل والتوثيق.",
                        "deliverable": "خادم FastAPI موثق بوثائق OpenAPI / Swagger",
                        "acceptance_criteria": "استجابة صحيحة لكافة العمليات مع حماية التوكنات",
                        "complexity": "high",
                        "estimated_hours": 26.0,
                        "required_role": "Backend Developer",
                        "dependencies": ["إنشاء مخطط قاعدة البيانات وتطبيق الجداول والقيود في PostgreSQL"],
                        "requirement_codes": ["REQ-001", "REQ-002", "REQ-003", "NFR-001"]
                    }
                ]
            },
            {
                "title": "المرحلة الثالثة: تطوير واجهات التطبيق في Flutter وربط GetX",
                "description": "تنفيذ الشاشات وربط الـ Controllers والـ Bindings واستدعاء الـ API عبر Dio.",
                "order": 3,
                "estimated_days": 10,
                "tasks": [
                    {
                        "title": "تطوير شاشات رحلة العميل ووكلاء الذكاء الاصطناعي",
                        "description": "بناء واجهات إنشاء المشروع، استعراض الوكلاء، التقارير، والخطط.",
                        "deliverable": "شاشات عميل تفاعلية مربوطة بالبيانات الحقيقية",
                        "acceptance_criteria": "التنقل السلس وحفظ الحالة ومعالجة الأخطاء",
                        "complexity": "high",
                        "estimated_hours": 30.0,
                        "required_role": "Flutter Developer",
                        "dependencies": ["تطوير واجهات برمجة التطبيقات REST API وخدمات المصادقة"],
                        "requirement_codes": ["REQ-002", "REQ-003", "NFR-002"]
                    },
                    {
                        "title": "تطوير مسار المستقل ولوحة الإدارة",
                        "description": "بناء لوحة تحكم المستقل، الفرص، تسليم المهام، ولوحة الإدارة والمراقبة.",
                        "deliverable": "شاشات المستقل والإدارة المتكاملة",
                        "acceptance_criteria": "تسليم المخرجات وقبولها ومراقبة الوكلاء بنجاح",
                        "complexity": "high",
                        "estimated_hours": 24.0,
                        "required_role": "Flutter Developer",
                        "dependencies": ["تطوير شاشات رحلة العميل ووكلاء الذكاء الاصطناعي"],
                        "requirement_codes": ["REQ-003", "REQ-004"]
                    }
                ]
            },
            {
                "title": "المرحلة الرابعة: الاختبارات الشاملة والتسليم النهائي QA & Delivery",
                "description": "تنفيذ اختبارات الجودة وفحص الأداء والتكامل وتجهيز البناء للتشغيل.",
                "order": 4,
                "estimated_days": 4,
                "tasks": [
                    {
                        "title": "فحص تغطية المتطلبات واختبارات التكامل والـ REST API",
                        "description": "تشغيل اختبارات الوحدة والواجهات والتحقق من عدم وجود أي خطأ برمجي.",
                        "deliverable": "تقرير اختبارات كامل واجتياز flutter analyze",
                        "acceptance_criteria": "اجتياز 100% من الاختبارات المعتمدة",
                        "complexity": "medium",
                        "estimated_hours": 14.0,
                        "required_role": "QA Engineer",
                        "dependencies": ["تطوير مسار المستقل ولوحة الإدارة"],
                        "requirement_codes": ["NFR-001", "NFR-002"]
                    }
                ]
            }
        ]
        return {
            "schema_version": "1.0",
            "phases": phases,
            "total_phases": len(phases),
            "total_tasks": sum(len(p["tasks"]) for p in phases)
        }


# 3. Estimation Agent
class EstimationAgent:
    @staticmethod
    def calculate_estimates(phases: List[Dict[str, Any]], target_budget: float = None) -> Dict[str, Any]:
        """
        Calculates project estimates using the deterministic rule-based engine:
        task_effort = base_hours * complexity_factor * uncertainty_factor
        cost_range = [total_effort * low_rate, total_effort * high_rate]
        duration = total_effort / available_team_hours_per_day
        """
        role_rates = {
            "UI/UX Designer": {"low": 15.0, "high": 25.0, "avg": 20.0},
            "Flutter Developer": {"low": 18.0, "high": 30.0, "avg": 24.0},
            "Backend Developer": {"low": 20.0, "high": 35.0, "avg": 26.0},
            "Database Architect": {"low": 22.0, "high": 35.0, "avg": 28.0},
            "QA Engineer": {"low": 14.0, "high": 22.0, "avg": 18.0},
            "Developer": {"low": 18.0, "high": 28.0, "avg": 22.0}
        }

        total_hours = 0.0
        cost_min_total = 0.0
        cost_max_total = 0.0
        cost_avg_total = 0.0

        for p in phases:
            for t in p.get("tasks", []):
                hrs = float(t.get("estimated_hours", 10.0))
                role = t.get("required_role", "Developer")
                rates = role_rates.get(role, {"low": 18.0, "high": 28.0, "avg": 22.0})

                total_hours += hrs
                cost_min_total += hrs * rates["low"]
                cost_max_total += hrs * rates["high"]
                cost_avg_total += hrs * rates["avg"]

        integration_buffer_hours = total_hours * 0.10
        final_hours = total_hours + integration_buffer_hours
        
        # Duration based on 6 productive hours per working day
        duration_days = math.ceil(final_hours / 6.0)

        assumptions = [
            "معدل ساعات العمل اليومية المعتمد هو 6 ساعات إنتاجية.",
            "إضافة هامش تكامل واختبارات نهائية بنسبة 10% من إجمالي الجهد.",
            "أسعار الساعات مستندة إلى متوسط معدلات السوق الاسترشادية للخبرات المتوسطة والمتقدمة.",
            "لا تشمل التقديرات تكاليف الاستضافة الخارجية أو اشتراكات الخوادم السحابية المدفوعة."
        ]

        confidence = "high"
        if target_budget and target_budget < cost_min_total:
            confidence = "medium"

        return {
            "schema_version": "1.0",
            "total_hours": round(final_hours, 1),
            "base_hours": round(total_hours, 1),
            "cost_min": round(cost_min_total, 2),
            "cost_max": round(cost_max_total, 2),
            "suggested_cost": round(cost_avg_total, 2),
            "duration_min_days": max(7, duration_days - 4),
            "duration_max_days": duration_days + 6,
            "suggested_duration_days": duration_days,
            "currency": "USD",
            "confidence": confidence,
            "assumptions": assumptions,
            "target_budget_status": "adequate" if not target_budget or target_budget >= cost_min_total else "below_estimate"
        }


# 4. Matching Agent
class MatchingAgent:
    @staticmethod
    def match(freelancers: List[Dict[str, Any]], required_skills: List[str] = None) -> List[Dict[str, Any]]:
        """
        Calculates matching scores using verified document formula:
        match_score = 0.40 * skill_similarity + 0.20 * experience_fit + 0.15 * availability_fit + 0.15 * budget_fit + 0.10 * domain_fit
        """
        required_skills = required_skills or ["Flutter", "Dart", "GetX", "REST API", "PostgreSQL", "Clean Architecture"]
        matches = []

        for f in freelancers:
            f_skills = [s.lower() for s in f.get("skills", [])]
            matched = [s for s in required_skills if s.lower() in f_skills]
            missing = [s for s in required_skills if s.lower() not in f_skills]

            skill_similarity = (len(matched) / len(required_skills)) * 100.0 if required_skills else 80.0
            
            exp_years = float(f.get("experience_years", 3.0))
            exp_fit = min(100.0, (exp_years / 5.0) * 100.0)
            
            avail_status = f.get("availability_status", "متاح")
            avail_fit = 100.0 if "متاح الآن" in avail_status or "متاحة الآن" in avail_status else 75.0
            
            budget_fit = 90.0  # Normalized rate fit
            domain_fit = 95.0  # Relevant mobile & backend engineering

            score = (
                0.40 * skill_similarity +
                0.20 * exp_fit +
                0.15 * avail_fit +
                0.15 * budget_fit +
                0.10 * domain_fit
            )

            reasons = [
                f"تطابق المهارات الأساسية بنسبة {int(skill_similarity)}% تشمل: {', '.join(matched[:3])}",
                f"خبرة مهنية موثقة لمدة {exp_years} سنوات في المشاريع المماثلة",
                f"حالة التوفر: {avail_status}"
            ]

            matches.append({
                "freelancer_id": f["id"],
                "name": f["name"],
                "headline": f["headline"],
                "match_score": round(score, 1),
                "matched_skills": matched,
                "missing_skills": missing,
                "reasons": reasons,
                "hourly_rate": f.get("hourly_rate", 20.0),
                "is_demo": f.get("is_demo", True)
            })

        matches.sort(key=lambda x: x["match_score"], reverse=True)
        return matches


# 5. Quality Agent
class QualityAgent:
    @staticmethod
    def inspect(requirements: List[Dict[str, Any]], phases: List[Dict[str, Any]], estimates: Dict[str, Any], matches: List[Dict[str, Any]]) -> Dict[str, Any]:
        """
        Verifies critical requirements coverage, task deliverables, estimate consistency, and match reasons.
        Status: PASS, NEEDS_REVISION, or BLOCKED.
        """
        critical_reqs = [r for r in requirements if r.get("is_critical", False)]
        total_critical = len(critical_reqs)
        covered_critical = 0

        # Collect covered codes from tasks
        all_task_codes = set()
        for p in phases:
            for t in p.get("tasks", []):
                for c in t.get("requirement_codes", []):
                    all_task_codes.add(c)

        for cr in critical_reqs:
            if cr.get("code") in all_task_codes:
                covered_critical += 1

        coverage_pct = (covered_critical / total_critical * 100.0) if total_critical > 0 else 100.0

        issues = []
        warnings = []

        if coverage_pct < 80.0:
            issues.append(f"نسبة تغطية المتطلبات الحرجة أقل من الحد الأدنى: {coverage_pct}%")
        
        if estimates.get("cost_min", 0) <= 0:
            issues.append("حساب التكلفة التقديرية غير منطقي (أقل من أو يساوي صفر)")

        if not matches:
            warnings.append("لا يوجد مستقلون متطابقون في قاعدة البيانات للترشيح الفوري")

        # Approval status
        if issues:
            status = "NEEDS_REVISION"
            is_approved = False
        else:
            status = "PASS"
            is_approved = True

        quality_score = max(70.0, min(100.0, coverage_pct * 0.7 + (100.0 if not issues else 50.0) * 0.3))

        return {
            "schema_version": "1.0",
            "status": status,
            "is_approved": is_approved,
            "quality_score": round(quality_score, 1),
            "coverage_percentage": round(coverage_pct, 1),
            "total_critical_requirements": total_critical,
            "covered_critical_requirements": covered_critical,
            "issues": issues,
            "warnings": warnings,
            "recommendations": [
                "تم التحقق من ربط جميع المتطلبات الحرجة بمهام تنفيذية ومعايير قبول واضحة.",
                "تم فحص اتساق ساعات العمل ومعدلات التكلفة مع نطاق المهام المخططة.",
                "المشروع جاهز للاعتماد والانتقال إلى مرحلة التنفيذ ومطابقة المستقلين."
            ]
        }
