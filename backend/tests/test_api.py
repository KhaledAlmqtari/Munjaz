import unittest
import uuid
from fastapi.testclient import TestClient
from app.main import app

class TestMunjizBackendAPI(unittest.TestCase):
    def setUp(self):
        self.client = TestClient(app)

    def _register_and_headers(self, role: str, name: str):
        email = f"{role}_{uuid.uuid4().hex[:8]}@munjiz.test"
        res = self.client.post("/api/v1/auth/register", json={
            "full_name": name,
            "email": email,
            "password": "Password@123",
            "role": role,
        })
        self.assertEqual(res.status_code, 200)
        token = res.json()["data"]["token"]
        return {"Authorization": f"Bearer {token}"}, res.json()["data"]["user"]

    def test_health_check(self):
        res = self.client.get("/")
        self.assertEqual(res.status_code, 200)
        self.assertEqual(res.json()["status"], "online")

    def test_auth_required_and_admin_register_blocked(self):
        res = self.client.get("/api/v1/client/dashboard")
        self.assertEqual(res.status_code, 401)
        admin_reg = self.client.post("/api/v1/auth/register", json={
            "full_name": "Bad Admin",
            "email": f"bad_{uuid.uuid4().hex[:6]}@munjiz.test",
            "password": "Password@123",
            "role": "admin",
        })
        self.assertEqual(admin_reg.status_code, 403)

    def test_dashboard_and_users(self):
        headers, _ = self._register_and_headers("client", "عميل اختبار")
        res = self.client.get("/api/v1/client/dashboard", headers=headers)
        self.assertEqual(res.status_code, 200)
        self.assertIn("stats", res.json()["data"])
        self.assertEqual(res.json()["data"]["stats"]["total"], 0)

    def test_full_project_and_client_freelancer_integration(self):
        c_headers, _ = self._register_and_headers("client", "عميل متكامل")
        f_headers, _ = self._register_and_headers("freelancer", "مستقل متكامل")
        f_other_headers, _ = self._register_and_headers("freelancer", "مستقل آخر")

        fl_prof = self.client.get("/api/v1/freelancer/profile", headers=f_headers)
        self.assertEqual(fl_prof.status_code, 200)
        fl_id = fl_prof.json()["data"]["id"]

        # 1. Create project
        create_res = self.client.post("/api/v1/projects", json={
            "title": "منصة إدارة العقارات والمستأجرين",
            "description": "تطبيق جوال يساعد الملاك في تسجيل الشقق والمستأجرين وتوثيق الدفعات ومتابعة الصيانة",
            "category": "إدارة العقارات",
            "project_type": "تطبيق جوال",
            "budget_min": 3000,
            "budget_max": 5000,
            "currency": "USD"
        }, headers=c_headers)
        self.assertEqual(create_res.status_code, 200)
        project_id = create_res.json()["data"]["id"]

        # 2. Check clarification questions
        q_res = self.client.get(f"/api/v1/projects/{project_id}/clarification", headers=c_headers)
        self.assertEqual(q_res.status_code, 200)
        questions = q_res.json()["data"]
        self.assertGreater(len(questions), 0)

        # 3. Answer questions
        ans_res = self.client.post(f"/api/v1/projects/{project_id}/clarification/answers", json={
            "answers": {questions[0]["id"]: "نعم، دعم التخزين المحلي المؤقت"}
        }, headers=c_headers)
        self.assertEqual(ans_res.status_code, 200)

        # 4. Check requirements & approve
        req_res = self.client.get(f"/api/v1/projects/{project_id}/requirements", headers=c_headers)
        self.assertEqual(req_res.status_code, 200)
        self.assertGreater(len(req_res.json()["data"]), 0)

        app_res = self.client.post(f"/api/v1/projects/{project_id}/approve", headers=c_headers)
        self.assertEqual(app_res.status_code, 200)

        # 5. Check plan, estimate, matches, quality, report
        plan_res = self.client.get(f"/api/v1/projects/{project_id}/plan", headers=c_headers)
        self.assertEqual(plan_res.status_code, 200)
        self.assertGreater(len(plan_res.json()["data"]["phases"]), 0)

        est_res = self.client.get(f"/api/v1/projects/{project_id}/estimate", headers=c_headers)
        self.assertEqual(est_res.status_code, 200)
        self.assertGreater(est_res.json()["data"]["cost_min"], 0)

        match_res = self.client.get(f"/api/v1/projects/{project_id}/matches", headers=c_headers)
        self.assertEqual(match_res.status_code, 200)
        self.assertGreater(len(match_res.json()["data"]), 0)

        q_res = self.client.get(f"/api/v1/projects/{project_id}/quality", headers=c_headers)
        self.assertEqual(q_res.status_code, 200)
        self.assertTrue(q_res.json()["data"]["is_approved"])

        rep_res = self.client.get(f"/api/v1/projects/{project_id}/report", headers=c_headers)
        self.assertEqual(rep_res.status_code, 200)
        self.assertIn("project_title", rep_res.json()["data"])

        # 6. Invite target freelancer
        inv_res = self.client.post(f"/api/v1/projects/{project_id}/invite", json={
            "freelancer_id": fl_id,
            "message": "دعوة لتنفيذ المشروع"
        }, headers=c_headers)
        self.assertEqual(inv_res.status_code, 200)

        # Unrelated freelancer has 0 tasks and 403 on chat
        other_tasks = self.client.get("/api/v1/freelancer/tasks", headers=f_other_headers)
        self.assertEqual(len(other_tasks.json()["data"]), 0)
        other_chat = self.client.get(f"/api/v1/projects/{project_id}/messages", headers=f_other_headers)
        self.assertEqual(other_chat.status_code, 403)

        # 7. Target freelancer accepts invitation
        acc_res = self.client.post(f"/api/v1/opportunities/{project_id}/respond", json={"status": "accepted"}, headers=f_headers)
        self.assertEqual(acc_res.status_code, 200)

        # 8. Two-way chat with unread count
        msg1 = self.client.post(f"/api/v1/projects/{project_id}/messages", json={"content": "مرحباً بالمهندس"}, headers=c_headers)
        self.assertEqual(msg1.status_code, 200)
        convs_f = self.client.get("/api/v1/conversations", headers=f_headers)
        self.assertEqual(convs_f.json()["data"][0]["unread_count"], 1)

        msgs_f = self.client.get(f"/api/v1/projects/{project_id}/messages", headers=f_headers)
        self.assertEqual(len(msgs_f.json()["data"]), 1)
        self.assertFalse(msgs_f.json()["data"][0]["is_me"])

        msg2 = self.client.post(f"/api/v1/projects/{project_id}/messages", json={"content": "أهلاً بك، سأبدأ الآن"}, headers=f_headers)
        self.assertEqual(msg2.status_code, 200)

        # 9. Task status update & deliverable submission & review
        fl_tasks = self.client.get("/api/v1/freelancer/tasks", headers=f_headers).json()["data"]
        self.assertGreater(len(fl_tasks), 0)
        task_id = fl_tasks[0]["id"]

        st_res = self.client.put(f"/api/v1/tasks/{task_id}/status", json={"status": "in_progress"}, headers=f_headers)
        self.assertEqual(st_res.status_code, 200)

        sub_res = self.client.post(f"/api/v1/tasks/{task_id}/deliverables", json={
            "task_id": task_id,
            "file_name": "architecture_v1.pdf",
            "notes": "تم تسليم المعمارية"
        }, headers=f_headers)
        self.assertEqual(sub_res.status_code, 200)

        delivs = self.client.get(f"/api/v1/projects/{project_id}/deliverables", headers=c_headers).json()["data"]
        self.assertEqual(len(delivs), 1)
        rev_res = self.client.post(f"/api/v1/deliverables/{delivs[0]['id']}/review", json={
            "status": "approved",
            "notes": "ممتاز"
        }, headers=c_headers)
        self.assertEqual(rev_res.status_code, 200)
