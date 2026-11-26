# CampusCraft

**Skills Meet Opportunity. Talent Builds Together.**

CampusCraft is a full-stack university freelancing and project-delivery marketplace built for Lovely Professional University (LPU). It connects verified student freelancers with campus clients—clubs, faculty coordinators, startups, and peer project leads—through structured work agreements, milestone tracking, skill-weighted matching, and server-verified Razorpay escrow payments.

---

## Key Capabilities

- **Role-Separated Portals (`STUDENT`, `CLIENT`, `ADMIN`)**
  - **Student Hub (`/student`)**: Manage skill proficiencies, showcase portfolio projects, apply to open campus gigs, upload milestone deliverables, and check campus verification status.
  - **Client Hub (`/client`)**: Publish project briefs (`/gigs/create`), inspect incoming student proposals, hire applicants (`Accept & Hire`), and run weighted candidate matching (`/client/matching/[gigId]`).
  - **Admin Portal (`/admin`)**: Review university ID verification uploads via private Supabase Storage signed URLs, moderate gigs/projects/reports, and monitor platform metrics.
- **Weighted Talent Matching Engine (`70 / 20 / 10`)**
  - Ranks student freelancers against gig requirements using **70% required skill overlap**, **20% live availability**, and **10% experience & rating track record**.
- **Work Agreements, Milestones & Deliverables (`/projects/[id]`)**
  - Accepting a proposal automatically generates an agreement, phased project milestones, and an escrow tracking record. Students submit deliverables; only the owning client can approve deliverables, mark milestones complete, and release funds.
- **Server-Verified Razorpay Escrow Gateway (`/payments`)**
  - Creates real Razorpay orders via `/api/payments/gateway/order`, verifies HMAC-SHA256 signatures and live payment capture via Razorpay REST API (`/api/payments/gateway/verify`), processes refunds via Razorpay Refunds API, and supports async webhooks (`/api/payments/gateway/webhook`).
- **Campus Trust, Messaging & Placement Tools**
  - **Campus Verification (`/verification`)**: Private student ID upload (`verification-docs` bucket in Supabase Storage) with admin approval workflow.
  - **Direct Messaging (`/messages`)**: Persistent participant-scoped chat between clients and student applicants.
  - **LPU Placement Eligibility Evaluator (`/eligibility`)**: Academic rules validation + readiness quiz persisted to PostgreSQL.
  - **Analytics & Happenings (`/dashboard`, `/`)**: Live marketplace analytics (`recharts`) and synced LPU Happenings placement/campus updates.

---

## Tech Stack

| Layer | Technology |
| --- | --- |
| Framework | Next.js 16 (App Router), React 18, TypeScript |
| Styling | Tailwind CSS, Lucide Icons, Recharts, Framer Motion |
| Authentication | Clerk (`@clerk/nextjs`) + role-aware session sync |
| Database & ORM | PostgreSQL (Supabase) + Prisma ORM (`5.22`) |
| File Storage | Supabase Storage (public avatars/attachments + private `verification-docs`) |
| Payments | Razorpay Checkout SDK + Server REST Order/Capture/Refund + Webhooks |
| Validation & Testing | Zod + Vitest (`tests/marketplace.test.ts`) |

---

## Project Structure

```text
src/
├── app/
│   ├── api/                 # Route handlers (auth, gigs, proposals, projects, payments, admin, upload, verification)
│   ├── admin/               # Admin moderation & student ID verification queue
│   ├── client/              # Client Hub & 70/20/10 talent matching UI
│   ├── dashboard/           # Live marketplace analytics overview
│   ├── eligibility/         # LPU placement eligibility calculator & quiz
│   ├── freelancers/         # Public campus talent directory & student profiles
│   ├── gigs/                # Gig discovery, gig detail/proposal apply, gig creation
│   ├── messages/            # Direct project & proposal messaging
│   ├── payments/            # Razorpay escrow checkout, receipts & transaction ledger
│   ├── profile/             # Account bio & avatar management
│   ├── projects/[id]/       # Milestone tracking, deliverable reviews, escrow gate & reviews
│   ├── reviews/             # Client reviews & ratings feed
│   ├── sign-in/ & sign-up/  # Clerk auth flows with role selection
│   ├── student/             # Student Hub (skills, portfolio, proposals, active work)
│   └── verification/        # LPU student ID verification upload
├── components/              # Navbar, Footer, PaymentGatewayModal, CampusEvents, UserAvatar
├── context/                 # AuthContext (Clerk sync + notification polling)
├── lib/                     # Prisma singleton, Clerk sync helper, Supabase storage, Zod schemas
└── services/                # Modular business logic (gigs, proposals, matching, milestones, payments, etc.)
prisma/
├── schema.prisma            # PostgreSQL models & relations
└── seed.ts                  # Optional sample seed script
tests/
└── marketplace.test.ts      # Integration test suite across core marketplace & Razorpay modules
```

---

## Getting Started

### 1. Prerequisites

- Node.js **18.18+** (or 20+ LTS)
- PostgreSQL database (Supabase recommended)
- Clerk application keys
- Razorpay Test or Live API keys ([Razorpay Dashboard](https://dashboard.razorpay.com/app/keys))

### 2. Install Dependencies

```bash
npm install
```

### 3. Configure Environment Variables

Copy `.env.example` to `.env` and fill in your credentials:

```bash
cp .env.example .env
```

Required variables:

- **Supabase & PostgreSQL:** `NEXT_PUBLIC_SUPABASE_URL`, `NEXT_PUBLIC_SUPABASE_ANON_KEY`, `SUPABASE_SERVICE_ROLE_KEY`, `DATABASE_URL`, `DIRECT_URL`
- **Clerk Auth:** `NEXT_PUBLIC_CLERK_PUBLISHABLE_KEY`, `CLERK_SECRET_KEY`, `NEXT_PUBLIC_CLERK_SIGN_IN_URL`, `NEXT_PUBLIC_CLERK_SIGN_UP_URL`
- **Razorpay Gateway:** `RAZORPAY_KEY_ID`, `RAZORPAY_KEY_SECRET` (plus optional `RAZORPAY_WEBHOOK_SECRET` for `/api/payments/gateway/webhook`)
- **Campus Rules & Admin:** `ALLOWED_UNIVERSITY_DOMAINS`, `ADMIN_EMAIL`

### 4. Push Schema & Generate Prisma Client

```bash
npx prisma generate
npx prisma db push
```

Optional seed data:

```bash
npm run prisma:seed
```

### 5. Run the Development Server

```bash
npm run dev
```

> **Windows / OneDrive note:** If running inside a cloud-synced OneDrive folder on Windows, pass `--webpack` if Turbopack encounters filesystem junction errors:
>
> ```bash
> npx next dev --webpack -p 3000
> npx next build --webpack
> ```

---

## Verification & Testing

Run the integration test suite (requires valid `DATABASE_URL`):

```bash
npm test
```

Run TypeScript validation and production build:

```bash
npx tsc --noEmit
npx next build --webpack
```

---

## Author

Built by **Chirag** — [GitHub Repository](https://github.com/iChirag08/CampusCraft)
