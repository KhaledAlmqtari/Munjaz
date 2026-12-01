from typing import List, Optional, Dict, Any
from pydantic import BaseModel, Field

# --- Auth Schemas ---
class UserRegister(BaseModel):
    full_name: str
    email: str
    password: str
    phone: Optional[str] = None
    role: str = "client"  # client or freelancer

class UserLogin(BaseModel):
    email: str
    password: str

class PasswordResetRequest(BaseModel):
    email: str

class PasswordResetConfirm(BaseModel):
    email: str
    code: str
    new_password: str

class OtpSendRequest(BaseModel):
    email: str

class OtpVerifyRequest(BaseModel):
    email: str
    otp: str

class OtpPasswordResetRequest(BaseModel):
    email: str
    otp: str
    new_password: str

class UserProfileUpdate(BaseModel):
    full_name: Optional[str] = None
    phone: Optional[str] = None

class PasswordChangeRequest(BaseModel):
    current_password: str
    new_password: str

# --- Project Schemas ---
class ProjectCreate(BaseModel):
    title: str = Field(..., min_length=2)
    description: str = Field(..., min_length=10)
    category: str
    project_type: str = "تطبيق جوال"
    budget_min: Optional[float] = None
    budget_max: Optional[float] = None
    currency: str = "USD"
    deadline: Optional[str] = None
    notes: Optional[str] = None

class ProjectUpdate(BaseModel):
    title: Optional[str] = None
    description: Optional[str] = None
    category: Optional[str] = None
    project_type: Optional[str] = None
    budget_min: Optional[float] = None
    budget_max: Optional[float] = None
    currency: Optional[str] = None
    deadline: Optional[str] = None
    status: Optional[str] = None
    notes: Optional[str] = None

# --- Clarification Schemas ---
class AnswerItem(BaseModel):
    question_id: str
    answer: str

class AnswersSubmission(BaseModel):
    answers: Dict[str, str]  # question_id -> answer text/choice

# --- Freelancer Profile Schemas ---
class FreelancerProfileCreate(BaseModel):
    headline: str
    bio: str
    experience_years: float = 0.0
    rate_min: float = 15.0
    rate_max: float = 30.0
    currency: str = "USD"
    availability: str = "متاح الآن"
    portfolio_url: Optional[str] = None
    skills: List[str] = []

class FreelancerProfileUpdate(BaseModel):
    headline: Optional[str] = None
    bio: Optional[str] = None
    experience_years: Optional[float] = None
    rate_min: Optional[float] = None
    rate_max: Optional[float] = None
    currency: Optional[str] = None
    availability: Optional[str] = None
    portfolio_url: Optional[str] = None
    skills: Optional[List[str]] = None

# --- Deliverable / Tasks Schemas ---
class TaskStatusUpdate(BaseModel):
    status: str  # todo, in_progress, in_review, completed

class DeliverableSubmit(BaseModel):
    task_id: str
    file_name: str
    file_size: Optional[str] = "1.5 MB"
    notes: Optional[str] = None

class DeliverableReview(BaseModel):
    status: str  # approved, revision_requested
    notes: Optional[str] = None

class InvitationAction(BaseModel):
    status: str  # accepted, declined

class ProjectInvitationCreate(BaseModel):
    freelancer_id: str
    message: Optional[str] = None

class MessageSend(BaseModel):
    content: str
    attachment_url: Optional[str] = None
