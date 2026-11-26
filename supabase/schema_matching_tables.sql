-- =========================================================================
-- CampusCraft: Supabase Core Connected Tables & Matching Relationships
-- =========================================================================

-- 1. Availability Status Enum
DO $$ BEGIN
    CREATE TYPE availability_status AS ENUM ('Available', 'Busy', 'Unavailable');
EXCEPTION
    WHEN duplicate_object THEN null;
END $$;

-- 2. Skills Table (Skill names and categories)
CREATE TABLE IF NOT EXISTS skills (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    name TEXT NOT NULL UNIQUE,
    category TEXT NOT NULL,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT timezone('utc'::text, now()) NOT NULL
);

-- 3. Profiles Table (Name, email, department, year, bio, availability)
CREATE TABLE IF NOT EXISTS profiles (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    user_id UUID UNIQUE REFERENCES auth.users(id) ON DELETE CASCADE,
    name TEXT NOT NULL,
    email TEXT UNIQUE NOT NULL,
    university TEXT DEFAULT 'Stanford University',
    department TEXT,
    year TEXT, -- e.g., '3rd Year', 'Senior'
    bio TEXT,
    headline TEXT,
    availability availability_status DEFAULT 'Available',
    hourly_rate NUMERIC(10, 2),
    avatar_url TEXT,
    average_rating NUMERIC(3, 2) DEFAULT 0.0,
    completed_projects_count INTEGER DEFAULT 0,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT timezone('utc'::text, now()) NOT NULL,
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT timezone('utc'::text, now()) NOT NULL
);

-- 4. Student Skills Junction Table
-- Crucial Relationship: profiles -> student_skills -> skills
CREATE TABLE IF NOT EXISTS student_skills (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    profile_id UUID NOT NULL REFERENCES profiles(id) ON DELETE CASCADE,
    skill_id UUID NOT NULL REFERENCES skills(id) ON DELETE CASCADE,
    proficiency TEXT DEFAULT 'Intermediate', -- 'Beginner', 'Intermediate', 'Expert'
    created_at TIMESTAMP WITH TIME ZONE DEFAULT timezone('utc'::text, now()) NOT NULL,
    UNIQUE(profile_id, skill_id)
);

-- 5. Portfolios Table (Project title, description, GitHub/demo links)
CREATE TABLE IF NOT EXISTS portfolios (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    profile_id UUID NOT NULL REFERENCES profiles(id) ON DELETE CASCADE,
    title TEXT NOT NULL,
    description TEXT NOT NULL,
    technologies TEXT,
    github_url TEXT,
    demo_url TEXT,
    image_url TEXT,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT timezone('utc'::text, now()) NOT NULL,
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT timezone('utc'::text, now()) NOT NULL
);

-- 6. Gigs Table (Client requirements and budget)
CREATE TABLE IF NOT EXISTS gigs (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    client_id UUID NOT NULL REFERENCES profiles(id) ON DELETE CASCADE,
    title TEXT NOT NULL,
    description TEXT NOT NULL,
    category TEXT NOT NULL,
    min_budget NUMERIC(10, 2) NOT NULL,
    max_budget NUMERIC(10, 2) NOT NULL,
    deadline TIMESTAMP WITH TIME ZONE NOT NULL,
    status TEXT DEFAULT 'Open', -- 'Open', 'Assigned', 'Completed', 'Cancelled'
    created_at TIMESTAMP WITH TIME ZONE DEFAULT timezone('utc'::text, now()) NOT NULL,
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT timezone('utc'::text, now()) NOT NULL
);

-- 7. Gig Skills Junction Table
CREATE TABLE IF NOT EXISTS gig_skills (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    gig_id UUID NOT NULL REFERENCES gigs(id) ON DELETE CASCADE,
    skill_id UUID NOT NULL REFERENCES skills(id) ON DELETE CASCADE,
    UNIQUE(gig_id, skill_id)
);

-- 8. Proposals Table (Freelancer applications)
CREATE TABLE IF NOT EXISTS proposals (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    gig_id UUID NOT NULL REFERENCES gigs(id) ON DELETE CASCADE,
    student_id UUID NOT NULL REFERENCES profiles(id) ON DELETE CASCADE,
    cover_message TEXT NOT NULL,
    proposed_price NUMERIC(10, 2) NOT NULL,
    estimated_days INTEGER NOT NULL,
    status TEXT DEFAULT 'Pending', -- 'Pending', 'Accepted', 'Rejected', 'Withdrawn'
    created_at TIMESTAMP WITH TIME ZONE DEFAULT timezone('utc'::text, now()) NOT NULL,
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT timezone('utc'::text, now()) NOT NULL,
    UNIQUE(gig_id, student_id)
);

-- =========================================================================
-- Matching Query Helper View:
-- Finds registered students matching any given gig requirement
-- =========================================================================
CREATE OR REPLACE VIEW student_matching_view AS
SELECT 
    p.id AS profile_id,
    p.name AS student_name,
    p.email,
    p.department,
    p.year,
    p.availability,
    s.id AS skill_id,
    s.name AS skill_name,
    s.category AS skill_category,
    ss.proficiency
FROM profiles p
JOIN student_skills ss ON p.id = ss.profile_id
JOIN skills s ON ss.skill_id = s.id
WHERE p.availability != 'Unavailable';
