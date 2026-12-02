# FundBridge — Product Requirements Document (PRD)
**Tagline:** Global Support. Local Impact.  
**Version:** 1.0 (MVP)  
**Default Language:** Thai (TH) with English (EN) support

---

## 1. Problem Statement (คำชี้แจงปัญหา)

ในประเทศไทย บุคคล ชุมชน และโครงการเพื่อสังคมขนาดเล็กจำนวนมากที่ต้องการความช่วยเหลือด้านการศึกษา สุขภาพ ภัยพิบัติ อาชีพ และการพัฒนาชุมชน มักประสบปัญหา 3 ประการหลัก:
1. **การเข้าถึงแหล่งทุนที่จำกัด:** ขาดช่องทางที่เชื่อมโยงกับผู้สนับสนุนทั้งในประเทศและต่างประเทศอย่างเป็นระบบและน่าเชื่อถือ
2. **ความกังวลด้านความโปร่งใสของเงินบริจาค:** ผู้สนับสนุนจำนวนมากลังเลที่จะบริจาค เนื่องจากไม่มั่นใจว่าโครงการมีตัวตนจริงหรือไม่ เงินถูกหักค่าธรรมเนียมเท่าใด และเงินถูกนำไปใช้ตรงตามวัตถุประสงค์หรือไม่
3. **การขาดระบบติดตามผลลัพธ์ (Impact Accountability):** หลังการบริจาค มักไม่มีรายงานการใช้จ่ายแยกตามหมวดหมู่ หลักฐานการใช้เงิน หรือผลลัพธ์เชิงประจักษ์ที่ตรวจสอบได้

---

## 2. Value Proposition (คุณค่าที่ส่งมอบ)

**FundBridge** คือแพลตฟอร์ม Financial Inclusion & Social Impact ที่เชื่อมโยงผู้สนับสนุนจากทั่วโลกเข้ากับโครงการที่ผ่านการตรวจสอบในประเทศไทย ด้วย:
- **Verified Trust:** ทุกโครงการและผู้ขอรับความช่วยเหลือต้องผ่านขั้นตอน Identity, Document, Project และ Budget Verification พร้อมป้ายสถานะที่สะท้อนข้อเท็จจริง
- **Radical Transparency:** แสดงยอดบริจาค ค่าธรรมเนียม ยอดสุทธิ สถานะการจ่ายเงิน (Disbursement) และหลักฐานการใช้จ่ายแยกตามหมวดหมู่
- **Explainable Smart Matching:** ระบบ AI แนะนำโครงการที่ตรงกับความสนใจของผู้สนับสนุนพร้อมเหตุผลที่ตรวจสอบได้ โดยไม่ใช้ข้อมูลอ่อนไหวและไม่จัดอันดับตามการจ่ายเงินโปรโมต
- **Global Accessibility:** รองรับภาษาไทย/อังกฤษ และการแสดงผลสกุลเงินต่างประเทศพร้อมอัตราแลกเปลี่ยนอ้างอิงและยอดสุทธิโดยประมาณ

---

## 3. User Personas (กลุ่มผู้ใช้งานหลัก)

| Persona | บทบาท | เป้าหมายหลัก | Pain Points |
| :--- | :--- | :--- | :--- |
| **คุณนิดา (Local Donor)** | พนักงานออฟฟิศในกรุงเทพฯ | อยากสนับสนุนโครงการการศึกษา/ภัยพิบัติที่เชื่อถือได้และเห็นผลจริง | กลัวโครงการปลอม อยากรู้ว่าเงินถึงมือผู้รับจริงหรือไม่ |
| **Alex (International Donor)** | ผู้สนับสนุนจากสิงคโปร์/ยุโรป | อยากช่วยชุมชนในไทย เข้าใจยอดเงินเป็น USD/EUR/SGD | อ่านภาษาไทยไม่ออก ไม่เข้าใจค่าธรรมเนียมแปลงสกุลเงิน |
| **ลุงสมชาย / น้องพลอย (Beneficiary)** | ผู้ประสบภัย / นักเรียนขาดแคลน | ยื่นคำขอรับความช่วยเหลือที่เข้าใจง่ายและติดตามสถานะได้ | ขั้นตอนซับซ้อน กังวลเรื่องความเป็นส่วนตัวของเอกสาร |
| **ครูแพรว (Organizer)** | ผู้นำชุมชน / มูลนิธิท้องถิ่น | สร้างโครงการระดมทุนและรายงานความคืบหน้าอย่างเป็นระบบ | ขาดเครื่องมือบริหารโครงการและจัดทำรายงานผล |
| **คุณวิชัย (Verifier)** | เจ้าหน้าที่ตรวจสอบ | ตรวจเอกสาร ตรวจสอบงบประมาณ และบันทึก Audit Log | เอกสารกระจัดกระจาย ตรวจความผิดปกติได้ช้า |
| **คุณธนา (Admin / Super Admin)** | ผู้ดูแลระบบและ Compliance | ดูแลภาพรวม ธุรกรรม ข้อร้องเรียน และสิทธิ์ระบบ | ต้องส่งออกรายงานตรวจสอบและคุมสิทธิ์ตาม RBAC |

---

## 4. User Journey & User Flow

### 4.1 Donor Journey
`Landing Page` → `Explore Campaigns (Search/Filter/Smart Match)` → `Campaign Detail (Verify Status, Budget Breakdown, Updates)` → `Donation Checkout (Select Amount, Currency Display, Anonymous Option, Message)` → `Sandbox Payment Provider` → `Webhook Verification (Idempotent)` → `Receipt / Confirmation + FundBridge Points` → `Donor Dashboard & Impact Report`

### 4.2 Beneficiary & Organizer Workflow
`Sign Up / Sign In` → `Beneficiary Application (Needs, Budget Breakdown, Private Documents)` → `Draft` → `Submitted` → `Under Review` → (`Additional Information Required` ↔ `Submitted`) → `Approved` → `Published` → `Fundraising` → `Funded / Partially Funded` → `Disbursed` → `Impact Reporting` → `Completed`  
*(สถานะพิเศษ: `Rejected`, `Suspended`, `Cancelled` พร้อมบันทึกเหตุผลและ Audit Log)*

---

## 5. Feature Specification (MVP vs Production/Advanced)

| Module | MVP Scope (สร้างในเฟสนี้) | Production / Advanced Scope (อนาคต) |
| :--- | :--- | :--- |
| **Auth & RBAC** | Email/Demo Role Auth, 7 Roles (Visitor, Donor, Beneficiary, Organizer, Verifier, Admin, Super Admin), Frontend & API RBAC Guards | Supabase Auth + MFA/SSO + KYC e-KYC Provider Integration |
| **Public Discovery** | Landing, Explore, Search/Filter (หมวดหมู่, พื้นที่, งบ, ความเร่งด่วน, สถานะ), Detail, How It Works, About, FAQ, Contact, Policies | Full-text PostgreSQL Trigram Search + SEO SSR Cache |
| **Beneficiary & Organizer** | ยื่นคำร้อง, แจกแจงงบ, แนบเอกสาร (Private metadata), Status Workflow ครบทุกสถานะ, Organizer Dashboard | Real Private Object Storage (Supabase Storage Signed URLs) |
| **Trust & Verification** | Verification Center, ป้ายสถานะ, Report Suspicious Campaign, Complaints, Audit Logs | Automated Document OCR & AML Screening API |
| **Smart Matching (AI)** | Explainable matching engine บน Backend, User Preferences, Anomaly Flagging for Verifiers | LLM API Integration via Backend (`OPENAI_API_KEY` / `GEMINI_API_KEY`) + Vector Embeddings |
| **Donation & Payment** | Sandbox Checkout, Idempotency Key, Webhook Verification, Fee/Net Separation, Anonymous & Message | Licensed Payment Gateway (Omise / Stripe / 2C2P) + Cross-border Settlement |
| **Fund & Impact Tracking** | Confirmed vs Pending vs Disbursed balances, Expense Reports, Impact Updates & Evidence, Impact Dashboard | Bank/Disbursement API Reconciliation |
| **Rewards & Points** | FundBridge Points Ledger, Tiers, Partner Rewards Redemption, Anti-abuse rules (non-cash, non-transferable) | Partner Voucher API Integration |
| **International Support** | TH/EN i18n, Multi-currency display (THB, USD, EUR, SGD, GBP, JPY) with reference FX timestamp | Live FX Rate Feed + Multi-currency Gateway Checkout |
| **Admin Dashboard** | KPI Overview, Pending Reviews, Anomaly Transactions, Complaints, Member/Reward Management, CSV Export | Automated Regulatory Reporting |
