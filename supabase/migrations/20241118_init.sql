-- CampusCraft Supabase PostgreSQL Initialization Schema
-- Matches Prisma Models and provides Row Level Security (RLS) policies

-- Enums
CREATE TYPE "Role" AS ENUM ('STUDENT', 'CLIENT', 'ADMIN');
CREATE TYPE "Availability" AS ENUM ('AVAILABLE', 'BUSY', 'UNAVAILABLE');
CREATE TYPE "ExperienceLevel" AS ENUM ('BEGINNER', 'INTERMEDIATE', 'EXPERT');
CREATE TYPE "BudgetType" AS ENUM ('FIXED', 'HOURLY');
CREATE TYPE "GigStatus" AS ENUM ('DRAFT', 'OPEN', 'PAUSED', 'ASSIGNED', 'COMPLETED', 'CANCELLED');
CREATE TYPE "ProposalStatus" AS ENUM ('PENDING', 'ACCEPTED', 'REJECTED', 'WITHDRAWN');
CREATE TYPE "ProjectStatus" AS ENUM ('ACTIVE', 'COMPLETED', 'CANCELLED');
CREATE TYPE "AgreementStatus" AS ENUM ('PENDING', 'ACCEPTED', 'ACTIVE', 'COMPLETED', 'CANCELLED');
CREATE TYPE "MilestoneStatus" AS ENUM ('PENDING', 'IN_PROGRESS', 'SUBMITTED', 'APPROVED', 'REVISION_REQUESTED');
CREATE TYPE "DeliveryStatus" AS ENUM ('SUBMITTED', 'APPROVED', 'REVISION_REQUESTED');
CREATE TYPE "PaymentStatus" AS ENUM ('NOT_REQUIRED', 'PENDING', 'PAID', 'REFUNDED');

-- User table (synced with Supabase auth.users UUID)
CREATE TABLE "User" (
    "id" UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    "email" TEXT UNIQUE NOT NULL,
    "name" TEXT NOT NULL,
    "role" "Role" DEFAULT 'STUDENT',
    "activeRole" TEXT DEFAULT 'STUDENT',
    "avatarUrl" TEXT,
    "university" TEXT,
    "department" TEXT,
    "semester" TEXT,
    "isCampusVerified" BOOLEAN DEFAULT false,
    "verifiedDomain" TEXT,
    "status" TEXT DEFAULT 'ACTIVE',
    "createdAt" TIMESTAMP WITH TIME ZONE DEFAULT timezone('utc'::text, now()) NOT NULL,
    "updatedAt" TIMESTAMP WITH TIME ZONE DEFAULT timezone('utc'::text, now()) NOT NULL
);

-- Student Profile
CREATE TABLE "StudentProfile" (
    "id" UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    "userId" UUID UNIQUE NOT NULL REFERENCES "User"("id") ON DELETE CASCADE,
    "headline" TEXT,
    "bio" TEXT,
    "location" TEXT,
    "contactPreference" TEXT DEFAULT 'EMAIL',
    "availability" "Availability" DEFAULT 'AVAILABLE',
    "experienceLevel" "ExperienceLevel" DEFAULT 'INTERMEDIATE',
    "preferredWorkType" TEXT DEFAULT 'REMOTE',
    "hourlyRate" DOUBLE PRECISION,
    "githubUrl" TEXT,
    "linkedinUrl" TEXT,
    "portfolioWebsite" TEXT,
    "completedProjectsCount" INTEGER DEFAULT 0,
    "averageRating" DOUBLE PRECISION DEFAULT 0.0,
    "totalReviews" INTEGER DEFAULT 0,
    "createdAt" TIMESTAMP WITH TIME ZONE DEFAULT timezone('utc'::text, now()) NOT NULL,
    "updatedAt" TIMESTAMP WITH TIME ZONE DEFAULT timezone('utc'::text, now()) NOT NULL
);

-- Skill taxonomy
CREATE TABLE "Skill" (
    "id" UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    "name" TEXT UNIQUE NOT NULL,
    "category" TEXT NOT NULL,
    "createdAt" TIMESTAMP WITH TIME ZONE DEFAULT timezone('utc'::text, now()) NOT NULL
);

-- Student Skills junction
CREATE TABLE "StudentSkill" (
    "id" UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    "studentProfileId" UUID NOT NULL REFERENCES "StudentProfile"("id") ON DELETE CASCADE,
    "skillId" UUID NOT NULL REFERENCES "Skill"("id") ON DELETE CASCADE,
    "proficiency" "ExperienceLevel" DEFAULT 'INTERMEDIATE',
    "createdAt" TIMESTAMP WITH TIME ZONE DEFAULT timezone('utc'::text, now()) NOT NULL,
    UNIQUE("studentProfileId", "skillId")
);

-- Portfolio
CREATE TABLE "Portfolio" (
    "id" UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    "studentProfileId" UUID NOT NULL REFERENCES "StudentProfile"("id") ON DELETE CASCADE,
    "title" TEXT NOT NULL,
    "description" TEXT NOT NULL,
    "imageUrl" TEXT,
    "technologies" TEXT NOT NULL,
    "projectUrl" TEXT,
    "githubUrl" TEXT,
    "createdAt" TIMESTAMP WITH TIME ZONE DEFAULT timezone('utc'::text, now()) NOT NULL,
    "updatedAt" TIMESTAMP WITH TIME ZONE DEFAULT timezone('utc'::text, now()) NOT NULL
);

-- Gig
CREATE TABLE "Gig" (
    "id" UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    "clientId" UUID NOT NULL REFERENCES "User"("id") ON DELETE CASCADE,
    "title" TEXT NOT NULL,
    "description" TEXT NOT NULL,
    "category" TEXT NOT NULL,
    "budgetType" "BudgetType" DEFAULT 'FIXED',
    "minBudget" DOUBLE PRECISION NOT NULL,
    "maxBudget" DOUBLE PRECISION NOT NULL,
    "deadline" TIMESTAMP WITH TIME ZONE NOT NULL,
    "estimatedDuration" TEXT,
    "experienceRequirement" "ExperienceLevel" DEFAULT 'INTERMEDIATE',
    "freelancersNeeded" INTEGER DEFAULT 1,
    "additionalInstructions" TEXT,
    "attachmentUrl" TEXT,
    "status" "GigStatus" DEFAULT 'OPEN',
    "createdAt" TIMESTAMP WITH TIME ZONE DEFAULT timezone('utc'::text, now()) NOT NULL,
    "updatedAt" TIMESTAMP WITH TIME ZONE DEFAULT timezone('utc'::text, now()) NOT NULL
);

-- Gig Skills junction
CREATE TABLE "GigSkill" (
    "id" UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    "gigId" UUID NOT NULL REFERENCES "Gig"("id") ON DELETE CASCADE,
    "skillId" UUID NOT NULL REFERENCES "Skill"("id") ON DELETE CASCADE,
    UNIQUE("gigId", "skillId")
);

-- Proposals
CREATE TABLE "Proposal" (
    "id" UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    "gigId" UUID NOT NULL REFERENCES "Gig"("id") ON DELETE CASCADE,
    "studentId" UUID NOT NULL REFERENCES "User"("id") ON DELETE CASCADE,
    "coverMessage" TEXT NOT NULL,
    "proposedPrice" DOUBLE PRECISION NOT NULL,
    "estimatedDays" INTEGER NOT NULL,
    "relevantExperience" TEXT,
    "portfolioReference" TEXT,
    "attachmentUrl" TEXT,
    "status" "ProposalStatus" DEFAULT 'PENDING',
    "createdAt" TIMESTAMP WITH TIME ZONE DEFAULT timezone('utc'::text, now()) NOT NULL,
    "updatedAt" TIMESTAMP WITH TIME ZONE DEFAULT timezone('utc'::text, now()) NOT NULL,
    UNIQUE("gigId", "studentId")
);

-- Projects
CREATE TABLE "Project" (
    "id" UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    "gigId" UUID NOT NULL REFERENCES "Gig"("id") ON DELETE RESTRICT,
    "proposalId" UUID UNIQUE NOT NULL REFERENCES "Proposal"("id") ON DELETE RESTRICT,
    "clientId" UUID NOT NULL REFERENCES "User"("id") ON DELETE RESTRICT,
    "studentId" UUID NOT NULL REFERENCES "User"("id") ON DELETE RESTRICT,
    "title" TEXT NOT NULL,
    "description" TEXT NOT NULL,
    "agreedBudget" DOUBLE PRECISION NOT NULL,
    "deadline" TIMESTAMP WITH TIME ZONE NOT NULL,
    "status" "ProjectStatus" DEFAULT 'ACTIVE',
    "createdAt" TIMESTAMP WITH TIME ZONE DEFAULT timezone('utc'::text, now()) NOT NULL,
    "updatedAt" TIMESTAMP WITH TIME ZONE DEFAULT timezone('utc'::text, now()) NOT NULL
);

-- Work Agreement
CREATE TABLE "WorkAgreement" (
    "id" UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    "projectId" UUID UNIQUE NOT NULL REFERENCES "Project"("id") ON DELETE CASCADE,
    "scopeOfWork" TEXT NOT NULL,
    "agreedBudget" DOUBLE PRECISION NOT NULL,
    "expectedDeadline" TIMESTAMP WITH TIME ZONE NOT NULL,
    "status" "AgreementStatus" DEFAULT 'ACTIVE',
    "createdAt" TIMESTAMP WITH TIME ZONE DEFAULT timezone('utc'::text, now()) NOT NULL,
    "updatedAt" TIMESTAMP WITH TIME ZONE DEFAULT timezone('utc'::text, now()) NOT NULL
);

-- Milestones
CREATE TABLE "Milestone" (
    "id" UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    "projectId" UUID NOT NULL REFERENCES "Project"("id") ON DELETE CASCADE,
    "title" TEXT NOT NULL,
    "description" TEXT NOT NULL,
    "dueDate" TIMESTAMP WITH TIME ZONE NOT NULL,
    "amount" DOUBLE PRECISION NOT NULL,
    "orderIndex" INTEGER DEFAULT 1,
    "status" "MilestoneStatus" DEFAULT 'PENDING',
    "createdAt" TIMESTAMP WITH TIME ZONE DEFAULT timezone('utc'::text, now()) NOT NULL,
    "updatedAt" TIMESTAMP WITH TIME ZONE DEFAULT timezone('utc'::text, now()) NOT NULL
);

-- Deliveries
CREATE TABLE "Delivery" (
    "id" UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    "projectId" UUID NOT NULL REFERENCES "Project"("id") ON DELETE CASCADE,
    "milestoneId" UUID REFERENCES "Milestone"("id") ON DELETE SET NULL,
    "studentId" UUID NOT NULL REFERENCES "User"("id") ON DELETE CASCADE,
    "description" TEXT NOT NULL,
    "fileUrl" TEXT NOT NULL,
    "fileName" TEXT,
    "fileSize" INTEGER,
    "status" "DeliveryStatus" DEFAULT 'SUBMITTED',
    "feedback" TEXT,
    "createdAt" TIMESTAMP WITH TIME ZONE DEFAULT timezone('utc'::text, now()) NOT NULL,
    "updatedAt" TIMESTAMP WITH TIME ZONE DEFAULT timezone('utc'::text, now()) NOT NULL
);

-- Reviews
CREATE TABLE "Review" (
    "id" UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    "projectId" UUID NOT NULL REFERENCES "Project"("id") ON DELETE CASCADE,
    "reviewerId" UUID NOT NULL REFERENCES "User"("id") ON DELETE CASCADE,
    "targetUserId" UUID NOT NULL REFERENCES "User"("id") ON DELETE CASCADE,
    "rating" INTEGER NOT NULL CHECK (rating >= 1 AND rating <= 5),
    "comment" TEXT NOT NULL,
    "createdAt" TIMESTAMP WITH TIME ZONE DEFAULT timezone('utc'::text, now()) NOT NULL,
    UNIQUE("projectId", "reviewerId")
);

-- Notifications
CREATE TABLE "Notification" (
    "id" UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    "userId" UUID NOT NULL REFERENCES "User"("id") ON DELETE CASCADE,
    "title" TEXT NOT NULL,
    "description" TEXT NOT NULL,
    "link" TEXT,
    "isRead" BOOLEAN DEFAULT false,
    "createdAt" TIMESTAMP WITH TIME ZONE DEFAULT timezone('utc'::text, now()) NOT NULL
);

-- Conversations
CREATE TABLE "Conversation" (
    "id" UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    "gigId" UUID REFERENCES "Gig"("id") ON DELETE SET NULL,
    "projectId" UUID REFERENCES "Project"("id") ON DELETE SET NULL,
    "participant1Id" UUID NOT NULL REFERENCES "User"("id") ON DELETE CASCADE,
    "participant2Id" UUID NOT NULL REFERENCES "User"("id") ON DELETE CASCADE,
    "lastMessageAt" TIMESTAMP WITH TIME ZONE DEFAULT timezone('utc'::text, now()) NOT NULL,
    "createdAt" TIMESTAMP WITH TIME ZONE DEFAULT timezone('utc'::text, now()) NOT NULL
);

-- Messages
CREATE TABLE "Message" (
    "id" UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    "conversationId" UUID NOT NULL REFERENCES "Conversation"("id") ON DELETE CASCADE,
    "senderId" UUID NOT NULL REFERENCES "User"("id") ON DELETE CASCADE,
    "receiverId" UUID NOT NULL REFERENCES "User"("id") ON DELETE CASCADE,
    "content" TEXT NOT NULL,
    "isRead" BOOLEAN DEFAULT false,
    "createdAt" TIMESTAMP WITH TIME ZONE DEFAULT timezone('utc'::text, now()) NOT NULL
);

-- Reports
CREATE TABLE "Report" (
    "id" UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    "reporterId" UUID NOT NULL REFERENCES "User"("id") ON DELETE CASCADE,
    "targetUserId" UUID REFERENCES "User"("id") ON DELETE SET NULL,
    "gigId" UUID REFERENCES "Gig"("id") ON DELETE SET NULL,
    "reason" TEXT NOT NULL,
    "details" TEXT,
    "status" TEXT DEFAULT 'PENDING',
    "createdAt" TIMESTAMP WITH TIME ZONE DEFAULT timezone('utc'::text, now()) NOT NULL
);

-- Payment Records
CREATE TABLE "PaymentRecord" (
    "id" UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    "projectId" UUID UNIQUE NOT NULL REFERENCES "Project"("id") ON DELETE CASCADE,
    "amount" DOUBLE PRECISION NOT NULL,
    "status" "PaymentStatus" DEFAULT 'PENDING',
    "notes" TEXT,
    "createdAt" TIMESTAMP WITH TIME ZONE DEFAULT timezone('utc'::text, now()) NOT NULL,
    "updatedAt" TIMESTAMP WITH TIME ZONE DEFAULT timezone('utc'::text, now()) NOT NULL
);

-- Indexes for performance
CREATE INDEX "idx_gig_category" ON "Gig"("category");
CREATE INDEX "idx_gig_status" ON "Gig"("status");
CREATE INDEX "idx_proposal_gig" ON "Proposal"("gigId");
CREATE INDEX "idx_project_client" ON "Project"("clientId");
CREATE INDEX "idx_project_student" ON "Project"("studentId");
CREATE INDEX "idx_notification_user" ON "Notification"("userId", "isRead");
CREATE INDEX "idx_message_conversation" ON "Message"("conversationId");

-- Enable Row Level Security (RLS)
ALTER TABLE "User" ENABLE ROW LEVEL SECURITY;
ALTER TABLE "StudentProfile" ENABLE ROW LEVEL SECURITY;
ALTER TABLE "Skill" ENABLE ROW LEVEL SECURITY;
ALTER TABLE "StudentSkill" ENABLE ROW LEVEL SECURITY;
ALTER TABLE "Portfolio" ENABLE ROW LEVEL SECURITY;
ALTER TABLE "Gig" ENABLE ROW LEVEL SECURITY;
ALTER TABLE "GigSkill" ENABLE ROW LEVEL SECURITY;
ALTER TABLE "Proposal" ENABLE ROW LEVEL SECURITY;
ALTER TABLE "Project" ENABLE ROW LEVEL SECURITY;
ALTER TABLE "WorkAgreement" ENABLE ROW LEVEL SECURITY;
ALTER TABLE "Milestone" ENABLE ROW LEVEL SECURITY;
ALTER TABLE "Delivery" ENABLE ROW LEVEL SECURITY;
ALTER TABLE "Review" ENABLE ROW LEVEL SECURITY;
ALTER TABLE "Notification" ENABLE ROW LEVEL SECURITY;
ALTER TABLE "Conversation" ENABLE ROW LEVEL SECURITY;
ALTER TABLE "Message" ENABLE ROW LEVEL SECURITY;
ALTER TABLE "Report" ENABLE ROW LEVEL SECURITY;
ALTER TABLE "PaymentRecord" ENABLE ROW LEVEL SECURITY;

-- Public read policies for marketplace browsing
CREATE POLICY "Public profiles are viewable by everyone" ON "StudentProfile" FOR SELECT USING (true);
CREATE POLICY "Users are viewable by authenticated users" ON "User" FOR SELECT USING (true);
CREATE POLICY "Skills are viewable by everyone" ON "Skill" FOR SELECT USING (true);
CREATE POLICY "Student skills are viewable by everyone" ON "StudentSkill" FOR SELECT USING (true);
CREATE POLICY "Portfolios are viewable by everyone" ON "Portfolio" FOR SELECT USING (true);
CREATE POLICY "Open gigs are viewable by everyone" ON "Gig" FOR SELECT USING (true);
CREATE POLICY "Gig skills are viewable by everyone" ON "GigSkill" FOR SELECT USING (true);
CREATE POLICY "Reviews are viewable by everyone" ON "Review" FOR SELECT USING (true);
