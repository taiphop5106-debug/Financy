# FundBridge — System Architecture, ER Diagram, Sitemap & MVP Roadmap

## 1. System Architecture

```mermaid
flowchart TD
    User["User Browser (TH/EN, Responsive)"] --> NextApp["Next.js App Router (Frontend + Server API)"]
    NextApp --> AuthRBAC["Auth & RBAC Middleware (7 Roles)"]
    NextApp --> PublicAPI["Public & Campaign APIs"]
    NextApp --> WorkflowAPI["Beneficiary / Verification / Admin APIs"]
    NextApp --> DonationAPI["Donation & Sandbox Webhook API (Idempotent)"]
    NextApp --> MatchingAPI["Backend Smart Matching & Anomaly Engine"]
    
    AuthRBAC --> DataLayer["Repository / Data Access Layer"]
    PublicAPI --> DataLayer
    WorkflowAPI --> DataLayer
    DonationAPI --> DataLayer
    MatchingAPI --> DataLayer

    DataLayer --> LocalDB["MVP: Local Persistent Store (JSON + Audit Log)"]
    DataLayer -.->|"Production Target"| SupaDB["PostgreSQL + Row Level Security (Supabase)"]
    DataLayer -.->|"Production Target"| PrivateStorage["Private Storage (Verification Docs)"]
    DonationAPI -.->|"Production Target"| PaymentGW["Licensed Payment Gateway + Webhook"]
    MatchingAPI -.->|"Optional Backend LLM"| LLMAPI["External LLM API (Backend Only)"]
```

### Design Principles
- **Adapter Pattern:** แยก `PaymentGatewayAdapter` และ `AIProviderAdapter` เพื่อเปลี่ยนผู้ให้บริการได้โดยไม่ต้องแก้ Core Business Logic
- **Security Boundaries:** ข้อมูลเอกสารยืนยันตัวตนไม่ถูกส่งออกใน Public API; Webhook ตรวจสอบ Signature และใช้ Idempotency Key ป้องกันการบันทึกซ้ำ

---

## 2. Database ER Diagram (PostgreSQL + RLS)

```mermaid
erDiagram
    profiles ||--o{ user_roles : has
    profiles ||--o| organizations : manages
    profiles ||--o| beneficiaries : registers
    profiles ||--o| donor_preferences : sets
    profiles ||--o| reward_accounts : owns

    beneficiaries ||--o{ aid_requests : submits
    aid_requests ||--o| campaigns : becomes
    organizations ||--o{ campaigns : organizes
    campaign_categories ||--o{ campaigns : categorizes

    campaigns ||--o{ verification_cases : undergoes
    verification_cases ||--o{ verification_documents : includes

    campaigns ||--o{ donations : receives
    donations ||--o{ payment_transactions : settles_via
    campaigns ||--o{ disbursements : pays_out
    campaigns ||--o{ expense_reports : logs
    campaigns ||--o{ impact_updates : reports
    impact_updates ||--o{ impact_evidence : attaches

    reward_accounts ||--o{ reward_ledger : records
    rewards ||--o{ redemptions : redeemed_in
    reward_accounts ||--o{ redemptions : claims

    profiles ||--o{ matching_recommendations : receives
    campaigns ||--o{ matching_recommendations : matched_to
    profiles ||--o{ notifications : receives
    campaigns ||--o{ complaints : reported_in
    profiles ||--o{ audit_logs : performs
    profiles ||--o{ consent_records : grants
```

ดู SQL Schema ฉบับสมบูรณ์พร้อม Primary Keys, Foreign Keys, Indexes, Constraints และ Row Level Security (RLS) ได้ที่ [supabase/migrations/001_initial_schema.sql](file:///c:/FIN%20Platform/supabase/migrations/001_initial_schema.sql)

---

## 3. UI Sitemap & Wireframe Structure

1. **Landing Page (`/`)**: Hero + Value Prop + Trust Metrics (Demo labeled) + Featured Verified Campaigns + How It Works + Business Model Transparency
2. **Explore Campaigns (`/campaigns`)**: Search bar + Category/Province/Budget/Urgency/Verification Status filters + Smart Match toggle
3. **Campaign Detail (`/campaigns/[id]`)**: Story, Verification Badge & Audit Timestamp, Budget Breakdown, Confirmed vs Pending vs Disbursed Fund Bar, Expense Reports, Impact Updates, Support CTA, Report Suspicious button
4. **Sign Up / Sign In (`/auth`)**: Role-aware onboarding + Consent check + Demo role switcher (clearly labeled for MVP testing)
5. **Donor Dashboard (`/dashboard/donor`)**: Donation history, Receipts, Impact summary, Matching preferences
6. **Donation Checkout (`/donate/[campaignId]`)**: Preset/Custom amount, Currency display (with FX reference), Fee & Net breakdown, Anonymous & Encouragement message, Sandbox Payment Simulator + Webhook trigger
7. **Beneficiary Application (`/beneficiary/apply` & `/dashboard/beneficiary`)**: Multi-section aid request form, Budget line items, Private document upload metadata, Live status tracker & Additional Info response
8. **Organizer Dashboard (`/dashboard/organizer`)**: Manage campaigns, Submit expense reports, Post impact updates & evidence
9. **Verification Center (`/verification`)**: Verifier queue, Document/Budget checklist, AI Anomaly flags (advisory only), Approve / Request Info / Reject / Suspend with mandatory reason
10. **Impact Report (`/impact`)**: Platform-wide Impact Dashboard (Recharts), Category & Province breakdown, Verified outcomes
11. **Rewards Center (`/rewards`)**: FundBridge Points balance, Tier status, Ledger history, Partner reward catalog & redemption (non-cash policy clearly stated)
12. **Admin Dashboard (`/admin`)**: KPI cards, Anomaly transactions, Complaints queue, User/Role management, Revenue/Fee/Cost summary, CSV Export
13. **Profile & Settings (`/settings`)**: Language (TH/EN), Preferred Currency, Matching Preferences, PDPA Consent Management
14. **Info & Policy Pages (`/how-it-works`, `/about`, `/faq`, `/contact`, `/policies`)**

---

## 4. MVP Roadmap (Phases 1–9)

- **Phase 1:** Project Setup, Design Tokens, Auth & 7-Role RBAC
- **Phase 2:** Campaign Management & Public Discovery (TH/EN)
- **Phase 3:** Beneficiary Application & Admin/Verifier Verification Center
- **Phase 4:** Sandbox Donation Flow, Idempotency & Webhook Verification
- **Phase 5:** Fund Tracking (Confirmed/Pending/Disbursed) & Impact Reporting
- **Phase 6:** Explainable Smart Matching Engine & Verifier Anomaly Advisory
- **Phase 7:** FundBridge Points & Partner Rewards Ecosystem
- **Phase 8:** International Donor Support (TH/EN + Multi-Currency Display)
- **Phase 9:** Security Hardening, Automated Tests & Deployment Verification
