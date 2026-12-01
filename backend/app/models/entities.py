import uuid
from datetime import datetime
from sqlalchemy import (
    Column, String, Text, Numeric, Integer, Boolean, DateTime,
    ForeignKey, JSON
)
from sqlalchemy.orm import relationship
from app.core.database import Base

def gen_uuid():
    return str(uuid.uuid4())

class User(Base):
    __tablename__ = "users"

    id = Column(String(36), primary_key=True, default=gen_uuid)
    full_name = Column(String(255), nullable=False)
    email = Column(String(255), unique=True, nullable=False, index=True)
    password_hash = Column(String(255), nullable=False)
    role = Column(String(50), default="client")  # client, freelancer, admin
    status = Column(String(50), default="active")  # active, suspended, pending
    locale = Column(String(10), default="ar")
    phone = Column(String(50), nullable=True)
    created_at = Column(DateTime, default=datetime.utcnow)
    updated_at = Column(DateTime, default=datetime.utcnow, onupdate=datetime.utcnow)

    projects = relationship("Project", back_populates="client", cascade="all, delete-orphan")
    freelancer_profile = relationship("FreelancerProfile", back_populates="user", uselist=False, cascade="all, delete-orphan")
    notifications = relationship("Notification", back_populates="user", cascade="all, delete-orphan")

class FreelancerProfile(Base):
    __tablename__ = "freelancer_profiles"

    id = Column(String(36), primary_key=True, default=gen_uuid)
    user_id = Column(String(36), ForeignKey("users.id", ondelete="CASCADE"), nullable=False, index=True)
    headline = Column(String(255), nullable=False)
    bio = Column(Text, nullable=False)
    experience_years = Column(Numeric(4, 1), default=0.0)
    rate_min = Column(Numeric(10, 2), default=15.0)
    rate_max = Column(Numeric(10, 2), default=30.0)
    currency = Column(String(10), default="USD")
    availability = Column(String(100), default="متاح الآن")
    portfolio_url = Column(Text, nullable=True)
    is_demo = Column(Boolean, default=False)
    skills = Column(JSON, nullable=True)  # List of skill strings or objects
    completed_projects_count = Column(Integer, default=0)
    rating = Column(Numeric(3, 2), default=4.8)
    created_at = Column(DateTime, default=datetime.utcnow)
    updated_at = Column(DateTime, default=datetime.utcnow, onupdate=datetime.utcnow)

    user = relationship("User", back_populates="freelancer_profile")

class Skill(Base):
    __tablename__ = "skills"

    id = Column(String(36), primary_key=True, default=gen_uuid)
    name = Column(String(100), unique=True, nullable=False)
    normalized_name = Column(String(100), nullable=False, index=True)
    category = Column(String(100), nullable=False)

class Project(Base):
    __tablename__ = "projects"

    id = Column(String(36), primary_key=True, default=gen_uuid)
    client_id = Column(String(36), ForeignKey("users.id", ondelete="CASCADE"), nullable=False, index=True)
    title = Column(String(255), nullable=False)
    description = Column(Text, nullable=False)
    category = Column(String(100), nullable=False)
    project_type = Column(String(100), nullable=False)
    budget_min = Column(Numeric(12, 2), nullable=True)
    budget_max = Column(Numeric(12, 2), nullable=True)
    currency = Column(String(10), default="USD")
    deadline = Column(String(50), nullable=True)
    status = Column(String(50), default="draft", index=True)
    # draft, analyzing, needs_clarification, review_required, ready_for_matching,
    # freelancer_invited, in_progress, submitted, revision_requested, completed, cancelled
    assigned_freelancer_id = Column(String(36), nullable=True)
    notes = Column(Text, nullable=True)
    created_at = Column(DateTime, default=datetime.utcnow)
    updated_at = Column(DateTime, default=datetime.utcnow, onupdate=datetime.utcnow)

    client = relationship("User", back_populates="projects")
    versions = relationship("ProjectVersion", back_populates="project", cascade="all, delete-orphan")
    phases = relationship("ProjectPhase", back_populates="project", cascade="all, delete-orphan")
    tasks = relationship("Task", back_populates="project", cascade="all, delete-orphan")
    deliverables = relationship("Deliverable", back_populates="project", cascade="all, delete-orphan")
    invitations = relationship("ProjectInvitation", back_populates="project", cascade="all, delete-orphan")
    messages = relationship("ProjectMessage", back_populates="project", cascade="all, delete-orphan")

class ProjectVersion(Base):
    __tablename__ = "project_versions"

    id = Column(String(36), primary_key=True, default=gen_uuid)
    project_id = Column(String(36), ForeignKey("projects.id", ondelete="CASCADE"), nullable=False, index=True)
    version_number = Column(Integer, default=1)
    input_snapshot = Column(JSON, nullable=True)
    status = Column(String(50), default="active")
    created_at = Column(DateTime, default=datetime.utcnow)

    project = relationship("Project", back_populates="versions")
    requirements = relationship("Requirement", back_populates="version", cascade="all, delete-orphan")
    clarification_questions = relationship("ClarificationQuestion", back_populates="version", cascade="all, delete-orphan")
    agent_runs = relationship("AgentRun", back_populates="version", cascade="all, delete-orphan")
    quality_reports = relationship("QualityReport", back_populates="version", cascade="all, delete-orphan")
    final_reports = relationship("FinalReport", back_populates="version", cascade="all, delete-orphan")
    estimates = relationship("Estimate", back_populates="version", cascade="all, delete-orphan")
    matches = relationship("MatchResult", back_populates="version", cascade="all, delete-orphan")
    agent_runs = relationship("AgentRun", back_populates="version_rel", cascade="all, delete-orphan")

class Requirement(Base):
    __tablename__ = "project_requirements"

    id = Column(String(36), primary_key=True, default=gen_uuid)
    version_id = Column(String(36), ForeignKey("project_versions.id", ondelete="CASCADE"), nullable=False, index=True)
    code = Column(String(50), nullable=False)
    type = Column(String(50), default="functional")  # functional, non_functional
    title = Column(String(255), nullable=False)
    description = Column(Text, nullable=False)
    priority = Column(String(50), default="medium")  # high, medium, low
    source = Column(String(100), default="ai_analysis")
    status = Column(String(50), default="approved")  # pending, approved, rejected
    is_critical = Column(Boolean, default=False)
    acceptance_criteria = Column(JSON, nullable=True)
    created_at = Column(DateTime, default=datetime.utcnow)

    version = relationship("ProjectVersion", back_populates="requirements")

class ClarificationQuestion(Base):
    __tablename__ = "clarification_questions"

    id = Column(String(36), primary_key=True, default=gen_uuid)
    version_id = Column(String(36), ForeignKey("project_versions.id", ondelete="CASCADE"), nullable=False, index=True)
    question = Column(Text, nullable=False)
    answer_type = Column(String(50), default="single_choice")  # single_choice, multiple_choice, text, number
    options_json = Column(JSON, nullable=True)
    priority = Column(String(50), default="medium")
    is_required = Column(Boolean, default=True)
    status = Column(String(50), default="pending")  # pending, answered
    answer_json = Column(JSON, nullable=True)
    created_at = Column(DateTime, default=datetime.utcnow)

    version = relationship("ProjectVersion", back_populates="clarification_questions")

class ProjectPhase(Base):
    __tablename__ = "project_phases"

    id = Column(String(36), primary_key=True, default=gen_uuid)
    project_id = Column(String(36), ForeignKey("projects.id", ondelete="CASCADE"), nullable=False, index=True)
    version_id = Column(String(36), nullable=True)
    title = Column(String(255), nullable=False)
    description = Column(Text, nullable=True)
    order_index = Column(Integer, default=1)
    estimated_days = Column(Integer, default=7)
    status = Column(String(50), default="pending")  # pending, in_progress, completed
    created_at = Column(DateTime, default=datetime.utcnow)

    project = relationship("Project", back_populates="phases")
    tasks = relationship("Task", back_populates="phase", cascade="all, delete-orphan")

class Task(Base):
    __tablename__ = "tasks"

    id = Column(String(36), primary_key=True, default=gen_uuid)
    phase_id = Column(String(36), ForeignKey("project_phases.id", ondelete="CASCADE"), nullable=False, index=True)
    project_id = Column(String(36), ForeignKey("projects.id", ondelete="CASCADE"), nullable=False, index=True)
    title = Column(String(255), nullable=False)
    description = Column(Text, nullable=True)
    priority = Column(String(50), default="medium")
    status = Column(String(50), default="todo")  # todo, in_progress, in_review, completed
    estimated_hours = Column(Numeric(6, 1), default=8.0)
    acceptance_criteria = Column(JSON, nullable=True)
    deliverable = Column(Text, nullable=True)
    complexity = Column(String(50), default="medium")
    required_role = Column(String(100), default="Developer")
    dependencies = Column(JSON, nullable=True)
    requirement_codes = Column(JSON, nullable=True)
    assigned_freelancer_id = Column(String(36), nullable=True)
    created_at = Column(DateTime, default=datetime.utcnow)

    phase = relationship("ProjectPhase", back_populates="tasks")
    project = relationship("Project", back_populates="tasks")
    deliverables = relationship("Deliverable", back_populates="task", cascade="all, delete-orphan")

class Deliverable(Base):
    __tablename__ = "deliverables"

    id = Column(String(36), primary_key=True, default=gen_uuid)
    project_id = Column(String(36), ForeignKey("projects.id", ondelete="CASCADE"), nullable=False, index=True)
    task_id = Column(String(36), ForeignKey("tasks.id", ondelete="CASCADE"), nullable=False, index=True)
    uploaded_by = Column(String(36), nullable=False)
    file_name = Column(String(255), nullable=False)
    file_size = Column(String(50), default="1.2 MB")
    storage_key = Column(String(255), nullable=True)
    version = Column(Integer, default=1)
    status = Column(String(50), default="pending")  # pending, approved, revision_requested
    notes = Column(Text, nullable=True)
    created_at = Column(DateTime, default=datetime.utcnow)

    project = relationship("Project", back_populates="deliverables")
    task = relationship("Task", back_populates="deliverables")

class Estimate(Base):
    __tablename__ = "estimates"

    id = Column(String(36), primary_key=True, default=gen_uuid)
    project_id = Column(String(36), ForeignKey("projects.id", ondelete="CASCADE"), nullable=False, index=True)
    version_id = Column(String(36), ForeignKey("project_versions.id", ondelete="CASCADE"), nullable=False)
    cost_min = Column(Numeric(12, 2), default=0.0)
    cost_max = Column(Numeric(12, 2), default=0.0)
    suggested_cost = Column(Numeric(12, 2), default=0.0)
    duration_min_days = Column(Integer, default=10)
    duration_max_days = Column(Integer, default=20)
    suggested_duration_days = Column(Integer, default=15)
    currency = Column(String(10), default="USD")
    confidence = Column(String(50), default="high")  # high, medium, low
    assumptions_json = Column(JSON, nullable=True)
    total_hours = Column(Numeric(8, 1), default=60.0)
    created_at = Column(DateTime, default=datetime.utcnow)

    version = relationship("ProjectVersion", back_populates="estimates")

class MatchResult(Base):
    __tablename__ = "matches"

    id = Column(String(36), primary_key=True, default=gen_uuid)
    project_id = Column(String(36), ForeignKey("projects.id", ondelete="CASCADE"), nullable=False, index=True)
    version_id = Column(String(36), ForeignKey("project_versions.id", ondelete="CASCADE"), nullable=False)
    freelancer_id = Column(String(36), ForeignKey("freelancer_profiles.id", ondelete="CASCADE"), nullable=False)
    score = Column(Numeric(5, 2), default=85.0)
    reasons_json = Column(JSON, nullable=True)
    gaps_json = Column(JSON, nullable=True)
    status = Column(String(50), default="suggested")  # suggested, invited, accepted
    created_at = Column(DateTime, default=datetime.utcnow)

    version = relationship("ProjectVersion", back_populates="matches")
    freelancer = relationship("FreelancerProfile")

class ProjectInvitation(Base):
    __tablename__ = "project_invitations"

    id = Column(String(36), primary_key=True, default=gen_uuid)
    project_id = Column(String(36), ForeignKey("projects.id", ondelete="CASCADE"), nullable=False, index=True)
    freelancer_id = Column(String(36), ForeignKey("freelancer_profiles.id", ondelete="CASCADE"), nullable=False, index=True)
    invited_by = Column(String(36), nullable=False)
    status = Column(String(50), default="pending")  # pending, accepted, declined
    message = Column(Text, nullable=True)
    created_at = Column(DateTime, default=datetime.utcnow)
    responded_at = Column(DateTime, nullable=True)

    project = relationship("Project", back_populates="invitations")
    freelancer = relationship("FreelancerProfile")

class AgentRun(Base):
    __tablename__ = "agent_runs"

    id = Column(String(36), primary_key=True, default=gen_uuid)
    version_id = Column(String(36), ForeignKey("project_versions.id", ondelete="CASCADE"), nullable=False, index=True)
    agent_name = Column(String(100), nullable=False)
    version = Column(String(20), default="1.0")
    status = Column(String(50), default="completed")  # running, completed, failed
    quality_status = Column(String(50), nullable=True)
    input_json = Column(JSON, nullable=True)
    output_json = Column(JSON, nullable=True)
    error_code = Column(String(50), nullable=True)
    started_at = Column(DateTime, default=datetime.utcnow)
    finished_at = Column(DateTime, default=datetime.utcnow)

    version_rel = relationship("ProjectVersion", back_populates="agent_runs")

class QualityReport(Base):
    __tablename__ = "quality_reports"

    id = Column(String(36), primary_key=True, default=gen_uuid)
    version_id = Column(String(36), ForeignKey("project_versions.id", ondelete="CASCADE"), nullable=False, index=True)
    quality_score = Column(Numeric(5, 2), default=90.0)
    coverage_percentage = Column(Numeric(5, 2), default=100.0)
    status = Column(String(50), default="PASS")  # PASS, NEEDS_REVISION, BLOCKED
    issues_json = Column(JSON, nullable=True)
    warnings_json = Column(JSON, nullable=True)
    is_approved = Column(Boolean, default=True)
    created_at = Column(DateTime, default=datetime.utcnow)

    version = relationship("ProjectVersion", back_populates="quality_reports")

class FinalReport(Base):
    __tablename__ = "final_reports"

    id = Column(String(36), primary_key=True, default=gen_uuid)
    version_id = Column(String(36), ForeignKey("project_versions.id", ondelete="CASCADE"), nullable=False, index=True)
    report_data = Column(JSON, nullable=False)
    generated_at = Column(DateTime, default=datetime.utcnow)

    version = relationship("ProjectVersion", back_populates="final_reports")

class ProjectMessage(Base):
    __tablename__ = "project_messages"

    id = Column(String(36), primary_key=True, default=gen_uuid)
    project_id = Column(String(36), ForeignKey("projects.id", ondelete="CASCADE"), nullable=False, index=True)
    sender_id = Column(String(36), ForeignKey("users.id", ondelete="CASCADE"), nullable=False)
    sender_name = Column(String(255), default="مستخدم")
    content = Column(Text, nullable=False)
    attachment_url = Column(Text, nullable=True)
    read_at = Column(DateTime, nullable=True)
    created_at = Column(DateTime, default=datetime.utcnow)

    project = relationship("Project", back_populates="messages")
    sender = relationship("User")

class Notification(Base):
    __tablename__ = "notifications"

    id = Column(String(36), primary_key=True, default=gen_uuid)
    user_id = Column(String(36), ForeignKey("users.id", ondelete="CASCADE"), nullable=False, index=True)
    type = Column(String(50), default="system")
    title = Column(String(255), nullable=False)
    body = Column(Text, nullable=False)
    related_id = Column(String(36), nullable=True)
    read_at = Column(DateTime, nullable=True)
    created_at = Column(DateTime, default=datetime.utcnow)

    user = relationship("User", back_populates="notifications")

class AuditLog(Base):
    __tablename__ = "audit_logs"

    id = Column(String(36), primary_key=True, default=gen_uuid)
    actor_id = Column(String(36), nullable=True)
    action = Column(String(100), nullable=False)
    entity_type = Column(String(100), nullable=False)
    entity_id = Column(String(36), nullable=True)
    metadata_json = Column(JSON, nullable=True)
    created_at = Column(DateTime, default=datetime.utcnow)
