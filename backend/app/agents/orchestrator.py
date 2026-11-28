from typing import Dict, Any, List
from sqlalchemy.orm import Session
from app.models.entities import (
    Project, ProjectVersion, Requirement, ClarificationQuestion,
    ProjectPhase, Task, Estimate, FreelancerProfile, MatchResult,
    QualityReport, FinalReport, AgentRun
)
from app.agents.agents import (
    RequirementsAgent, PlanningAgent, EstimationAgent, MatchingAgent, QualityAgent
)

class AIOrchestrator:
    """
    منسق الذكاء الاصطناعي المركزي (AI Orchestrator)
    ينظم دورة العمل التسلسلية بين الوكلاء الخمسة مع حفظ أثر التشغيل في agent_runs
    """

    @staticmethod
    def get_or_create_active_version(db: Session, project: Project) -> ProjectVersion:
        version = db.query(ProjectVersion).filter(
            ProjectVersion.project_id == project.id,
            ProjectVersion.status == "active"
        ).first()

        if not version:
            version = ProjectVersion(
                project_id=project.id,
                version_number=1,
                input_snapshot={
                    "title": project.title,
                    "description": project.description,
                    "category": project.category,
                    "project_type": project.project_type,
                    "budget_min": float(project.budget_min) if project.budget_min else None,
                    "budget_max": float(project.budget_max) if project.budget_max else None,
                    "currency": project.currency,
                    "deadline": project.deadline
                },
                status="active"
            )
            db.add(version)
            db.commit()
            db.refresh(version)
        return version

    @staticmethod
    def run_requirements_analysis(db: Session, project: Project, answers: Dict[str, str] = None) -> ProjectVersion:
        version = AIOrchestrator.get_or_create_active_version(db, project)

        # 1. Run Requirements Agent
        req_output = RequirementsAgent.analyze(
            title=project.title,
            description=project.description,
            category=project.category,
            project_type=project.project_type,
            answers=answers
        )

        # Log Agent Run
        db.add(AgentRun(
            version_id=version.id,
            agent_name="RequirementsAgent",
            status="completed",
            input_json={"description": project.description, "answers": answers},
            output_json=req_output
        ))

        # Clear previous requirements and questions for this version
        db.query(Requirement).filter(Requirement.version_id == version.id).delete()
        db.query(ClarificationQuestion).filter(ClarificationQuestion.version_id == version.id).delete()

        # Save requirements
        all_reqs = req_output["functional_requirements"] + req_output["non_functional_requirements"]
        for r in all_reqs:
            req_row = Requirement(
                version_id=version.id,
                code=r["code"],
                title=r["title"],
                description=r["description"],
                type=r["type"],
                priority=r["priority"],
                is_critical=r["is_critical"],
                acceptance_criteria=r.get("acceptance_criteria", []),
                source="ai_analysis",
                status="approved"
            )
            db.add(req_row)

        # Save questions
        for q in req_output["clarification_questions"]:
            q_row = ClarificationQuestion(
                version_id=version.id,
                question=q["question"],
                answer_type=q["answer_type"],
                options_json=q.get("options", []),
                priority=q.get("priority", "medium"),
                is_required=q.get("is_required", True),
                status="answered" if q.get("answer") else "pending",
                answer_json={"answer": q.get("answer")} if q.get("answer") else None
            )
            db.add(q_row)

        # Update Project Status
        if req_output["analysis_complete"]:
            project.status = "review_required"
        else:
            project.status = "needs_clarification"

        db.commit()
        db.refresh(version)
        return version

    @staticmethod
    def approve_requirements_and_plan(db: Session, project: Project) -> ProjectVersion:
        version = AIOrchestrator.get_or_create_active_version(db, project)

        # 1. Fetch requirements
        reqs = db.query(Requirement).filter(Requirement.version_id == version.id).all()
        reqs_data = [
            {"code": r.code, "title": r.title, "is_critical": r.is_critical, "type": r.type}
            for r in reqs
        ]

        # 2. Run Planning Agent
        plan_output = PlanningAgent.generate_plan(reqs_data)
        db.add(AgentRun(
            version_id=version.id,
            agent_name="PlanningAgent",
            status="completed",
            output_json=plan_output
        ))

        # Clear existing phases and tasks
        db.query(Task).filter(Task.project_id == project.id).delete()
        db.query(ProjectPhase).filter(ProjectPhase.project_id == project.id).delete()

        created_phases_list = []
        for p in plan_output["phases"]:
            phase_row = ProjectPhase(
                project_id=project.id,
                version_id=version.id,
                title=p["title"],
                description=p.get("description"),
                order_index=p["order"],
                estimated_days=p.get("estimated_days", 7),
                status="pending"
            )
            db.add(phase_row)
            db.flush()

            tasks_list = []
            for t in p["tasks"]:
                task_row = Task(
                    phase_id=phase_row.id,
                    project_id=project.id,
                    title=t["title"],
                    description=t.get("description"),
                    deliverable=t.get("deliverable"),
                    acceptance_criteria=t.get("acceptance_criteria"),
                    complexity=t.get("complexity", "medium"),
                    estimated_hours=t.get("estimated_hours", 10.0),
                    required_role=t.get("required_role", "Developer"),
                    dependencies=t.get("dependencies", []),
                    requirement_codes=t.get("requirement_codes", []),
                    status="todo"
                )
                db.add(task_row)
                tasks_list.append(t)
            
            p_dict = dict(p)
            p_dict["tasks"] = tasks_list
            created_phases_list.append(p_dict)

        # 3. Run Estimation Agent
        target_budget = float(project.budget_max) if project.budget_max else (float(project.budget_min) if project.budget_min else None)
        est_output = EstimationAgent.calculate_estimates(created_phases_list, target_budget)
        db.add(AgentRun(
            version_id=version.id,
            agent_name="EstimationAgent",
            status="completed",
            output_json=est_output
        ))

        db.query(Estimate).filter(Estimate.version_id == version.id).delete()
        est_row = Estimate(
            project_id=project.id,
            version_id=version.id,
            cost_min=est_output["cost_min"],
            cost_max=est_output["cost_max"],
            suggested_cost=est_output["suggested_cost"],
            duration_min_days=est_output["duration_min_days"],
            duration_max_days=est_output["duration_max_days"],
            suggested_duration_days=est_output["suggested_duration_days"],
            currency=est_output["currency"],
            confidence=est_output["confidence"],
            assumptions_json=est_output["assumptions"],
            total_hours=est_output["total_hours"]
        )
        db.add(est_row)

        # 4. Run Matching Agent
        freelancers = db.query(FreelancerProfile).all()
        fl_data = [
            {
                "id": f.id,
                "name": f.name if hasattr(f, "name") else (f.user.full_name if f.user else "مستقل"),
                "headline": f.headline,
                "experience_years": float(f.experience_years) if f.experience_years else 3.0,
                "hourly_rate": float(f.rate_min) if f.rate_min else 20.0,
                "availability_status": f.availability,
                "skills": f.skills or [],
                "is_demo": f.is_demo
            }
            for f in freelancers
        ]
        match_output = MatchingAgent.match(fl_data)
        db.add(AgentRun(
            version_id=version.id,
            agent_name="MatchingAgent",
            status="completed",
            output_json={"matches": match_output}
        ))

        db.query(MatchResult).filter(MatchResult.version_id == version.id).delete()
        for m in match_output:
            match_row = MatchResult(
                project_id=project.id,
                version_id=version.id,
                freelancer_id=m["freelancer_id"],
                score=m["match_score"],
                reasons_json=m["reasons"],
                gaps_json=m["missing_skills"],
                status="suggested"
            )
            db.add(match_row)

        # 5. Run Quality Agent
        quality_output = QualityAgent.inspect(reqs_data, created_phases_list, est_output, match_output)
        db.add(AgentRun(
            version_id=version.id,
            agent_name="QualityAgent",
            status="completed",
            quality_status=quality_output["status"],
            output_json=quality_output
        ))

        db.query(QualityReport).filter(QualityReport.version_id == version.id).delete()
        qr_row = QualityReport(
            version_id=version.id,
            quality_score=quality_output["quality_score"],
            coverage_percentage=quality_output["coverage_percentage"],
            status=quality_output["status"],
            issues_json=quality_output["issues"],
            warnings_json=quality_output["warnings"],
            is_approved=quality_output["is_approved"]
        )
        db.add(qr_row)

        # 6. Generate Consolidated Final Report
        final_report_data = {
            "project_title": project.title,
            "project_description": project.description,
            "category": project.category,
            "requirements_summary": {
                "total": len(reqs_data),
                "critical": sum(1 for r in reqs_data if r.get("is_critical"))
            },
            "plan_summary": {
                "phases_count": len(created_phases_list),
                "tasks_count": sum(len(p.get("tasks", [])) for p in created_phases_list)
            },
            "estimation": est_output,
            "top_candidates": match_output[:3],
            "quality_status": quality_output["status"],
            "quality_score": quality_output["quality_score"],
            "recommendations": quality_output["recommendations"]
        }

        db.query(FinalReport).filter(FinalReport.version_id == version.id).delete()
        fr_row = FinalReport(
            version_id=version.id,
            report_data=final_report_data
        )
        db.add(fr_row)

        project.status = "ready_for_matching"
        db.commit()
        db.refresh(version)
        return version
