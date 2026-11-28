import requests, uuid

BASE = 'http://localhost:8000/api/v1'

suffix = str(uuid.uuid4())[:8]
owner_email = f'owner_{suffix}@munjiz.com'
dev_email = f'dev_{suffix}@munjiz.com'

print('=== 1. REGISTER ACCOUNT A (PROJECT OWNER) ===')
res_a = requests.post(f'{BASE}/auth/register', json={
    'full_name': 'فيصل بن عبدالله',
    'email': owner_email,
    'password': 'Password@123',
    'role': 'client',
    'phone': '0551122334'
}).json()
assert res_a['success'], f'Failed: {res_a}'
token_a = res_a['data']['token']
user_a = res_a['data']['user']
print('✓ Registered Owner:', user_a['full_name'], user_a['id'])

print('\n=== 2. REGISTER ACCOUNT B (FREELANCER) ===')
res_b = requests.post(f'{BASE}/auth/register', json={
    'full_name': 'عمر التميمي',
    'email': dev_email,
    'password': 'Password@123',
    'role': 'freelancer',
    'phone': '0559988776'
}).json()
assert res_b['success'], f'Failed: {res_b}'
token_b = res_b['data']['token']
user_b = res_b['data']['user']
print('✓ Registered Freelancer:', user_b['full_name'], user_b['id'])

# Check freelancer profile
fl_profile = requests.get(f'{BASE}/freelancer/profile', headers={'Authorization': f'Bearer {token_b}'}).json()
fl_id = fl_profile['data']['id']
print('✓ Freelancer Profile ID:', fl_id, '| Name:', fl_profile['data']['name'])

print('\n=== 3. PROJECT OWNER SUBMITS PROJECT & TRIGGERS AI ===')
create_res = requests.post(f'{BASE}/projects', json={
    'title': 'تطبيق إدارة وتأجير المعدات الثقيلة',
    'description': 'منصة متكاملة لربط شركات المقاولات بمزودي المعدات الثقيلة مع عقود تشغيل وتتبع الـ GPS والدفع.',
    'category': 'خدمات وإنشاءات',
    'project_type': 'تطبيق جوال Flutter',
    'budget_min': 4000,
    'budget_max': 6000,
    'currency': 'USD'
}, headers={'Authorization': f'Bearer {token_a}'}).json()
assert create_res['success']
proj_id = create_res['data']['id']
print('✓ Project Created:', create_res['data']['title'], '| ID:', proj_id)

print('\n=== 4. AI AGENTS PIPELINE EXECUTION ===')
# Get clarification questions
clarif_res = requests.get(f'{BASE}/projects/{proj_id}/clarification', headers={'Authorization': f'Bearer {token_a}'}).json()
print('✓ AI Clarification Questions Generated:', len(clarif_res['data']))

# Submit answers
if clarif_res['data']:
    q_id = clarif_res['data'][0]['id']
    requests.post(f'{BASE}/projects/{proj_id}/clarification/answers', json={'answers': {q_id: 'تطبيق جوال Flutter متكامل'}}, headers={'Authorization': f'Bearer {token_a}'})

# Approve requirements & run Planning, Estimation, Matching, Quality
approve_res = requests.post(f'{BASE}/projects/{proj_id}/approve', headers={'Authorization': f'Bearer {token_a}'}).json()
assert approve_res['success']
print('✓ AI Planning & Matching Complete:', approve_res['message'])

# Verify Plan (WBS)
plan_res = requests.get(f'{BASE}/projects/{proj_id}/plan', headers={'Authorization': f'Bearer {token_a}'}).json()
phases = plan_res['data']['phases']
total_tasks = sum(len(p['tasks']) for p in phases)
print(f'✓ Generated WBS Phases: {len(phases)} phases, {total_tasks} tasks')

# Verify Estimate
est_res = requests.get(f'{BASE}/projects/{proj_id}/estimate', headers={'Authorization': f'Bearer {token_a}'}).json()
print(f'✓ Generated Estimate: {est_res["data"]["cost_min"]} - {est_res["data"]["cost_max"]} {est_res["data"]["currency"]} ({est_res["data"]["suggested_duration_days"]} days)')

# Verify Matching & Invite Freelancer B
matches_res = requests.get(f'{BASE}/projects/{proj_id}/matches', headers={'Authorization': f'Bearer {token_a}'}).json()
print(f'✓ Evaluated Freelancer Matches: {len(matches_res["data"])} candidates')

# Invite specifically Freelancer B
invite_res = requests.post(f'{BASE}/projects/{proj_id}/invite', json={
    'freelancer_id': fl_id,
    'message': 'يسرنا دعوتك لتنفيذ مشروع المعدات الثقيلة'
}, headers={'Authorization': f'Bearer {token_a}'}).json()
assert invite_res['success']
print('✓ Work Request Sent to Freelancer B:', invite_res['message'])

print('\n=== 5. FREELANCER DASHBOARD & REAL NOTIFICATIONS ===')
fl_dash = requests.get(f'{BASE}/freelancer/dashboard', headers={'Authorization': f'Bearer {token_b}'}).json()
invitations = fl_dash['data']['invitations']
print('✓ Freelancer Dashboard Loaded with Real User:', fl_dash['data']['user_name'])
print('✓ Pending Invitations in Freelancer Dashboard:', len(invitations))
assert len(invitations) >= 1, 'Freelancer should have received invitation'
assert invitations[0]['project_id'] == proj_id, 'Invitation must match project'

fl_notifs = requests.get(f'{BASE}/notifications', headers={'Authorization': f'Bearer {token_b}'}).json()
print('✓ Real Notifications Received by Freelancer:', len(fl_notifs['data']))
assert len(fl_notifs['data']) >= 1
print('  Notification Title:', fl_notifs['data'][0]['title'])

print('\n=== 6. FREELANCER ACCEPTS INVITATION ===')
accept_res = requests.post(f'{BASE}/opportunities/{proj_id}/respond', json={'status': 'accepted'}, headers={'Authorization': f'Bearer {token_b}'}).json()
assert accept_res['success']
print('✓ Freelancer Accepted Request:', accept_res['message'])

# Verify Project is now in_progress and assigned to Freelancer B
proj_details = requests.get(f'{BASE}/projects/{proj_id}', headers={'Authorization': f'Bearer {token_a}'}).json()
assert proj_details['data']['status'] == 'in_progress'
assert proj_details['data']['freelancer_name'] == 'عمر التميمي'
print('✓ Project Owner Sees Updated Status: in_progress, Assigned to:', proj_details['data']['freelancer_name'])

# Verify Project Owner received notification of acceptance
owner_notifs = requests.get(f'{BASE}/notifications', headers={'Authorization': f'Bearer {token_a}'}).json()
print('✓ Project Owner Real Notifications:', len(owner_notifs['data']))
print('  Owner Notification Title:', owner_notifs['data'][0]['title'])

print('\n=== 7. REAL-TIME MESSAGING BETWEEN OWNER & FREELANCER ===')
# Owner sends message
msg_1 = requests.post(f'{BASE}/projects/{proj_id}/messages', json={'content': 'أهلاً مهندس عمر، مبارك بدء المشروع.'}, headers={'Authorization': f'Bearer {token_a}'}).json()
assert msg_1['success']
print('✓ Owner Sent Message:', msg_1['data']['content'])

# Freelancer checks messages
fl_msgs = requests.get(f'{BASE}/projects/{proj_id}/messages', headers={'Authorization': f'Bearer {token_b}'}).json()
assert len(fl_msgs['data']) == 1
assert fl_msgs['data'][0]['is_me'] == False, 'Message was from owner, so is_me must be False for freelancer'
print('✓ Freelancer Read Message from Owner (is_me = False):', fl_msgs['data'][0]['content'])

# Freelancer sends reply
msg_2 = requests.post(f'{BASE}/projects/{proj_id}/messages', json={'content': 'أهلاً فيصل، سأبدأ اليوم بتصميم معمارية النظام ورفع تقرير المرحلة الأولى.'}, headers={'Authorization': f'Bearer {token_b}'}).json()
assert msg_2['success']
print('✓ Freelancer Sent Reply:', msg_2['data']['content'])

# Owner checks messages
owner_msgs = requests.get(f'{BASE}/projects/{proj_id}/messages', headers={'Authorization': f'Bearer {token_a}'}).json()
assert len(owner_msgs['data']) == 2
assert owner_msgs['data'][1]['is_me'] == False
assert owner_msgs['data'][0]['is_me'] == True
print('✓ Owner Read Freelancer Reply (2 messages verified in DB):', owner_msgs['data'][1]['content'])

print('\n=== 8. MULTIPLE CONVERSATIONS PERSISTENCE ===')
convs_a = requests.get(f'{BASE}/conversations', headers={'Authorization': f'Bearer {token_a}'}).json()
print('✓ Owner Active Conversations Count:', len(convs_a['data']))
print('  Conversation Partner:', convs_a['data'][0]['other_user_name'], '| Last Message:', convs_a['data'][0]['last_message'])

convs_b = requests.get(f'{BASE}/conversations', headers={'Authorization': f'Bearer {token_b}'}).json()
print('✓ Freelancer Active Conversations Count:', len(convs_b['data']))
print('  Conversation Partner:', convs_b['data'][0]['other_user_name'], '| Last Message:', convs_b['data'][0]['last_message'])

print('\n============================================================')
print('🎉 ALL 8 REAL END-TO-END VERIFICATION STAGES PASSED 100%! 🎉')
print('============================================================')
