from sqlalchemy.orm import Session
from app.models.entities import User, FreelancerProfile, Skill

# Demo users data
DEMO_USERS = [
    {
        "full_name": "نادية كمال (صاحبة المشروع)",
        "email": "client@munjiz.app",
        "role": "client",
        "phone": "+967771234567"
    },
    {
        "full_name": "أحمد السالمي (مطور Flutter)",
        "email": "ahmed@munjiz.app",
        "role": "freelancer",
        "phone": "+967772345678",
        "headline": "مطور Flutter & Mobile Architect • متاح الآن",
        "bio": "خبرة 5 سنوات في تطبيقات Flutter النظيفة Clean Architecture وGetX وإدارة قواعد البيانات.",
        "experience_years": 5.0,
        "rate_min": 20.0,
        "rate_max": 30.0,
        "availability": "متاح الآن",
        "portfolio_url": "https://portfolio.munjiz.app/ahmed",
        "skills": ["Flutter", "Dart", "GetX", "Clean Architecture", "REST API", "PostgreSQL", "Git"]
    },
    {
        "full_name": "سارة المقطري (مصممة UI/UX)",
        "email": "sara@munjiz.app",
        "role": "freelancer",
        "phone": "+967773456789",
        "headline": "مصممة واجهات UI/UX متقدمة • متاحة الآن",
        "bio": "متخصصة في تجارب مستخدم أنيقة بنمط iOS، وتصميم الواجهات الفاخرة بالوضعين الفاتح والداكن.",
        "experience_years": 4.0,
        "rate_min": 18.0,
        "rate_max": 25.0,
        "availability": "متاحة الآن",
        "portfolio_url": "https://portfolio.munjiz.app/sara",
        "skills": ["UI/UX", "Figma", "Design Systems", "Flutter", "iOS Guidelines"]
    },
    {
        "full_name": "خالد العمري (مهندس Backend)",
        "email": "khaled@munjiz.app",
        "role": "freelancer",
        "phone": "+967774567890",
        "headline": "مطور خدمات خلفية وتطبيقات السحاب • متاح",
        "bio": "خبير في هندسة قواعد بيانات PostgreSQL وتطوير APIs آمنة باستخدام FastAPI وبناء حلول الذكاء الاصطناعي.",
        "experience_years": 6.0,
        "rate_min": 25.0,
        "rate_max": 40.0,
        "availability": "متاح الأسبوع القادم",
        "portfolio_url": "https://portfolio.munjiz.app/khaled",
        "skills": ["Python", "FastAPI", "PostgreSQL", "Docker", "REST API", "SQLAlchemy", "Security"]
    },
    {
        "full_name": "مدير النظام (Admin)",
        "email": "admin@munjiz.app",
        "role": "admin",
        "phone": "+967770000000"
    }
]

def seed_database(db: Session):
    """Seed initial users, freelancer profiles, and catalog data."""
    # Check if users exist
    user_count = db.query(User).count()
    if user_count == 0:
        default_pwd_hash = "hashed_ND@2005"  # Standard placeholder hash
        for u_data in DEMO_USERS:
            user = User(
                full_name=u_data["full_name"],
                email=u_data["email"],
                password_hash=default_pwd_hash,
                role=u_data["role"],
                phone=u_data.get("phone"),
                status="active",
                locale="ar"
            )
            db.add(user)
            db.flush()

            if u_data["role"] == "freelancer":
                profile = FreelancerProfile(
                    user_id=user.id,
                    headline=u_data["headline"],
                    bio=u_data["bio"],
                    experience_years=u_data["experience_years"],
                    rate_min=u_data["rate_min"],
                    rate_max=u_data["rate_max"],
                    availability=u_data["availability"],
                    portfolio_url=u_data.get("portfolio_url"),
                    skills=u_data.get("skills", []),
                    is_demo=True
                )
                db.add(profile)
        db.commit()
