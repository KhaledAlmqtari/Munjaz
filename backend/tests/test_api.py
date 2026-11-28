import unittest
from fastapi.testclient import TestClient
from app.main import app

class TestMunjizBackendAPI(unittest.TestCase):
    def setUp(self):
        self.client = TestClient(app)

    def test_health_check(self):
        res = self.client.get("/")
        self.assertEqual(res.status_code, 200)
        self.assertEqual(res.json()["status"], "online")

    def test_dashboard_and_users(self):
        res = self.client.get("/api/v1/client/dashboard")
        self.assertEqual(res.status_code, 200)
        self.assertIn("stats", res.json()["data"])

    def test_full_project_pipeline(self):
        # 1. Create project
        create_res = self.client.post("/api/v1/projects", json={
            "title": "منصة إدارة العقارات والمستأجرين",
            "description": "تطبيق جوال يساعد الملاك في تسجيل الشقق والمستأجرين وتوثيق الدفعات ومتابعة الصيانة",
            "category": "إدارة العقارات",
            "project_type": "تطبيق جوال",
            "budget_min": 3000,
            "budget_max": 5000,
            "currency": "USD"
        })
        self.assertEqual(create_res.status_code, 200)
        project_id = create_res.json()["data"]["id"]

        # 2. Check clarification questions
        q_res = self.client.get(f"/api/v1/projects/{project_id}/clarification")
        self.assertEqual(q_res.status_code, 200)
        questions = q_res.json()["data"]
        self.assertGreater(len(questions), 0)

        # 3. Answer questions
        ans_res = self.client.post(f"/api/v1/projects/{project_id}/clarification/answers", json={
            "answers": {questions[0]["id"]: "نعم، دعم التخزين المحلي المؤقت"}
        })
        self.assertEqual(ans_res.status_code, 200)

        # 4. Check requirements
        req_res = self.client.get(f"/api/v1/projects/{project_id}/requirements")
        self.assertEqual(req_res.status_code, 200)
        self.assertGreater(len(req_res.json()["data"]), 0)

        # 5. Approve requirements and run full pipeline
        app_res = self.client.post(f"/api/v1/projects/{project_id}/approve")
        self.assertEqual(app_res.status_code, 200)

        # 6. Check plan
        plan_res = self.client.get(f"/api/v1/projects/{project_id}/plan")
        self.assertEqual(plan_res.status_code, 200)
        self.assertGreater(len(plan_res.json()["data"]["phases"]), 0)

        # 7. Check estimate
        est_res = self.client.get(f"/api/v1/projects/{project_id}/estimate")
        self.assertEqual(est_res.status_code, 200)
        self.assertGreater(est_res.json()["data"]["cost_min"], 0)

        # 8. Check matches
        match_res = self.client.get(f"/api/v1/projects/{project_id}/matches")
        self.assertEqual(match_res.status_code, 200)
        self.assertGreater(len(match_res.json()["data"]), 0)

        # 9. Check quality
        q_res = self.client.get(f"/api/v1/projects/{project_id}/quality")
        self.assertEqual(q_res.status_code, 200)
        self.assertTrue(q_res.json()["data"]["is_approved"])

        # 10. Check final report
        rep_res = self.client.get(f"/api/v1/projects/{project_id}/report")
        self.assertEqual(rep_res.status_code, 200)
        self.assertIn("project_title", rep_res.json()["data"])

if __name__ == "__main__":
    unittest.main()
