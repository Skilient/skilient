-- market (W11): recruiter organisations, talent, jobs and applications, competitions, the recruiter API, the
-- university portal, fairs, Openings, sales leads and the portals flag's effect (docs/azure/prd.md, "Service
-- catalogue"). Tables as the stack's (20261013..21, 20261101, 20261114000001 and ops_wrapup), at their latest
-- definitions; foreign keys to other services' tables are gone (ids only). Forward-only. Every table: row-level
-- security enabled and forced, one policy for the owning role (prd.md, "Layout").

create type market.application_stage as enum ('applied', 'screening', 'interview', 'offer', 'hired', 'rejected', 'withdrawn');
create type market.competition_status as enum ('draft', 'in_review', 'rejected', 'approved', 'live', 'frozen', 'judged');
create type market.contact_status as enum ('pending', 'accepted', 'declined', 'expired');
create type market.domain_kind as enum ('student', 'faculty', 'both');
create type market.fair_queue_status as enum ('waiting', 'called', 'talking', 'done', 'skipped', 'left');
create type market.fair_status as enum ('draft', 'published', 'cancelled');
create type market.job_status as enum ('draft', 'live', 'closed', 'paused');
create type market.org_role as enum ('admin', 'recruiter', 'billing');
create type market.org_status as enum ('pending', 'verified', 'suspended', 'rejected');
create type market.ranking_tier as enum ('raw', 'spark', 'flare', 'shine', 'radiant', 'luminary');
create type market.sales_lead_status as enum ('new', 'contacted', 'won', 'lost');
create type market.uni_admin_role as enum ('owner', 'admin', 'career', 'coordinator', 'comms');
create type market.uni_event_scope as enum ('university', 'global');
create type market.uni_event_type as enum ('talk', 'workshop', 'hackathon', 'competition', 'other', 'social', 'volunteering');
create type market.uni_hide_status as enum ('hidden', 'restored', 'removed');
create type market.uni_request_status as enum ('pending', 'approved', 'rejected');

create table market.job_fairs (
    id uuid DEFAULT gen_random_uuid() NOT NULL,
    university_id uuid NOT NULL,
    title text NOT NULL,
    description text,
    starts_at timestamp with time zone NOT NULL,
    ends_at timestamp with time zone NOT NULL,
    status market.fair_status DEFAULT 'draft'::market.fair_status NOT NULL,
    created_by uuid,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    CONSTRAINT job_fairs_check CHECK (((ends_at > starts_at) AND (ends_at <= (starts_at + '7 days'::interval)))),
    CONSTRAINT job_fairs_description_check CHECK (((description IS NULL) OR (char_length(description) <= 4000))),
    CONSTRAINT job_fairs_title_check CHECK (((char_length(btrim(title)) >= 3) AND (char_length(btrim(title)) <= 120)))
);

create table market.university_admins (
    user_id uuid NOT NULL,
    university_id uuid NOT NULL,
    role market.uni_admin_role NOT NULL,
    department_id uuid,
    invited_by uuid,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    CONSTRAINT university_admins_check CHECK (((role = 'coordinator'::market.uni_admin_role) = (department_id IS NOT NULL)))
);

create table market.contact_requests (
    id uuid DEFAULT gen_random_uuid() NOT NULL,
    org_id uuid NOT NULL,
    recruiter_id uuid,
    student_id uuid NOT NULL,
    role_title text NOT NULL,
    message text NOT NULL,
    status market.contact_status DEFAULT 'pending'::market.contact_status NOT NULL,
    decline_reason text,
    thread_id uuid,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    expires_at timestamp with time zone NOT NULL,
    decided_at timestamp with time zone,
    closed_at timestamp with time zone,
    CONSTRAINT contact_requests_decline_reason_check CHECK (((decline_reason IS NULL) OR (char_length(decline_reason) <= 500))),
    CONSTRAINT contact_requests_message_check CHECK (((char_length(message) >= 50) AND (char_length(message) <= 1000))),
    CONSTRAINT contact_requests_role_title_check CHECK (((char_length(btrim(role_title)) >= 2) AND (char_length(btrim(role_title)) <= 80)))
);

create table market.hires (
    id uuid DEFAULT gen_random_uuid() NOT NULL,
    org_id uuid NOT NULL,
    student_id uuid,
    job_id uuid,
    application_id uuid,
    hired_by uuid,
    job_type text NOT NULL,
    kind text NOT NULL,
    hired_at timestamp with time zone DEFAULT now() NOT NULL,
    fee_status text DEFAULT 'unbilled'::text NOT NULL,
    CONSTRAINT hires_fee_status_check CHECK ((fee_status = ANY (ARRAY['unbilled'::text, 'invoiced'::text, 'waived'::text]))),
    CONSTRAINT hires_job_type_check CHECK ((job_type = ANY (ARRAY['internship'::text, 'full_time'::text, 'part_time'::text]))),
    CONSTRAINT hires_kind_check CHECK ((kind = ANY (ARRAY['intern'::text, 'full_time'::text])))
);





create table market.api_tokens (
    id uuid DEFAULT gen_random_uuid() NOT NULL,
    org_id uuid NOT NULL,
    name text NOT NULL,
    token_hash text NOT NULL,
    created_by uuid,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    last_used_at timestamp with time zone,
    revoked_at timestamp with time zone,
    CONSTRAINT api_tokens_name_check CHECK (((char_length(btrim(name)) >= 1) AND (char_length(btrim(name)) <= 60))),
    CONSTRAINT api_tokens_token_hash_check CHECK ((token_hash ~ '^[0-9a-f]{64}$'::text))
);

create table market.api_webhook_deliveries (
    id bigint NOT NULL,
    webhook_id uuid NOT NULL,
    event text NOT NULL,
    payload jsonb NOT NULL,
    attempt integer DEFAULT 0 NOT NULL,
    status text DEFAULT 'pending'::text NOT NULL,
    next_attempt_at timestamp with time zone DEFAULT now() NOT NULL,
    last_status integer,
    last_error text,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    delivered_at timestamp with time zone,
    CONSTRAINT api_webhook_deliveries_last_error_check CHECK (((last_error IS NULL) OR (char_length(last_error) <= 300))),
    CONSTRAINT api_webhook_deliveries_status_check CHECK ((status = ANY (ARRAY['pending'::text, 'delivered'::text, 'failed'::text])))
);

ALTER TABLE market.api_webhook_deliveries ALTER COLUMN id ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME market.api_webhook_deliveries_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);

create table market.api_webhooks (
    id uuid DEFAULT gen_random_uuid() NOT NULL,
    org_id uuid NOT NULL,
    url text NOT NULL,
    secret_sealed bytea NOT NULL,
    events text[] NOT NULL,
    active boolean DEFAULT true NOT NULL,
    consecutive_failures integer DEFAULT 0 NOT NULL,
    created_by uuid,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    CONSTRAINT api_webhooks_events_check CHECK (((events <@ ARRAY['application.created'::text, 'contact.accepted'::text]) AND (cardinality(events) >= 1))),
    CONSTRAINT api_webhooks_url_check CHECK (((url ~ '^https://[^[:space:]]+$'::text) AND (char_length(url) <= 300)))
);

create table market.application_events (
    id bigint NOT NULL,
    application_id uuid NOT NULL,
    stage market.application_stage NOT NULL,
    reject_reason text,
    actor_id uuid,
    at timestamp with time zone DEFAULT now() NOT NULL
);

ALTER TABLE market.application_events ALTER COLUMN id ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME market.application_events_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);

create table market.badge_awards (
    id uuid DEFAULT gen_random_uuid() NOT NULL,
    badge_id uuid NOT NULL,
    student_id uuid NOT NULL,
    awarded_by uuid,
    note text,
    awarded_at timestamp with time zone DEFAULT now() NOT NULL,
    revoked_at timestamp with time zone,
    revoked_by uuid,
    CONSTRAINT badge_awards_note_check CHECK (((note IS NULL) OR (char_length(note) <= 300)))
);

create table market.company_blocks (
    student_id uuid NOT NULL,
    org_id uuid NOT NULL,
    created_at timestamp with time zone DEFAULT now() NOT NULL
);

create table market.competition_awards (
    student_id uuid NOT NULL,
    competition_id uuid NOT NULL,
    skill_id text NOT NULL,
    kind text NOT NULL,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    CONSTRAINT competition_awards_kind_check CHECK ((kind = ANY (ARRAY['participant'::text, 'winner'::text])))
);

create table market.competition_judge_scores (
    team_id uuid NOT NULL,
    judge_id uuid NOT NULL,
    scores jsonb NOT NULL,
    total numeric(6,2) NOT NULL,
    feedback text,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    CONSTRAINT competition_judge_scores_feedback_check CHECK (((feedback IS NULL) OR (char_length(feedback) <= 2000)))
);

create table market.competition_judges (
    competition_id uuid NOT NULL,
    teacher_id uuid NOT NULL,
    created_at timestamp with time zone DEFAULT now() NOT NULL
);

create table market.competition_team_members (
    team_id uuid NOT NULL,
    competition_id uuid NOT NULL,
    student_id uuid NOT NULL,
    status text DEFAULT 'invited'::text NOT NULL,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    CONSTRAINT competition_team_members_status_check CHECK ((status = ANY (ARRAY['invited'::text, 'joined'::text])))
);

create table market.competition_teams (
    id uuid DEFAULT gen_random_uuid() NOT NULL,
    competition_id uuid NOT NULL,
    name text NOT NULL,
    lead_id uuid NOT NULL,
    repo_url text,
    submitted_at timestamp with time zone,
    frozen_sha text,
    frozen_checked_at timestamp with time zone,
    frozen_note text,
    scores jsonb,
    total numeric(6,2),
    feedback text,
    placement integer,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    CONSTRAINT competition_teams_feedback_check CHECK (((feedback IS NULL) OR (char_length(feedback) <= 2000))),
    CONSTRAINT competition_teams_frozen_note_check CHECK (((frozen_note IS NULL) OR (char_length(frozen_note) <= 200))),
    CONSTRAINT competition_teams_frozen_sha_check CHECK (((frozen_sha IS NULL) OR (frozen_sha ~ '^[0-9a-f]{40}$'::text))),
    CONSTRAINT competition_teams_name_check CHECK (((char_length(btrim(name)) >= 2) AND (char_length(btrim(name)) <= 60))),
    CONSTRAINT competition_teams_repo_url_check CHECK (((repo_url IS NULL) OR (repo_url ~ '^https://github\.com/[A-Za-z0-9_.-]+/[A-Za-z0-9_.-]+$'::text)))
);

create table market.competitions (
    id uuid DEFAULT gen_random_uuid() NOT NULL,
    org_id uuid,
    created_by uuid,
    title text NOT NULL,
    role text NOT NULL,
    skills jsonb DEFAULT '[]'::jsonb NOT NULL,
    brief text NOT NULL,
    brief_template text,
    starts_at timestamp with time zone NOT NULL,
    ends_at timestamp with time zone NOT NULL,
    team_size smallint DEFAULT 1 NOT NULL,
    eligible_universities uuid[] DEFAULT '{}'::uuid[] NOT NULL,
    min_tier market.ranking_tier,
    prize text NOT NULL,
    rubric jsonb NOT NULL,
    status market.competition_status DEFAULT 'draft'::market.competition_status NOT NULL,
    review_note text,
    reviewed_by uuid,
    reviewed_at timestamp with time zone,
    winner_team_id uuid,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    host_type text DEFAULT 'org'::text NOT NULL,
    university_id uuid,
    CONSTRAINT competitions_brief_check CHECK (((char_length(brief) >= 100) AND (char_length(brief) <= 6000))),
    CONSTRAINT competitions_brief_template_check CHECK (((brief_template IS NULL) OR (char_length(brief_template) <= 40))),
    CONSTRAINT competitions_host_check CHECK ((((host_type = 'org'::text) AND (org_id IS NOT NULL) AND (university_id IS NULL)) OR ((host_type = 'university'::text) AND (university_id IS NOT NULL) AND (org_id IS NULL)))),
    CONSTRAINT competitions_host_type_check CHECK ((host_type = ANY (ARRAY['org'::text, 'university'::text]))),
    CONSTRAINT competitions_length_check CHECK (
CASE
    WHEN (host_type = 'org'::text) THEN ((ends_at >= (starts_at + '7 days'::interval)) AND (ends_at <= (starts_at + '22 days'::interval)))
    ELSE ((ends_at >= (starts_at + '1 day'::interval)) AND (ends_at <= (starts_at + '22 days'::interval)))
END),
    CONSTRAINT competitions_prize_check CHECK (((char_length(btrim(prize)) >= 3) AND (char_length(btrim(prize)) <= 300))),
    CONSTRAINT competitions_review_note_check CHECK (((review_note IS NULL) OR (char_length(review_note) <= 2000))),
    CONSTRAINT competitions_role_check CHECK (((char_length(btrim(role)) >= 2) AND (char_length(btrim(role)) <= 80))),
    CONSTRAINT competitions_rubric_check CHECK ((jsonb_typeof(rubric) = 'array'::text)),
    CONSTRAINT competitions_skills_check CHECK ((jsonb_typeof(skills) = 'array'::text)),
    CONSTRAINT competitions_team_size_check CHECK (((team_size >= 1) AND (team_size <= 3))),
    CONSTRAINT competitions_title_check CHECK (((char_length(btrim(title)) >= 3) AND (char_length(btrim(title)) <= 100)))
);

create table market.ecosphere_config (
    university_id uuid NOT NULL,
    modules jsonb DEFAULT '{"feed": true, "ideas": true, "events": true, "teachers": true, "job_board": true, "leaderboard": true}'::jsonb NOT NULL,
    branding jsonb DEFAULT '{}'::jsonb NOT NULL,
    welcome text,
    batch_labels jsonb DEFAULT '{}'::jsonb NOT NULL,
    announcement_categories text[] DEFAULT '{}'::text[] NOT NULL,
    updated_by uuid,
    updated_at timestamp with time zone DEFAULT now() NOT NULL,
    CONSTRAINT ecosphere_config_announcement_categories_check CHECK ((cardinality(announcement_categories) <= 20)),
    CONSTRAINT ecosphere_config_batch_labels_check CHECK ((jsonb_typeof(batch_labels) = 'object'::text)),
    CONSTRAINT ecosphere_config_branding_check CHECK ((jsonb_typeof(branding) = 'object'::text)),
    CONSTRAINT ecosphere_config_modules_check CHECK ((jsonb_typeof(modules) = 'object'::text)),
    CONSTRAINT ecosphere_config_welcome_check CHECK (((welcome IS NULL) OR (char_length(welcome) <= 1000)))
);

create table market.ecosphere_pages (
    id uuid DEFAULT gen_random_uuid() NOT NULL,
    university_id uuid NOT NULL,
    slug text NOT NULL,
    title text NOT NULL,
    blocks jsonb DEFAULT '[]'::jsonb NOT NULL,
    published boolean DEFAULT false NOT NULL,
    "position" smallint DEFAULT 1 NOT NULL,
    updated_by uuid,
    updated_at timestamp with time zone DEFAULT now() NOT NULL,
    CONSTRAINT ecosphere_pages_blocks_check CHECK ((jsonb_typeof(blocks) = 'array'::text)),
    CONSTRAINT ecosphere_pages_position_check CHECK ((("position" >= 1) AND ("position" <= 10))),
    CONSTRAINT ecosphere_pages_slug_check CHECK (((slug ~ '^[a-z0-9]+(-[a-z0-9]+)*$'::text) AND (char_length(slug) <= 40))),
    CONSTRAINT ecosphere_pages_title_check CHECK (((char_length(btrim(title)) >= 2) AND (char_length(btrim(title)) <= 80)))
);

create table market.final_year_batch_requests (
    id uuid DEFAULT gen_random_uuid() NOT NULL,
    university_id uuid NOT NULL,
    batch_year smallint,
    reason text NOT NULL,
    requested_by uuid,
    status market.uni_request_status DEFAULT 'pending'::market.uni_request_status NOT NULL,
    review_reason text,
    reviewed_by uuid,
    reviewed_at timestamp with time zone,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    CONSTRAINT final_year_batch_requests_batch_year_check CHECK (((batch_year IS NULL) OR ((batch_year >= 2000) AND (batch_year <= 2100)))),
    CONSTRAINT final_year_batch_requests_reason_check CHECK (((char_length(btrim(reason)) >= 3) AND (char_length(btrim(reason)) <= 500))),
    CONSTRAINT final_year_batch_requests_review_reason_check CHECK (((review_reason IS NULL) OR (char_length(review_reason) <= 2000)))
);

create table market.hire_outcomes (
    hire_id uuid NOT NULL,
    asked_at timestamp with time zone DEFAULT now() NOT NULL,
    answer text,
    answered_at timestamp with time zone,
    answered_by uuid,
    CONSTRAINT hire_outcomes_answer_check CHECK (((answer IS NULL) OR (answer = ANY (ARRAY['yes'::text, 'partly'::text, 'no'::text, 'left'::text])))),
    CONSTRAINT hire_outcomes_check CHECK (((answer IS NULL) = (answered_at IS NULL)))
);

create table market.job_applications (
    id uuid DEFAULT gen_random_uuid() NOT NULL,
    job_id uuid NOT NULL,
    student_id uuid NOT NULL,
    note text,
    stage market.application_stage DEFAULT 'applied'::market.application_stage NOT NULL,
    reject_reason text,
    cv_code text,
    applied_at timestamp with time zone DEFAULT now() NOT NULL,
    stage_changed_at timestamp with time zone DEFAULT now() NOT NULL,
    CONSTRAINT job_applications_check CHECK (((stage = 'rejected'::market.application_stage) = (reject_reason IS NOT NULL))),
    CONSTRAINT job_applications_note_check CHECK (((note IS NULL) OR (char_length(note) <= 300))),
    CONSTRAINT job_applications_reject_reason_check CHECK (((reject_reason IS NULL) OR (reject_reason = ANY (ARRAY['skills_gap'::text, 'position_filled'::text, 'other'::text]))))
);

create table market.job_fair_booths (
    id uuid DEFAULT gen_random_uuid() NOT NULL,
    fair_id uuid NOT NULL,
    org_id uuid NOT NULL,
    roles text[] DEFAULT '{}'::text[] NOT NULL,
    about text,
    next_position integer DEFAULT 1 NOT NULL,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    CONSTRAINT job_fair_booths_about_check CHECK (((about IS NULL) OR (char_length(about) <= 1000))),
    CONSTRAINT job_fair_booths_roles_check CHECK ((cardinality(roles) <= 10))
);

create table market.job_fair_invites (
    id uuid DEFAULT gen_random_uuid() NOT NULL,
    fair_id uuid NOT NULL,
    email text NOT NULL,
    token_hash text NOT NULL,
    invited_by uuid,
    accepted_org_id uuid,
    accepted_at timestamp with time zone,
    revoked_at timestamp with time zone,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    CONSTRAINT job_fair_invites_email_check CHECK (((email ~ '^[^@[:space:]]+@[^@[:space:]]+$'::text) AND (char_length(email) <= 254))),
    CONSTRAINT job_fair_invites_token_hash_check CHECK ((token_hash ~ '^[0-9a-f]{64}$'::text))
);

create table market.job_fair_queue (
    id uuid DEFAULT gen_random_uuid() NOT NULL,
    booth_id uuid NOT NULL,
    student_id uuid NOT NULL,
    "position" integer NOT NULL,
    status market.fair_queue_status DEFAULT 'waiting'::market.fair_queue_status NOT NULL,
    joined_at timestamp with time zone DEFAULT now() NOT NULL,
    called_at timestamp with time zone,
    ended_at timestamp with time zone,
    thread_id uuid
);

create table market.job_fair_slots (
    id uuid DEFAULT gen_random_uuid() NOT NULL,
    booth_id uuid NOT NULL,
    starts_at timestamp with time zone NOT NULL,
    ends_at timestamp with time zone NOT NULL,
    student_id uuid,
    booked_at timestamp with time zone,
    held_at timestamp with time zone,
    cancelled_at timestamp with time zone,
    CONSTRAINT job_fair_slots_check CHECK (((ends_at > starts_at) AND (ends_at <= (starts_at + '01:00:00'::interval)) AND (ends_at >= (starts_at + '00:15:00'::interval))))
);

create table market.job_invites (
    job_id uuid NOT NULL,
    student_id uuid NOT NULL,
    invited_by uuid,
    at timestamp with time zone DEFAULT now() NOT NULL
);

create table market.job_posts (
    id uuid DEFAULT gen_random_uuid() NOT NULL,
    org_id uuid NOT NULL,
    created_by uuid,
    title text NOT NULL,
    type text NOT NULL,
    location text,
    remote boolean DEFAULT false NOT NULL,
    salary_min integer NOT NULL,
    salary_max integer NOT NULL,
    currency text DEFAULT 'PKR'::text NOT NULL,
    pay_period text DEFAULT 'month'::text NOT NULL,
    min_tier market.ranking_tier,
    min_skill_levels jsonb DEFAULT '[]'::jsonb NOT NULL,
    openings integer DEFAULT 1 NOT NULL,
    deadline date NOT NULL,
    description text NOT NULL,
    status market.job_status DEFAULT 'draft'::market.job_status NOT NULL,
    published_at timestamp with time zone,
    closed_at timestamp with time zone,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    updated_at timestamp with time zone DEFAULT now() NOT NULL,
    sponsored_until timestamp with time zone,
    paused_at timestamp with time zone,
    CONSTRAINT job_posts_check CHECK ((salary_max >= salary_min)),
    CONSTRAINT job_posts_check1 CHECK ((remote OR (location IS NOT NULL))),
    CONSTRAINT job_posts_currency_check CHECK ((currency = ANY (ARRAY['PKR'::text, 'USD'::text]))),
    CONSTRAINT job_posts_description_check CHECK (((char_length(description) >= 50) AND (char_length(description) <= 5000))),
    CONSTRAINT job_posts_location_check CHECK (((location IS NULL) OR ((char_length(btrim(location)) >= 2) AND (char_length(btrim(location)) <= 80)))),
    CONSTRAINT job_posts_min_skill_levels_check CHECK ((jsonb_typeof(min_skill_levels) = 'array'::text)),
    CONSTRAINT job_posts_openings_check CHECK (((openings >= 1) AND (openings <= 100))),
    CONSTRAINT job_posts_pay_period_check CHECK ((pay_period = ANY (ARRAY['month'::text, 'year'::text]))),
    CONSTRAINT job_posts_salary_min_check CHECK ((salary_min > 0)),
    CONSTRAINT job_posts_title_check CHECK (((char_length(btrim(title)) >= 3) AND (char_length(btrim(title)) <= 100))),
    CONSTRAINT job_posts_type_check CHECK ((type = ANY (ARRAY['internship'::text, 'full_time'::text, 'part_time'::text])))
);

create table market.openings_seen (
    user_id uuid NOT NULL,
    category text NOT NULL,
    seen_at timestamp with time zone DEFAULT now() NOT NULL,
    CONSTRAINT openings_seen_category_check CHECK ((category ~ '^[a-z_]{2,30}$'::text))
);

create table market.openings_weekly (
    university_id uuid NOT NULL,
    week_start date NOT NULL,
    built_at timestamp with time zone DEFAULT now() NOT NULL,
    posts jsonb DEFAULT '[]'::jsonb NOT NULL,
    events uuid[] DEFAULT '{}'::uuid[] NOT NULL,
    inductions uuid[] DEFAULT '{}'::uuid[] NOT NULL,
    ventures uuid[] DEFAULT '{}'::uuid[] NOT NULL,
    CONSTRAINT openings_weekly_posts_check CHECK ((jsonb_typeof(posts) = 'array'::text))
);

create table market.org_events (
    id bigint NOT NULL,
    org_id uuid NOT NULL,
    actor_id uuid,
    student_id uuid,
    kind text NOT NULL,
    at timestamp with time zone DEFAULT now() NOT NULL,
    CONSTRAINT org_events_kind_check CHECK ((kind = ANY (ARRAY['viewed'::text, 'contact_sent'::text, 'shortlisted'::text, 'noted'::text, 'invited_to_apply'::text, 'hired'::text])))
);

ALTER TABLE market.org_events ALTER COLUMN id ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME market.org_events_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);

create table market.org_invites (
    id uuid DEFAULT gen_random_uuid() NOT NULL,
    org_id uuid NOT NULL,
    email text NOT NULL,
    role market.org_role NOT NULL,
    token_hash text NOT NULL,
    invited_by uuid,
    expires_at timestamp with time zone NOT NULL,
    used_at timestamp with time zone,
    revoked_at timestamp with time zone,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    CONSTRAINT org_invites_email_check CHECK (((email = lower(email)) AND (char_length(email) <= 254))),
    CONSTRAINT org_invites_token_hash_check CHECK ((token_hash ~ '^[0-9a-f]{64}$'::text))
);

create table market.org_members (
    org_id uuid NOT NULL,
    user_id uuid NOT NULL,
    role market.org_role NOT NULL,
    status text DEFAULT 'active'::text NOT NULL,
    invited_by uuid,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    seat_keep boolean DEFAULT false NOT NULL,
    CONSTRAINT org_members_status_check CHECK ((status = ANY (ARRAY['active'::text, 'inactive'::text])))
);

create table market.org_spam_reviews (
    id uuid DEFAULT gen_random_uuid() NOT NULL,
    org_id uuid NOT NULL,
    requests integer NOT NULL,
    declined integer NOT NULL,
    rate numeric(4,3) NOT NULL,
    status text DEFAULT 'open'::text NOT NULL,
    opened_at timestamp with time zone DEFAULT now() NOT NULL,
    resolved_by uuid,
    resolved_at timestamp with time zone,
    note text,
    CONSTRAINT org_spam_reviews_note_check CHECK (((note IS NULL) OR (char_length(note) <= 2000))),
    CONSTRAINT org_spam_reviews_status_check CHECK ((status = ANY (ARRAY['open'::text, 'cleared'::text, 'suspended'::text])))
);

create table market.organizations (
    id uuid DEFAULT gen_random_uuid() NOT NULL,
    slug text NOT NULL,
    name text NOT NULL,
    domain text NOT NULL,
    website text NOT NULL,
    industry text NOT NULL,
    size text NOT NULL,
    city text NOT NULL,
    about text,
    locations text[] DEFAULT '{}'::text[] NOT NULL,
    linkedin_url text,
    registration_number text,
    signer_role text NOT NULL,
    status market.org_status DEFAULT 'pending'::market.org_status NOT NULL,
    status_reason text,
    verified_by uuid,
    verified_at timestamp with time zone,
    created_by uuid,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    updated_at timestamp with time zone DEFAULT now() NOT NULL,
    province text,
    billing_ntn text,
    billing_address text,
    registration_doc_path text,
    registration_doc_bytes integer,
    registration_doc_at timestamp with time zone,
    CONSTRAINT organizations_about_check CHECK (((about IS NULL) OR (char_length(about) <= 1500))),
    CONSTRAINT organizations_billing_address_check CHECK (((billing_address IS NULL) OR ((char_length(btrim(billing_address)) >= 5) AND (char_length(btrim(billing_address)) <= 300)))),
    CONSTRAINT organizations_billing_ntn_check CHECK (((billing_ntn IS NULL) OR ((char_length(btrim(billing_ntn)) >= 3) AND (char_length(btrim(billing_ntn)) <= 30)))),
    CONSTRAINT organizations_city_check CHECK (((char_length(btrim(city)) >= 2) AND (char_length(btrim(city)) <= 60))),
    CONSTRAINT organizations_doc_complete CHECK (((registration_doc_path IS NULL) = (registration_doc_bytes IS NULL))),
    CONSTRAINT organizations_domain_check CHECK ((domain ~ '^[a-z0-9]([a-z0-9-]{0,61}[a-z0-9])?(\.[a-z0-9]([a-z0-9-]{0,61}[a-z0-9])?)+$'::text)),
    CONSTRAINT organizations_industry_check CHECK (((char_length(btrim(industry)) >= 2) AND (char_length(btrim(industry)) <= 60))),
    CONSTRAINT organizations_linkedin_url_check CHECK (((linkedin_url IS NULL) OR ((linkedin_url ~ '^https://([a-z]{2,3}\.)?linkedin\.com/[^[:space:]]+$'::text) AND (char_length(linkedin_url) <= 200)))),
    CONSTRAINT organizations_locations_check CHECK ((cardinality(locations) <= 10)),
    CONSTRAINT organizations_name_check CHECK (((char_length(btrim(name)) >= 2) AND (char_length(btrim(name)) <= 80))),
    CONSTRAINT organizations_province_check CHECK (((province IS NULL) OR (province = ANY (ARRAY['Punjab'::text, 'Sindh'::text, 'KP'::text, 'Balochistan'::text, 'ICT'::text, 'AJK'::text, 'GB'::text])))),
    CONSTRAINT organizations_registration_doc_bytes_check CHECK (((registration_doc_bytes IS NULL) OR ((registration_doc_bytes >= 1) AND (registration_doc_bytes <= 5242880)))),
    CONSTRAINT organizations_registration_doc_path_check CHECK (((registration_doc_path IS NULL) OR (registration_doc_path ~ '^[0-9a-f-]{36}/[0-9a-f-]{36}\.(pdf|webp)$'::text))),
    CONSTRAINT organizations_registration_number_check CHECK (((registration_number IS NULL) OR (char_length(registration_number) <= 60))),
    CONSTRAINT organizations_signer_role_check CHECK (((char_length(btrim(signer_role)) >= 2) AND (char_length(btrim(signer_role)) <= 60))),
    CONSTRAINT organizations_size_check CHECK ((size = ANY (ARRAY['1-10'::text, '11-50'::text, '51-200'::text, '201-1000'::text, '1000+'::text]))),
    CONSTRAINT organizations_slug_check CHECK ((slug ~ '^[a-z0-9][a-z0-9-]{1,58}[a-z0-9]$'::text)),
    CONSTRAINT organizations_status_reason_check CHECK (((status_reason IS NULL) OR (char_length(status_reason) <= 2000))),
    CONSTRAINT organizations_website_check CHECK (((website ~ '^https://[^[:space:]]+$'::text) AND (char_length(website) <= 200)))
);

create table market.profile_views (
    id bigint NOT NULL,
    org_id uuid NOT NULL,
    student_id uuid NOT NULL,
    viewer_id uuid,
    day date DEFAULT ((now() AT TIME ZONE 'utc'::text))::date NOT NULL,
    at timestamp with time zone DEFAULT now() NOT NULL
);

ALTER TABLE market.profile_views ALTER COLUMN id ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME market.profile_views_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);

create table market.recruiter_notes (
    id uuid DEFAULT gen_random_uuid() NOT NULL,
    org_id uuid NOT NULL,
    student_id uuid,
    author_id uuid,
    body text NOT NULL,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    CONSTRAINT recruiter_notes_body_check CHECK (((char_length(btrim(body)) >= 1) AND (char_length(btrim(body)) <= 2000)))
);

create table market.recruiter_shortlists (
    id uuid DEFAULT gen_random_uuid() NOT NULL,
    org_id uuid NOT NULL,
    name text NOT NULL,
    created_by uuid,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    CONSTRAINT recruiter_shortlists_name_check CHECK (((char_length(btrim(name)) >= 1) AND (char_length(btrim(name)) <= 60)))
);

create table market.sales_leads (
    id uuid DEFAULT gen_random_uuid() NOT NULL,
    kind text DEFAULT 'university'::text NOT NULL,
    name text NOT NULL,
    role text NOT NULL,
    organisation text NOT NULL,
    university_id uuid,
    email text NOT NULL,
    message text NOT NULL,
    status market.sales_lead_status DEFAULT 'new'::market.sales_lead_status NOT NULL,
    claimed_by uuid,
    staff_note text,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    updated_at timestamp with time zone DEFAULT now() NOT NULL,
    CONSTRAINT sales_leads_email_check CHECK ((((char_length(email) >= 6) AND (char_length(email) <= 254)) AND (email = lower(email)) AND (email ~ '^[^\s@]+@[^\s@]+$'::text))),
    CONSTRAINT sales_leads_kind_check CHECK ((kind = ANY (ARRAY['university'::text, 'recruiter'::text]))),
    CONSTRAINT sales_leads_message_check CHECK (((char_length(btrim(message)) >= 10) AND (char_length(btrim(message)) <= 2000))),
    CONSTRAINT sales_leads_name_check CHECK (((char_length(btrim(name)) >= 2) AND (char_length(btrim(name)) <= 80))),
    CONSTRAINT sales_leads_organisation_check CHECK (((char_length(btrim(organisation)) >= 2) AND (char_length(btrim(organisation)) <= 200))),
    CONSTRAINT sales_leads_role_check CHECK (((char_length(btrim(role)) >= 2) AND (char_length(btrim(role)) <= 80))),
    CONSTRAINT sales_leads_staff_note_check CHECK (((staff_note IS NULL) OR (char_length(staff_note) <= 2000)))
);

create table market.saved_searches (
    id uuid DEFAULT gen_random_uuid() NOT NULL,
    org_id uuid NOT NULL,
    user_id uuid NOT NULL,
    name text NOT NULL,
    filters jsonb NOT NULL,
    frequency text NOT NULL,
    last_run_at timestamp with time zone DEFAULT now() NOT NULL,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    CONSTRAINT saved_searches_frequency_check CHECK ((frequency = ANY (ARRAY['daily'::text, 'weekly'::text]))),
    CONSTRAINT saved_searches_name_check CHECK (((char_length(btrim(name)) >= 1) AND (char_length(btrim(name)) <= 60)))
);

create table market.search_audit (
    id bigint NOT NULL,
    org_id uuid NOT NULL,
    user_id uuid,
    mode text NOT NULL,
    filters jsonb NOT NULL,
    result_count integer NOT NULL,
    at timestamp with time zone DEFAULT now() NOT NULL,
    CONSTRAINT search_audit_mode_check CHECK ((mode = ANY (ARRAY['explore'::text, 'full'::text])))
);

ALTER TABLE market.search_audit ALTER COLUMN id ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME market.search_audit_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);

create table market.semesters (
    id uuid DEFAULT gen_random_uuid() NOT NULL,
    university_id uuid NOT NULL,
    name text NOT NULL,
    starts_on date NOT NULL,
    ends_on date NOT NULL,
    created_by uuid,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    CONSTRAINT semesters_check CHECK (((ends_on > starts_on) AND ((ends_on - starts_on) <= 366))),
    CONSTRAINT semesters_name_check CHECK (((char_length(btrim(name)) >= 2) AND (char_length(btrim(name)) <= 60)))
);

create table market.shortlist_items (
    id uuid DEFAULT gen_random_uuid() NOT NULL,
    shortlist_id uuid NOT NULL,
    student_id uuid NOT NULL,
    "position" integer DEFAULT 0 NOT NULL,
    added_by uuid,
    hidden boolean DEFAULT false NOT NULL,
    created_at timestamp with time zone DEFAULT now() NOT NULL
);

create table market.student_record_access_log (
    id bigint NOT NULL,
    university_id uuid NOT NULL,
    viewer_id uuid,
    viewer_name text NOT NULL,
    viewer_role market.uni_admin_role NOT NULL,
    student_id uuid NOT NULL,
    at timestamp with time zone DEFAULT now() NOT NULL
);

ALTER TABLE market.student_record_access_log ALTER COLUMN id ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME market.student_record_access_log_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);

create table market.talent_index (
    student_id uuid NOT NULL,
    university_id uuid NOT NULL,
    department text,
    graduation_year smallint,
    tier market.ranking_tier,
    skills jsonb DEFAULT '{}'::jsonb NOT NULL,
    checked_skills text[] DEFAULT '{}'::text[] NOT NULL,
    last_active_at timestamp with time zone,
    looking_for text[] DEFAULT '{}'::text[] NOT NULL,
    availability text[] DEFAULT '{}'::text[] NOT NULL,
    city text,
    remote_ok boolean DEFAULT false NOT NULL,
    ai_skills text[] DEFAULT '{}'::text[] NOT NULL,
    first_indexed_at timestamp with time zone DEFAULT now() NOT NULL,
    refreshed_at timestamp with time zone DEFAULT now() NOT NULL
);

create table market.uni_stats (
    university_id uuid NOT NULL,
    area text NOT NULL,
    data jsonb NOT NULL,
    computed_at timestamp with time zone DEFAULT now() NOT NULL,
    CONSTRAINT uni_stats_area_check CHECK ((area = ANY (ARRAY['home'::text, 'adoption'::text, 'activity'::text, 'skills'::text, 'skills_gap'::text, 'tiers'::text, 'outcomes'::text, 'faculty'::text, 'benchmark'::text])))
);

create table market.university_admin_invites (
    id uuid DEFAULT gen_random_uuid() NOT NULL,
    university_id uuid NOT NULL,
    email text NOT NULL,
    role market.uni_admin_role NOT NULL,
    department_id uuid,
    token_hash text NOT NULL,
    invited_by uuid,
    expires_at timestamp with time zone NOT NULL,
    used_at timestamp with time zone,
    revoked_at timestamp with time zone,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    CONSTRAINT university_admin_invites_check CHECK (((role = 'coordinator'::market.uni_admin_role) = (department_id IS NOT NULL))),
    CONSTRAINT university_admin_invites_email_check CHECK (((email ~ '^[^@[:space:]]+@[^@[:space:]]+$'::text) AND (char_length(email) <= 254))),
    CONSTRAINT university_admin_invites_role_check CHECK ((role <> 'owner'::market.uni_admin_role)),
    CONSTRAINT university_admin_invites_token_hash_check CHECK ((token_hash ~ '^[0-9a-f]{64}$'::text))
);

create table market.university_audit_log (
    id bigint NOT NULL,
    university_id uuid NOT NULL,
    actor_id uuid,
    action text NOT NULL,
    target_type text NOT NULL,
    target_id text,
    detail jsonb DEFAULT '{}'::jsonb NOT NULL,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    CONSTRAINT university_audit_log_action_check CHECK (((char_length(action) >= 1) AND (char_length(action) <= 80))),
    CONSTRAINT university_audit_log_target_id_check CHECK (((target_id IS NULL) OR (char_length(target_id) <= 200))),
    CONSTRAINT university_audit_log_target_type_check CHECK (((char_length(target_type) >= 1) AND (char_length(target_type) <= 40)))
);

ALTER TABLE market.university_audit_log ALTER COLUMN id ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME market.university_audit_log_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);

create table market.university_badges (
    id uuid DEFAULT gen_random_uuid() NOT NULL,
    university_id uuid NOT NULL,
    name text NOT NULL,
    description text,
    icon text DEFAULT 'trophy'::text NOT NULL,
    created_by uuid,
    archived_at timestamp with time zone,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    CONSTRAINT university_badges_description_check CHECK (((description IS NULL) OR (char_length(description) <= 300))),
    CONSTRAINT university_badges_icon_check CHECK ((icon = ANY (ARRAY['trophy'::text, 'medal'::text, 'star'::text, 'certificate'::text, 'lightbulb'::text, 'rocket'::text, 'code'::text, 'users'::text, 'flask'::text, 'globe'::text]))),
    CONSTRAINT university_badges_name_check CHECK (((char_length(btrim(name)) >= 2) AND (char_length(btrim(name)) <= 60)))
);

create table market.university_claims (
    id uuid DEFAULT gen_random_uuid() NOT NULL,
    university_id uuid NOT NULL,
    requester_id uuid NOT NULL,
    title text NOT NULL,
    note text,
    letter_path text NOT NULL,
    letter_bytes bigint NOT NULL,
    status market.uni_request_status DEFAULT 'pending'::market.uni_request_status NOT NULL,
    review_reason text,
    reviewed_by uuid,
    reviewed_at timestamp with time zone,
    letter_deleted_at timestamp with time zone,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    CONSTRAINT university_claims_check CHECK (((status = 'pending'::market.uni_request_status) = (reviewed_at IS NULL))),
    CONSTRAINT university_claims_letter_bytes_check CHECK (((letter_bytes >= 1) AND (letter_bytes <= 5242880))),
    CONSTRAINT university_claims_letter_path_check CHECK ((letter_path ~ '^[0-9a-f-]{36}/[0-9a-f-]{36}\.(pdf|webp)$'::text)),
    CONSTRAINT university_claims_note_check CHECK (((note IS NULL) OR (char_length(note) <= 1000))),
    CONSTRAINT university_claims_review_reason_check CHECK (((review_reason IS NULL) OR (char_length(review_reason) <= 2000))),
    CONSTRAINT university_claims_title_check CHECK (((char_length(btrim(title)) >= 2) AND (char_length(btrim(title)) <= 80)))
);

create table market.university_domain_requests (
    id uuid DEFAULT gen_random_uuid() NOT NULL,
    university_id uuid NOT NULL,
    domain text NOT NULL,
    kind market.domain_kind DEFAULT 'both'::market.domain_kind NOT NULL,
    reason text NOT NULL,
    requested_by uuid,
    status market.uni_request_status DEFAULT 'pending'::market.uni_request_status NOT NULL,
    review_reason text,
    reviewed_by uuid,
    reviewed_at timestamp with time zone,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    CONSTRAINT university_domain_requests_domain_check CHECK (((char_length(domain) <= 253) AND (domain ~ '^[a-z0-9]([a-z0-9-]{0,61}[a-z0-9])?(\.[a-z0-9]([a-z0-9-]{0,61}[a-z0-9])?)+$'::text))),
    CONSTRAINT university_domain_requests_reason_check CHECK (((char_length(btrim(reason)) >= 3) AND (char_length(btrim(reason)) <= 500))),
    CONSTRAINT university_domain_requests_review_reason_check CHECK (((review_reason IS NULL) OR (char_length(review_reason) <= 2000)))
);

create table market.university_hides (
    id uuid DEFAULT gen_random_uuid() NOT NULL,
    university_id uuid NOT NULL,
    target_type text NOT NULL,
    target_id uuid NOT NULL,
    author_id uuid,
    hidden_by uuid,
    reason text NOT NULL,
    case_id uuid,
    status market.uni_hide_status DEFAULT 'hidden'::market.uni_hide_status NOT NULL,
    decided_by uuid,
    decided_at timestamp with time zone,
    decision_reason text,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    CONSTRAINT university_hides_decision_reason_check CHECK (((decision_reason IS NULL) OR (char_length(decision_reason) <= 2000))),
    CONSTRAINT university_hides_reason_check CHECK (((char_length(btrim(reason)) >= 3) AND (char_length(btrim(reason)) <= 500))),
    CONSTRAINT university_hides_target_type_check CHECK (target_type = ANY (ARRAY['post', 'comment']))
);

create table market.university_question_answers (
    question_id uuid NOT NULL,
    user_id uuid NOT NULL,
    option_index smallint NOT NULL,
    answered_at timestamp with time zone DEFAULT now() NOT NULL,
    CONSTRAINT university_question_answers_option_index_check CHECK (((option_index >= 0) AND (option_index <= 5)))
);

create table market.university_questions (
    id uuid DEFAULT gen_random_uuid() NOT NULL,
    university_id uuid NOT NULL,
    prompt text NOT NULL,
    options jsonb NOT NULL,
    created_by uuid,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    removed_at timestamp with time zone,
    removed_by uuid,
    removed_reason text,
    removed_by_staff boolean DEFAULT false NOT NULL,
    CONSTRAINT university_questions_options_check CHECK (((jsonb_typeof(options) = 'array'::text) AND ((jsonb_array_length(options) >= 2) AND (jsonb_array_length(options) <= 6)))),
    CONSTRAINT university_questions_prompt_check CHECK (((char_length(btrim(prompt)) >= 5) AND (char_length(btrim(prompt)) <= 200))),
    CONSTRAINT university_questions_removed_reason_check CHECK (((removed_reason IS NULL) OR (char_length(removed_reason) <= 500)))
);

create table market.university_slug_history (
    slug text NOT NULL,
    university_id uuid NOT NULL,
    released_at timestamp with time zone DEFAULT now() NOT NULL
);


alter table only market.api_tokens
    ADD CONSTRAINT api_tokens_pkey PRIMARY KEY (id);

alter table only market.api_tokens
    ADD CONSTRAINT api_tokens_token_hash_key UNIQUE (token_hash);

alter table only market.api_webhook_deliveries
    ADD CONSTRAINT api_webhook_deliveries_pkey PRIMARY KEY (id);

alter table only market.api_webhooks
    ADD CONSTRAINT api_webhooks_pkey PRIMARY KEY (id);

alter table only market.application_events
    ADD CONSTRAINT application_events_pkey PRIMARY KEY (id);

alter table only market.badge_awards
    ADD CONSTRAINT badge_awards_pkey PRIMARY KEY (id);

alter table only market.company_blocks
    ADD CONSTRAINT company_blocks_pkey PRIMARY KEY (student_id, org_id);

alter table only market.competition_awards
    ADD CONSTRAINT competition_awards_pkey PRIMARY KEY (student_id, competition_id, skill_id);

alter table only market.competition_judge_scores
    ADD CONSTRAINT competition_judge_scores_pkey PRIMARY KEY (team_id, judge_id);

alter table only market.competition_judges
    ADD CONSTRAINT competition_judges_pkey PRIMARY KEY (competition_id, teacher_id);

alter table only market.competition_team_members
    ADD CONSTRAINT competition_team_members_competition_id_student_id_key UNIQUE (competition_id, student_id);

alter table only market.competition_team_members
    ADD CONSTRAINT competition_team_members_pkey PRIMARY KEY (team_id, student_id);

alter table only market.competition_teams
    ADD CONSTRAINT competition_teams_competition_id_name_key UNIQUE (competition_id, name);

alter table only market.competition_teams
    ADD CONSTRAINT competition_teams_pkey PRIMARY KEY (id);

alter table only market.competitions
    ADD CONSTRAINT competitions_pkey PRIMARY KEY (id);

alter table only market.contact_requests
    ADD CONSTRAINT contact_requests_pkey PRIMARY KEY (id);

alter table only market.ecosphere_config
    ADD CONSTRAINT ecosphere_config_pkey PRIMARY KEY (university_id);

alter table only market.ecosphere_pages
    ADD CONSTRAINT ecosphere_pages_pkey PRIMARY KEY (id);

alter table only market.ecosphere_pages
    ADD CONSTRAINT ecosphere_pages_university_id_slug_key UNIQUE (university_id, slug);

alter table only market.final_year_batch_requests
    ADD CONSTRAINT final_year_batch_requests_pkey PRIMARY KEY (id);

alter table only market.hire_outcomes
    ADD CONSTRAINT hire_outcomes_pkey PRIMARY KEY (hire_id);

alter table only market.hires
    ADD CONSTRAINT hires_application_id_key UNIQUE (application_id);

alter table only market.hires
    ADD CONSTRAINT hires_pkey PRIMARY KEY (id);

alter table only market.job_applications
    ADD CONSTRAINT job_applications_job_id_student_id_key UNIQUE (job_id, student_id);

alter table only market.job_applications
    ADD CONSTRAINT job_applications_pkey PRIMARY KEY (id);

alter table only market.job_fair_booths
    ADD CONSTRAINT job_fair_booths_fair_id_org_id_key UNIQUE (fair_id, org_id);

alter table only market.job_fair_booths
    ADD CONSTRAINT job_fair_booths_pkey PRIMARY KEY (id);

alter table only market.job_fair_invites
    ADD CONSTRAINT job_fair_invites_pkey PRIMARY KEY (id);

alter table only market.job_fair_invites
    ADD CONSTRAINT job_fair_invites_token_hash_key UNIQUE (token_hash);

alter table only market.job_fair_queue
    ADD CONSTRAINT job_fair_queue_booth_id_position_key UNIQUE (booth_id, "position");

alter table only market.job_fair_queue
    ADD CONSTRAINT job_fair_queue_pkey PRIMARY KEY (id);

alter table only market.job_fair_slots
    ADD CONSTRAINT job_fair_slots_pkey PRIMARY KEY (id);

alter table only market.job_fairs
    ADD CONSTRAINT job_fairs_pkey PRIMARY KEY (id);

alter table only market.job_invites
    ADD CONSTRAINT job_invites_pkey PRIMARY KEY (job_id, student_id);

alter table only market.job_posts
    ADD CONSTRAINT job_posts_pkey PRIMARY KEY (id);

alter table only market.openings_seen
    ADD CONSTRAINT openings_seen_pkey PRIMARY KEY (user_id, category);

alter table only market.openings_weekly
    ADD CONSTRAINT openings_weekly_pkey PRIMARY KEY (university_id);

alter table only market.org_events
    ADD CONSTRAINT org_events_pkey PRIMARY KEY (id);

alter table only market.org_invites
    ADD CONSTRAINT org_invites_pkey PRIMARY KEY (id);

alter table only market.org_invites
    ADD CONSTRAINT org_invites_token_hash_key UNIQUE (token_hash);

alter table only market.org_members
    ADD CONSTRAINT org_members_pkey PRIMARY KEY (org_id, user_id);

alter table only market.org_members
    ADD CONSTRAINT org_members_user_id_key UNIQUE (user_id);

alter table only market.org_spam_reviews
    ADD CONSTRAINT org_spam_reviews_pkey PRIMARY KEY (id);

alter table only market.organizations
    ADD CONSTRAINT organizations_domain_key UNIQUE (domain);

alter table only market.organizations
    ADD CONSTRAINT organizations_pkey PRIMARY KEY (id);

alter table only market.organizations
    ADD CONSTRAINT organizations_slug_key UNIQUE (slug);

alter table only market.profile_views
    ADD CONSTRAINT profile_views_pkey PRIMARY KEY (id);

alter table only market.profile_views
    ADD CONSTRAINT profile_views_viewer_id_student_id_day_key UNIQUE (viewer_id, student_id, day);

alter table only market.recruiter_notes
    ADD CONSTRAINT recruiter_notes_pkey PRIMARY KEY (id);

alter table only market.recruiter_shortlists
    ADD CONSTRAINT recruiter_shortlists_pkey PRIMARY KEY (id);

alter table only market.sales_leads
    ADD CONSTRAINT sales_leads_pkey PRIMARY KEY (id);

alter table only market.saved_searches
    ADD CONSTRAINT saved_searches_pkey PRIMARY KEY (id);

alter table only market.search_audit
    ADD CONSTRAINT search_audit_pkey PRIMARY KEY (id);

alter table only market.semesters
    ADD CONSTRAINT semesters_pkey PRIMARY KEY (id);

alter table only market.shortlist_items
    ADD CONSTRAINT shortlist_items_pkey PRIMARY KEY (id);

alter table only market.shortlist_items
    ADD CONSTRAINT shortlist_items_shortlist_id_student_id_key UNIQUE (shortlist_id, student_id);

alter table only market.student_record_access_log
    ADD CONSTRAINT student_record_access_log_pkey PRIMARY KEY (id);

alter table only market.talent_index
    ADD CONSTRAINT talent_index_pkey PRIMARY KEY (student_id);

alter table only market.uni_stats
    ADD CONSTRAINT uni_stats_pkey PRIMARY KEY (university_id, area);

alter table only market.university_admin_invites
    ADD CONSTRAINT university_admin_invites_pkey PRIMARY KEY (id);

alter table only market.university_admin_invites
    ADD CONSTRAINT university_admin_invites_token_hash_key UNIQUE (token_hash);

alter table only market.university_admins
    ADD CONSTRAINT university_admins_pkey PRIMARY KEY (user_id);

alter table only market.university_audit_log
    ADD CONSTRAINT university_audit_log_pkey PRIMARY KEY (id);

alter table only market.university_badges
    ADD CONSTRAINT university_badges_pkey PRIMARY KEY (id);

alter table only market.university_claims
    ADD CONSTRAINT university_claims_pkey PRIMARY KEY (id);

alter table only market.university_domain_requests
    ADD CONSTRAINT university_domain_requests_pkey PRIMARY KEY (id);

alter table only market.university_hides
    ADD CONSTRAINT university_hides_pkey PRIMARY KEY (id);

alter table only market.university_question_answers
    ADD CONSTRAINT university_question_answers_pkey PRIMARY KEY (question_id, user_id);

alter table only market.university_questions
    ADD CONSTRAINT university_questions_pkey PRIMARY KEY (id);

alter table only market.university_slug_history
    ADD CONSTRAINT university_slug_history_pkey PRIMARY KEY (slug);





create index api_tokens_org_idx ON market.api_tokens USING btree (org_id, created_at DESC);

create index api_webhook_deliveries_due_idx ON market.api_webhook_deliveries USING btree (next_attempt_at) WHERE (status = 'pending'::text);

create index api_webhook_deliveries_hook_idx ON market.api_webhook_deliveries USING btree (webhook_id, created_at DESC);

create index api_webhooks_org_idx ON market.api_webhooks USING btree (org_id) WHERE active;

create index application_events_app_idx ON market.application_events USING btree (application_id, at);

create unique index badge_awards_active_idx ON market.badge_awards USING btree (badge_id, student_id) WHERE (revoked_at IS NULL);

create index badge_awards_awarded_by_idx ON market.badge_awards USING btree (awarded_by);

create index badge_awards_revoked_by_idx ON market.badge_awards USING btree (revoked_by);

create index badge_awards_student_idx ON market.badge_awards USING btree (student_id);

create index company_blocks_org_idx ON market.company_blocks USING btree (org_id);

create index competition_judge_scores_judge_idx ON market.competition_judge_scores USING btree (judge_id);

create index competition_judges_teacher_idx ON market.competition_judges USING btree (teacher_id);

create index competition_teams_comp_idx ON market.competition_teams USING btree (competition_id);

create index competitions_org_idx ON market.competitions USING btree (org_id, created_at DESC);

create index competitions_status_idx ON market.competitions USING btree (status, starts_at);

create index competitions_university_idx ON market.competitions USING btree (university_id, created_at DESC) WHERE (university_id IS NOT NULL);

create index contact_requests_org_idx ON market.contact_requests USING btree (org_id, created_at DESC);

create index contact_requests_pending_expiry_idx ON market.contact_requests USING btree (expires_at) WHERE (status = 'pending'::market.contact_status);

create unique index contact_requests_pending_idx ON market.contact_requests USING btree (org_id, student_id) WHERE (status = 'pending'::market.contact_status);

create index contact_requests_recruiter_idx ON market.contact_requests USING btree (recruiter_id, created_at DESC);

create index contact_requests_student_idx ON market.contact_requests USING btree (student_id, created_at DESC);

create index ecosphere_config_updated_by_idx ON market.ecosphere_config USING btree (updated_by);

create index ecosphere_pages_updated_by_idx ON market.ecosphere_pages USING btree (updated_by);

create index final_year_batch_requests_queue_idx ON market.final_year_batch_requests USING btree (status, created_at);

create index final_year_batch_requests_requested_by_idx ON market.final_year_batch_requests USING btree (requested_by);

create index final_year_batch_requests_reviewed_by_idx ON market.final_year_batch_requests USING btree (reviewed_by);

create index final_year_batch_requests_uni_idx ON market.final_year_batch_requests USING btree (university_id, created_at DESC);

create index hires_org_idx ON market.hires USING btree (org_id, hired_at DESC);

create index job_applications_job_idx ON market.job_applications USING btree (job_id, stage);

create index job_applications_student_idx ON market.job_applications USING btree (student_id, applied_at DESC);

create index job_fair_booths_org_idx ON market.job_fair_booths USING btree (org_id);

create index job_fair_invites_email_idx ON market.job_fair_invites USING btree (email);

create index job_fair_invites_fair_idx ON market.job_fair_invites USING btree (fair_id);

create index job_fair_invites_invited_by_idx ON market.job_fair_invites USING btree (invited_by);

create index job_fair_invites_org_idx ON market.job_fair_invites USING btree (accepted_org_id);

create unique index job_fair_queue_active_idx ON market.job_fair_queue USING btree (booth_id, student_id) WHERE (status = ANY (ARRAY['waiting'::market.fair_queue_status, 'called'::market.fair_queue_status, 'talking'::market.fair_queue_status]));

create index job_fair_queue_student_idx ON market.job_fair_queue USING btree (student_id);

create index job_fair_queue_thread_idx ON market.job_fair_queue USING btree (thread_id);

create index job_fair_slots_booth_idx ON market.job_fair_slots USING btree (booth_id, starts_at);

create index job_fair_slots_student_idx ON market.job_fair_slots USING btree (student_id);

create index job_fairs_created_by_idx ON market.job_fairs USING btree (created_by);

create index job_fairs_uni_idx ON market.job_fairs USING btree (university_id, starts_at DESC);

create index job_posts_live_idx ON market.job_posts USING btree (published_at DESC) WHERE (status = 'live'::market.job_status);

create index job_posts_org_idx ON market.job_posts USING btree (org_id, status, created_at DESC);

create index org_events_org_idx ON market.org_events USING btree (org_id, at DESC);

create index org_events_student_idx ON market.org_events USING btree (org_id, student_id, at DESC);

create index org_invites_email_idx ON market.org_invites USING btree (email) WHERE ((used_at IS NULL) AND (revoked_at IS NULL));

create index org_invites_org_idx ON market.org_invites USING btree (org_id, created_at DESC);

create index org_members_user_idx ON market.org_members USING btree (user_id);

create unique index org_spam_reviews_open_idx ON market.org_spam_reviews USING btree (org_id) WHERE (status = 'open'::text);

create index organizations_status_idx ON market.organizations USING btree (status, created_at);

create index profile_views_org_idx ON market.profile_views USING btree (org_id, at DESC);

create index profile_views_student_idx ON market.profile_views USING btree (student_id, at DESC);

create index recruiter_notes_student_idx ON market.recruiter_notes USING btree (org_id, student_id, created_at DESC);

create index recruiter_shortlists_org_idx ON market.recruiter_shortlists USING btree (org_id, created_at);

create index sales_leads_claimed_by_idx ON market.sales_leads USING btree (claimed_by) WHERE (claimed_by IS NOT NULL);

create index sales_leads_queue_idx ON market.sales_leads USING btree (status, created_at DESC);

create index sales_leads_university_idx ON market.sales_leads USING btree (university_id) WHERE (university_id IS NOT NULL);

create index saved_searches_due_idx ON market.saved_searches USING btree (last_run_at);

create index saved_searches_user_idx ON market.saved_searches USING btree (user_id);

create index search_audit_org_idx ON market.search_audit USING btree (org_id, at DESC);

create index semesters_created_by_idx ON market.semesters USING btree (created_by);

create index semesters_uni_idx ON market.semesters USING btree (university_id, starts_on);

create index shortlist_items_student_idx ON market.shortlist_items USING btree (student_id);

create index student_record_access_log_student_idx ON market.student_record_access_log USING btree (student_id, at DESC);

create index student_record_access_log_uni_idx ON market.student_record_access_log USING btree (university_id, at DESC);

create index student_record_access_log_viewer_idx ON market.student_record_access_log USING btree (viewer_id, at DESC);

create index talent_index_active_idx ON market.talent_index USING btree (last_active_at DESC);

create index talent_index_skills_idx ON market.talent_index USING gin (skills);

create index talent_index_tier_idx ON market.talent_index USING btree (tier);

create index talent_index_university_idx ON market.talent_index USING btree (university_id);

create index university_admin_invites_department_idx ON market.university_admin_invites USING btree (department_id);

create index university_admin_invites_email_idx ON market.university_admin_invites USING btree (email);

create index university_admin_invites_invited_by_idx ON market.university_admin_invites USING btree (invited_by);

create index university_admin_invites_uni_idx ON market.university_admin_invites USING btree (university_id, created_at DESC);

create index university_admins_department_idx ON market.university_admins USING btree (department_id);

create index university_admins_invited_by_idx ON market.university_admins USING btree (invited_by);

create unique index university_admins_one_owner_idx ON market.university_admins USING btree (university_id) WHERE (role = 'owner'::market.uni_admin_role);

create index university_admins_university_idx ON market.university_admins USING btree (university_id, role);

create index university_audit_log_actor_idx ON market.university_audit_log USING btree (actor_id);

create index university_audit_log_uni_idx ON market.university_audit_log USING btree (university_id, created_at DESC);

create index university_badges_created_by_idx ON market.university_badges USING btree (created_by);

create unique index university_badges_name_idx ON market.university_badges USING btree (university_id, lower(name)) WHERE (archived_at IS NULL);

create index university_badges_uni_idx ON market.university_badges USING btree (university_id);

create unique index university_claims_one_open_idx ON market.university_claims USING btree (university_id) WHERE (status = 'pending'::market.uni_request_status);

create index university_claims_queue_idx ON market.university_claims USING btree (status, created_at);

create index university_claims_requester_idx ON market.university_claims USING btree (requester_id);

create index university_claims_reviewed_by_idx ON market.university_claims USING btree (reviewed_by);

create index university_claims_university_idx ON market.university_claims USING btree (university_id, created_at DESC);

create unique index university_domain_requests_open_idx ON market.university_domain_requests USING btree (domain) WHERE (status = 'pending'::market.uni_request_status);

create index university_domain_requests_queue_idx ON market.university_domain_requests USING btree (status, created_at);

create index university_domain_requests_requested_by_idx ON market.university_domain_requests USING btree (requested_by);

create index university_domain_requests_reviewed_by_idx ON market.university_domain_requests USING btree (reviewed_by);

create index university_domain_requests_uni_idx ON market.university_domain_requests USING btree (university_id, created_at DESC);

create index university_hides_author_idx ON market.university_hides USING btree (author_id);

create index university_hides_case_idx ON market.university_hides USING btree (case_id);

create index university_hides_decided_by_idx ON market.university_hides USING btree (decided_by);

create index university_hides_hidden_by_idx ON market.university_hides USING btree (hidden_by);

create unique index university_hides_open_idx ON market.university_hides USING btree (target_type, target_id) WHERE (status = 'hidden'::market.uni_hide_status);

create index university_hides_target_idx ON market.university_hides USING btree (target_type, target_id);

create index university_hides_uni_idx ON market.university_hides USING btree (university_id, created_at DESC);

create index university_question_answers_user_idx ON market.university_question_answers USING btree (user_id);

create index university_questions_created_by_idx ON market.university_questions USING btree (created_by);

create index university_questions_removed_by_idx ON market.university_questions USING btree (removed_by);

create index university_questions_uni_idx ON market.university_questions USING btree (university_id) WHERE (removed_at IS NULL);

create index university_slug_history_uni_idx ON market.university_slug_history USING btree (university_id);


alter table only market.api_tokens
    ADD CONSTRAINT api_tokens_org_id_fkey FOREIGN KEY (org_id) REFERENCES market.organizations(id) ON DELETE CASCADE;

alter table only market.api_webhook_deliveries
    ADD CONSTRAINT api_webhook_deliveries_webhook_id_fkey FOREIGN KEY (webhook_id) REFERENCES market.api_webhooks(id) ON DELETE CASCADE;

alter table only market.api_webhooks
    ADD CONSTRAINT api_webhooks_org_id_fkey FOREIGN KEY (org_id) REFERENCES market.organizations(id) ON DELETE CASCADE;

alter table only market.application_events
    ADD CONSTRAINT application_events_application_id_fkey FOREIGN KEY (application_id) REFERENCES market.job_applications(id) ON DELETE CASCADE;

alter table only market.badge_awards
    ADD CONSTRAINT badge_awards_badge_id_fkey FOREIGN KEY (badge_id) REFERENCES market.university_badges(id) ON DELETE CASCADE;

alter table only market.company_blocks
    ADD CONSTRAINT company_blocks_org_id_fkey FOREIGN KEY (org_id) REFERENCES market.organizations(id) ON DELETE CASCADE;

alter table only market.competition_awards
    ADD CONSTRAINT competition_awards_competition_id_fkey FOREIGN KEY (competition_id) REFERENCES market.competitions(id) ON DELETE CASCADE;

alter table only market.competition_judge_scores
    ADD CONSTRAINT competition_judge_scores_team_id_fkey FOREIGN KEY (team_id) REFERENCES market.competition_teams(id) ON DELETE CASCADE;

alter table only market.competition_judges
    ADD CONSTRAINT competition_judges_competition_id_fkey FOREIGN KEY (competition_id) REFERENCES market.competitions(id) ON DELETE CASCADE;

alter table only market.competition_team_members
    ADD CONSTRAINT competition_team_members_competition_id_fkey FOREIGN KEY (competition_id) REFERENCES market.competitions(id) ON DELETE CASCADE;

alter table only market.competition_team_members
    ADD CONSTRAINT competition_team_members_team_id_fkey FOREIGN KEY (team_id) REFERENCES market.competition_teams(id) ON DELETE CASCADE;

alter table only market.competition_teams
    ADD CONSTRAINT competition_teams_competition_id_fkey FOREIGN KEY (competition_id) REFERENCES market.competitions(id) ON DELETE CASCADE;

alter table only market.competitions
    ADD CONSTRAINT competitions_org_id_fkey FOREIGN KEY (org_id) REFERENCES market.organizations(id) ON DELETE CASCADE;

alter table only market.contact_requests
    ADD CONSTRAINT contact_requests_org_id_fkey FOREIGN KEY (org_id) REFERENCES market.organizations(id) ON DELETE CASCADE;

alter table only market.hire_outcomes
    ADD CONSTRAINT hire_outcomes_hire_id_fkey FOREIGN KEY (hire_id) REFERENCES market.hires(id) ON DELETE CASCADE;

alter table only market.hires
    ADD CONSTRAINT hires_application_id_fkey FOREIGN KEY (application_id) REFERENCES market.job_applications(id) ON DELETE SET NULL;

alter table only market.hires
    ADD CONSTRAINT hires_job_id_fkey FOREIGN KEY (job_id) REFERENCES market.job_posts(id) ON DELETE SET NULL;

alter table only market.hires
    ADD CONSTRAINT hires_org_id_fkey FOREIGN KEY (org_id) REFERENCES market.organizations(id) ON DELETE CASCADE;

alter table only market.job_applications
    ADD CONSTRAINT job_applications_job_id_fkey FOREIGN KEY (job_id) REFERENCES market.job_posts(id) ON DELETE CASCADE;

alter table only market.job_fair_booths
    ADD CONSTRAINT job_fair_booths_fair_id_fkey FOREIGN KEY (fair_id) REFERENCES market.job_fairs(id) ON DELETE CASCADE;

alter table only market.job_fair_booths
    ADD CONSTRAINT job_fair_booths_org_id_fkey FOREIGN KEY (org_id) REFERENCES market.organizations(id) ON DELETE CASCADE;

alter table only market.job_fair_invites
    ADD CONSTRAINT job_fair_invites_accepted_org_id_fkey FOREIGN KEY (accepted_org_id) REFERENCES market.organizations(id) ON DELETE SET NULL;

alter table only market.job_fair_invites
    ADD CONSTRAINT job_fair_invites_fair_id_fkey FOREIGN KEY (fair_id) REFERENCES market.job_fairs(id) ON DELETE CASCADE;

alter table only market.job_fair_queue
    ADD CONSTRAINT job_fair_queue_booth_id_fkey FOREIGN KEY (booth_id) REFERENCES market.job_fair_booths(id) ON DELETE CASCADE;

alter table only market.job_fair_slots
    ADD CONSTRAINT job_fair_slots_booth_id_fkey FOREIGN KEY (booth_id) REFERENCES market.job_fair_booths(id) ON DELETE CASCADE;

alter table only market.job_invites
    ADD CONSTRAINT job_invites_job_id_fkey FOREIGN KEY (job_id) REFERENCES market.job_posts(id) ON DELETE CASCADE;

alter table only market.job_posts
    ADD CONSTRAINT job_posts_org_id_fkey FOREIGN KEY (org_id) REFERENCES market.organizations(id) ON DELETE CASCADE;

alter table only market.org_events
    ADD CONSTRAINT org_events_org_id_fkey FOREIGN KEY (org_id) REFERENCES market.organizations(id) ON DELETE CASCADE;

alter table only market.org_invites
    ADD CONSTRAINT org_invites_org_id_fkey FOREIGN KEY (org_id) REFERENCES market.organizations(id) ON DELETE CASCADE;

alter table only market.org_members
    ADD CONSTRAINT org_members_org_id_fkey FOREIGN KEY (org_id) REFERENCES market.organizations(id) ON DELETE CASCADE;

alter table only market.org_spam_reviews
    ADD CONSTRAINT org_spam_reviews_org_id_fkey FOREIGN KEY (org_id) REFERENCES market.organizations(id) ON DELETE CASCADE;

alter table only market.profile_views
    ADD CONSTRAINT profile_views_org_id_fkey FOREIGN KEY (org_id) REFERENCES market.organizations(id) ON DELETE CASCADE;

alter table only market.recruiter_notes
    ADD CONSTRAINT recruiter_notes_org_id_fkey FOREIGN KEY (org_id) REFERENCES market.organizations(id) ON DELETE CASCADE;

alter table only market.recruiter_shortlists
    ADD CONSTRAINT recruiter_shortlists_org_id_fkey FOREIGN KEY (org_id) REFERENCES market.organizations(id) ON DELETE CASCADE;

alter table only market.saved_searches
    ADD CONSTRAINT saved_searches_org_id_fkey FOREIGN KEY (org_id) REFERENCES market.organizations(id) ON DELETE CASCADE;

alter table only market.search_audit
    ADD CONSTRAINT search_audit_org_id_fkey FOREIGN KEY (org_id) REFERENCES market.organizations(id) ON DELETE CASCADE;

alter table only market.shortlist_items
    ADD CONSTRAINT shortlist_items_shortlist_id_fkey FOREIGN KEY (shortlist_id) REFERENCES market.recruiter_shortlists(id) ON DELETE CASCADE;

alter table only market.university_question_answers
    ADD CONSTRAINT university_question_answers_question_id_fkey FOREIGN KEY (question_id) REFERENCES market.university_questions(id) ON DELETE CASCADE;


-- University events (society events are community's): the stack's events rows with society_id null.
create table market.uni_events (
    id uuid default gen_random_uuid() not null primary key,
    university_id uuid not null,
    created_by uuid,
    type market.uni_event_type not null,
    scope market.uni_event_scope default 'university'::market.uni_event_scope not null,
    title text not null check (char_length(btrim(title)) between 3 and 120),
    description text check (description is null or char_length(description) <= 4000),
    starts_at timestamp with time zone not null,
    ends_at timestamp with time zone not null,
    location text check (location is null or char_length(btrim(location)) between 2 and 120),
    link text check (link is null or (link ~ '^https://[^[:space:]]+$' and char_length(link) <= 500)),
    capacity integer check (capacity is null or capacity between 1 and 20000),
    cancelled_at timestamp with time zone,
    created_at timestamp with time zone default now() not null,
    updated_at timestamp with time zone default now() not null,
    check (ends_at > starts_at and ends_at <= starts_at + interval '14 days'),
    check (location is not null or link is not null)
);
create index uni_events_uni_idx on market.uni_events (university_id, starts_at);
create index uni_events_global_idx on market.uni_events (starts_at) where scope = 'global' and cancelled_at is null;

create table market.uni_event_registrations (
    event_id uuid not null references market.uni_events(id) on delete cascade,
    user_id uuid not null,
    registered_at timestamp with time zone default now() not null,
    cancelled_at timestamp with time zone,
    checked_in_at timestamp with time zone,
    reminded_at timestamp with time zone,
    primary key (event_id, user_id)
);
create index uni_event_registrations_user_idx on market.uni_event_registrations (user_id);

-- ---------------------------------------------------------------------------------------------------------------
-- Event-fed copies of other services' facts (prd.md, "Reading another service's data"). No names or text: names,
-- departments' text and cities come from people's ProfileCards, one batch call per page.
-- ---------------------------------------------------------------------------------------------------------------

-- profile.updated (people): roles, universities, recruiter visibility and the talent filters' flags.
create table market.members (
  user_id uuid primary key,
  role text not null default 'student',
  university_id uuid,
  department_id uuid,
  department_hash text,
  graduation_year integer,
  visibility text not null default 'university',
  status text not null default 'active',
  onboarding_complete boolean not null default false,
  recruiter_visible boolean not null default false,
  looking_for text[] not null default '{}',
  availability text[] not null default '{}',
  remote_ok boolean not null default false,
  updated_at timestamptz not null default now()
);
create index members_university_idx on market.members (university_id);

-- sanction.changed (trust): organisations' throttles and suspensions; users' restrictions and bans.
create table market.sanctions (
  sanction_id uuid primary key,
  user_id uuid,
  org_id uuid,
  kind text not null check (kind in ('warn', 'suspend', 'ban', 'throttle')),
  until timestamptz,
  per_day integer,
  lifted boolean not null default false,
  updated_at timestamptz not null default now(),
  check ((user_id is null) <> (org_id is null))
);
create index sanctions_org_idx on market.sanctions (org_id) where org_id is not null;
create index sanctions_user_idx on market.sanctions (user_id) where user_id is not null;

-- entitlement.changed (billing, W12): grants for organisations, universities and users. Until billing publishes,
-- nothing is granted and every paid action refuses (fail-closed, as the stack's stubs did with no grant).
create table market.entitlements (
  subject_id uuid not null,
  key text not null,
  value jsonb not null,
  updated_at timestamptz not null default now(),
  primary key (subject_id, key)
);

-- Usage against a numeric grant (the stack's usage_counters through consume_quota): one row per subject, key and
-- period start (the first of the month, UTC).
create table market.quota_usage (
  subject_id uuid not null,
  key text not null,
  period_start date not null,
  used integer not null default 0 check (used >= 0),
  primary key (subject_id, key, period_start)
);

-- event.updated and induction.changed (community): Openings' society events and induction rounds.
create table market.community_openings (
  kind text not null check (kind in ('event', 'induction')),
  id uuid not null,
  society_id uuid,
  university_id uuid,
  status text not null,
  starts_at timestamptz,
  deadline timestamptz,
  paid boolean not null default false,
  published_at timestamptz,
  updated_at timestamptz not null default now(),
  primary key (kind, id)
);
create index community_openings_uni_idx on market.community_openings (university_id, kind);

-- Settings (platform_config today), copied from the stack's current versions; trust's config.changed and
-- config.portals_changed keep them.
create table market.config (
  key text primary key check (key ~ '^[a-z_]+\.[a-z_]+$'),
  value jsonb not null,
  version integer not null default 1,
  updated_at timestamptz not null default now()
);
insert into market.config (key, value) values
  ('recruit.limits', '{"invite_days": 7, "max_message": 1000, "min_message": 50, "daily_contacts": 50, "spam_decline_rate": 0.8, "spam_min_requests": 10, "contact_expiry_days": 14, "decline_cooloff_days": 90}'::jsonb),
  ('openings.limits', '{"page": 30, "this_week_posts": 5, "this_week_min_informative": 3}'::jsonb),
  ('marketing.stats_min', '200'::jsonb),
  ('portals.enabled', '{"faculty": true, "recruiter": false, "university": false}'::jsonb);

-- Staff actions on market's data (organisations, spam reviews, competitions, claims, domains, final-year
-- requests, sales leads, questions): one row per action with the state before and after (ops_audit_log on the
-- stack), copied to trust's /ops audit view by audit.recorded.
create table market.audit_log (
  id uuid primary key,
  staff_id uuid,
  action text not null,
  target_type text not null,
  target_id text not null,
  reason text,
  before jsonb,
  after jsonb,
  created_at timestamptz not null default now()
);
create index audit_log_target_idx on market.audit_log (target_type, target_id);

-- Who owns each university's portal (universities.owner_id and claimed_at on the stack; universities are people's).
create table market.university_owners (
  university_id uuid primary key,
  owner_id uuid not null,
  claimed_at timestamptz not null default now()
);
create unique index university_owners_owner_idx on market.university_owners (owner_id);

-- University announcements market posted through content (the posts, their meta and targets are content's): who
-- posted what when, for the daily limit and the coordinator's own list.
create table market.announcement_log (
  post_id uuid primary key,
  university_id uuid not null,
  created_by uuid,
  created_at timestamptz not null default now()
);
create index announcement_log_uni_idx on market.announcement_log (university_id, created_at);

-- Students' recruiter preferences (save_recruiter_prefs wrote profiles on the stack; market's since W2 Q4).
create table market.recruiter_prefs (
  user_id uuid primary key,
  availability text[] not null default '{}' check (availability <@ array['internship', 'full_time', 'part_time']),
  city text check (city is null or char_length(city) between 2 and 60),
  remote_ok boolean not null default false,
  updated_at timestamptz not null default now()
);

-- The skill catalogue's labels (work's, staff-curated), refreshed by the talent-index job from work's SkillCatalogue.
create table market.skills (
  id text primary key,
  name text not null,
  category text,
  retired boolean not null default false,
  updated_at timestamptz not null default now()
);

-- University media (logos, covers, page images; the stack's university-media bucket) that market keeps track of.
create table market.university_media (
  path text primary key,
  university_id uuid not null,
  uploaded_by uuid,
  created_at timestamptz not null default now()
);

-- Row-level security: default-deny for everyone but market's role; grants for the statements market makes.
-- The append-only logs get no delete (update only nulls an account's id when it goes).
alter table market.job_fairs enable row level security;
alter table market.job_fairs force row level security;
create policy job_fairs_owner on market.job_fairs for all to svc_market using (true) with check (true);
grant select, insert, update, delete on market.job_fairs to svc_market;
alter table market.university_admins enable row level security;
alter table market.university_admins force row level security;
create policy university_admins_owner on market.university_admins for all to svc_market using (true) with check (true);
grant select, insert, update, delete on market.university_admins to svc_market;
alter table market.contact_requests enable row level security;
alter table market.contact_requests force row level security;
create policy contact_requests_owner on market.contact_requests for all to svc_market using (true) with check (true);
grant select, insert, update, delete on market.contact_requests to svc_market;
alter table market.hires enable row level security;
alter table market.hires force row level security;
create policy hires_owner on market.hires for all to svc_market using (true) with check (true);
grant select, insert, update, delete on market.hires to svc_market;
alter table market.api_tokens enable row level security;
alter table market.api_tokens force row level security;
create policy api_tokens_owner on market.api_tokens for all to svc_market using (true) with check (true);
grant select, insert, update, delete on market.api_tokens to svc_market;
alter table market.api_webhook_deliveries enable row level security;
alter table market.api_webhook_deliveries force row level security;
create policy api_webhook_deliveries_owner on market.api_webhook_deliveries for all to svc_market using (true) with check (true);
grant select, insert, update, delete on market.api_webhook_deliveries to svc_market;
alter table market.api_webhooks enable row level security;
alter table market.api_webhooks force row level security;
create policy api_webhooks_owner on market.api_webhooks for all to svc_market using (true) with check (true);
grant select, insert, update, delete on market.api_webhooks to svc_market;
alter table market.application_events enable row level security;
alter table market.application_events force row level security;
create policy application_events_owner on market.application_events for all to svc_market using (true) with check (true);
grant select, insert, update on market.application_events to svc_market;
alter table market.badge_awards enable row level security;
alter table market.badge_awards force row level security;
create policy badge_awards_owner on market.badge_awards for all to svc_market using (true) with check (true);
grant select, insert, update, delete on market.badge_awards to svc_market;
alter table market.company_blocks enable row level security;
alter table market.company_blocks force row level security;
create policy company_blocks_owner on market.company_blocks for all to svc_market using (true) with check (true);
grant select, insert, update, delete on market.company_blocks to svc_market;
alter table market.competition_awards enable row level security;
alter table market.competition_awards force row level security;
create policy competition_awards_owner on market.competition_awards for all to svc_market using (true) with check (true);
grant select, insert, update, delete on market.competition_awards to svc_market;
alter table market.competition_judge_scores enable row level security;
alter table market.competition_judge_scores force row level security;
create policy competition_judge_scores_owner on market.competition_judge_scores for all to svc_market using (true) with check (true);
grant select, insert, update, delete on market.competition_judge_scores to svc_market;
alter table market.competition_judges enable row level security;
alter table market.competition_judges force row level security;
create policy competition_judges_owner on market.competition_judges for all to svc_market using (true) with check (true);
grant select, insert, update, delete on market.competition_judges to svc_market;
alter table market.competition_team_members enable row level security;
alter table market.competition_team_members force row level security;
create policy competition_team_members_owner on market.competition_team_members for all to svc_market using (true) with check (true);
grant select, insert, update, delete on market.competition_team_members to svc_market;
alter table market.competition_teams enable row level security;
alter table market.competition_teams force row level security;
create policy competition_teams_owner on market.competition_teams for all to svc_market using (true) with check (true);
grant select, insert, update, delete on market.competition_teams to svc_market;
alter table market.competitions enable row level security;
alter table market.competitions force row level security;
create policy competitions_owner on market.competitions for all to svc_market using (true) with check (true);
grant select, insert, update, delete on market.competitions to svc_market;
alter table market.ecosphere_config enable row level security;
alter table market.ecosphere_config force row level security;
create policy ecosphere_config_owner on market.ecosphere_config for all to svc_market using (true) with check (true);
grant select, insert, update, delete on market.ecosphere_config to svc_market;
alter table market.ecosphere_pages enable row level security;
alter table market.ecosphere_pages force row level security;
create policy ecosphere_pages_owner on market.ecosphere_pages for all to svc_market using (true) with check (true);
grant select, insert, update, delete on market.ecosphere_pages to svc_market;
alter table market.final_year_batch_requests enable row level security;
alter table market.final_year_batch_requests force row level security;
create policy final_year_batch_requests_owner on market.final_year_batch_requests for all to svc_market using (true) with check (true);
grant select, insert, update, delete on market.final_year_batch_requests to svc_market;
alter table market.hire_outcomes enable row level security;
alter table market.hire_outcomes force row level security;
create policy hire_outcomes_owner on market.hire_outcomes for all to svc_market using (true) with check (true);
grant select, insert, update, delete on market.hire_outcomes to svc_market;
alter table market.job_applications enable row level security;
alter table market.job_applications force row level security;
create policy job_applications_owner on market.job_applications for all to svc_market using (true) with check (true);
grant select, insert, update, delete on market.job_applications to svc_market;
alter table market.job_fair_booths enable row level security;
alter table market.job_fair_booths force row level security;
create policy job_fair_booths_owner on market.job_fair_booths for all to svc_market using (true) with check (true);
grant select, insert, update, delete on market.job_fair_booths to svc_market;
alter table market.job_fair_invites enable row level security;
alter table market.job_fair_invites force row level security;
create policy job_fair_invites_owner on market.job_fair_invites for all to svc_market using (true) with check (true);
grant select, insert, update, delete on market.job_fair_invites to svc_market;
alter table market.job_fair_queue enable row level security;
alter table market.job_fair_queue force row level security;
create policy job_fair_queue_owner on market.job_fair_queue for all to svc_market using (true) with check (true);
grant select, insert, update, delete on market.job_fair_queue to svc_market;
alter table market.job_fair_slots enable row level security;
alter table market.job_fair_slots force row level security;
create policy job_fair_slots_owner on market.job_fair_slots for all to svc_market using (true) with check (true);
grant select, insert, update, delete on market.job_fair_slots to svc_market;
alter table market.job_invites enable row level security;
alter table market.job_invites force row level security;
create policy job_invites_owner on market.job_invites for all to svc_market using (true) with check (true);
grant select, insert, update, delete on market.job_invites to svc_market;
alter table market.job_posts enable row level security;
alter table market.job_posts force row level security;
create policy job_posts_owner on market.job_posts for all to svc_market using (true) with check (true);
grant select, insert, update, delete on market.job_posts to svc_market;
alter table market.openings_seen enable row level security;
alter table market.openings_seen force row level security;
create policy openings_seen_owner on market.openings_seen for all to svc_market using (true) with check (true);
grant select, insert, update, delete on market.openings_seen to svc_market;
alter table market.openings_weekly enable row level security;
alter table market.openings_weekly force row level security;
create policy openings_weekly_owner on market.openings_weekly for all to svc_market using (true) with check (true);
grant select, insert, update, delete on market.openings_weekly to svc_market;
alter table market.org_events enable row level security;
alter table market.org_events force row level security;
create policy org_events_owner on market.org_events for all to svc_market using (true) with check (true);
grant select, insert, update on market.org_events to svc_market;
alter table market.org_invites enable row level security;
alter table market.org_invites force row level security;
create policy org_invites_owner on market.org_invites for all to svc_market using (true) with check (true);
grant select, insert, update, delete on market.org_invites to svc_market;
alter table market.org_members enable row level security;
alter table market.org_members force row level security;
create policy org_members_owner on market.org_members for all to svc_market using (true) with check (true);
grant select, insert, update, delete on market.org_members to svc_market;
alter table market.org_spam_reviews enable row level security;
alter table market.org_spam_reviews force row level security;
create policy org_spam_reviews_owner on market.org_spam_reviews for all to svc_market using (true) with check (true);
grant select, insert, update, delete on market.org_spam_reviews to svc_market;
alter table market.organizations enable row level security;
alter table market.organizations force row level security;
create policy organizations_owner on market.organizations for all to svc_market using (true) with check (true);
grant select, insert, update, delete on market.organizations to svc_market;
alter table market.profile_views enable row level security;
alter table market.profile_views force row level security;
create policy profile_views_owner on market.profile_views for all to svc_market using (true) with check (true);
grant select, insert, update, delete on market.profile_views to svc_market;
alter table market.recruiter_notes enable row level security;
alter table market.recruiter_notes force row level security;
create policy recruiter_notes_owner on market.recruiter_notes for all to svc_market using (true) with check (true);
grant select, insert, update, delete on market.recruiter_notes to svc_market;
alter table market.recruiter_shortlists enable row level security;
alter table market.recruiter_shortlists force row level security;
create policy recruiter_shortlists_owner on market.recruiter_shortlists for all to svc_market using (true) with check (true);
grant select, insert, update, delete on market.recruiter_shortlists to svc_market;
alter table market.sales_leads enable row level security;
alter table market.sales_leads force row level security;
create policy sales_leads_owner on market.sales_leads for all to svc_market using (true) with check (true);
grant select, insert, update, delete on market.sales_leads to svc_market;
alter table market.saved_searches enable row level security;
alter table market.saved_searches force row level security;
create policy saved_searches_owner on market.saved_searches for all to svc_market using (true) with check (true);
grant select, insert, update, delete on market.saved_searches to svc_market;
alter table market.search_audit enable row level security;
alter table market.search_audit force row level security;
create policy search_audit_owner on market.search_audit for all to svc_market using (true) with check (true);
grant select, insert, update on market.search_audit to svc_market;
alter table market.semesters enable row level security;
alter table market.semesters force row level security;
create policy semesters_owner on market.semesters for all to svc_market using (true) with check (true);
grant select, insert, update, delete on market.semesters to svc_market;
alter table market.shortlist_items enable row level security;
alter table market.shortlist_items force row level security;
create policy shortlist_items_owner on market.shortlist_items for all to svc_market using (true) with check (true);
grant select, insert, update, delete on market.shortlist_items to svc_market;
alter table market.student_record_access_log enable row level security;
alter table market.student_record_access_log force row level security;
create policy student_record_access_log_owner on market.student_record_access_log for all to svc_market using (true) with check (true);
grant select, insert, update on market.student_record_access_log to svc_market;
alter table market.talent_index enable row level security;
alter table market.talent_index force row level security;
create policy talent_index_owner on market.talent_index for all to svc_market using (true) with check (true);
grant select, insert, update, delete on market.talent_index to svc_market;
alter table market.uni_stats enable row level security;
alter table market.uni_stats force row level security;
create policy uni_stats_owner on market.uni_stats for all to svc_market using (true) with check (true);
grant select, insert, update, delete on market.uni_stats to svc_market;
alter table market.university_admin_invites enable row level security;
alter table market.university_admin_invites force row level security;
create policy university_admin_invites_owner on market.university_admin_invites for all to svc_market using (true) with check (true);
grant select, insert, update, delete on market.university_admin_invites to svc_market;
alter table market.university_audit_log enable row level security;
alter table market.university_audit_log force row level security;
create policy university_audit_log_owner on market.university_audit_log for all to svc_market using (true) with check (true);
grant select, insert, update on market.university_audit_log to svc_market;
alter table market.university_badges enable row level security;
alter table market.university_badges force row level security;
create policy university_badges_owner on market.university_badges for all to svc_market using (true) with check (true);
grant select, insert, update, delete on market.university_badges to svc_market;
alter table market.university_claims enable row level security;
alter table market.university_claims force row level security;
create policy university_claims_owner on market.university_claims for all to svc_market using (true) with check (true);
grant select, insert, update, delete on market.university_claims to svc_market;
alter table market.university_domain_requests enable row level security;
alter table market.university_domain_requests force row level security;
create policy university_domain_requests_owner on market.university_domain_requests for all to svc_market using (true) with check (true);
grant select, insert, update, delete on market.university_domain_requests to svc_market;
alter table market.university_hides enable row level security;
alter table market.university_hides force row level security;
create policy university_hides_owner on market.university_hides for all to svc_market using (true) with check (true);
grant select, insert, update, delete on market.university_hides to svc_market;
alter table market.university_question_answers enable row level security;
alter table market.university_question_answers force row level security;
create policy university_question_answers_owner on market.university_question_answers for all to svc_market using (true) with check (true);
grant select, insert, update, delete on market.university_question_answers to svc_market;
alter table market.university_questions enable row level security;
alter table market.university_questions force row level security;
create policy university_questions_owner on market.university_questions for all to svc_market using (true) with check (true);
grant select, insert, update, delete on market.university_questions to svc_market;
alter table market.university_slug_history enable row level security;
alter table market.university_slug_history force row level security;
create policy university_slug_history_owner on market.university_slug_history for all to svc_market using (true) with check (true);
grant select, insert, update, delete on market.university_slug_history to svc_market;
alter table market.uni_events enable row level security;
alter table market.uni_events force row level security;
create policy uni_events_owner on market.uni_events for all to svc_market using (true) with check (true);
grant select, insert, update, delete on market.uni_events to svc_market;
alter table market.uni_event_registrations enable row level security;
alter table market.uni_event_registrations force row level security;
create policy uni_event_registrations_owner on market.uni_event_registrations for all to svc_market using (true) with check (true);
grant select, insert, update, delete on market.uni_event_registrations to svc_market;
alter table market.members enable row level security;
alter table market.members force row level security;
create policy members_owner on market.members for all to svc_market using (true) with check (true);
grant select, insert, update, delete on market.members to svc_market;
alter table market.sanctions enable row level security;
alter table market.sanctions force row level security;
create policy sanctions_owner on market.sanctions for all to svc_market using (true) with check (true);
grant select, insert, update, delete on market.sanctions to svc_market;
alter table market.entitlements enable row level security;
alter table market.entitlements force row level security;
create policy entitlements_owner on market.entitlements for all to svc_market using (true) with check (true);
grant select, insert, update, delete on market.entitlements to svc_market;
alter table market.quota_usage enable row level security;
alter table market.quota_usage force row level security;
create policy quota_usage_owner on market.quota_usage for all to svc_market using (true) with check (true);
grant select, insert, update, delete on market.quota_usage to svc_market;
alter table market.community_openings enable row level security;
alter table market.community_openings force row level security;
create policy community_openings_owner on market.community_openings for all to svc_market using (true) with check (true);
grant select, insert, update, delete on market.community_openings to svc_market;
alter table market.config enable row level security;
alter table market.config force row level security;
create policy config_owner on market.config for all to svc_market using (true) with check (true);
grant select, insert, update, delete on market.config to svc_market;
alter table market.audit_log enable row level security;
alter table market.audit_log force row level security;
create policy audit_log_owner on market.audit_log for all to svc_market using (true) with check (true);
grant select, insert, update on market.audit_log to svc_market;
alter table market.university_owners enable row level security;
alter table market.university_owners force row level security;
create policy university_owners_owner on market.university_owners for all to svc_market using (true) with check (true);
grant select, insert, update, delete on market.university_owners to svc_market;
alter table market.announcement_log enable row level security;
alter table market.announcement_log force row level security;
create policy announcement_log_owner on market.announcement_log for all to svc_market using (true) with check (true);
grant select, insert, update, delete on market.announcement_log to svc_market;
alter table market.recruiter_prefs enable row level security;
alter table market.recruiter_prefs force row level security;
create policy recruiter_prefs_owner on market.recruiter_prefs for all to svc_market using (true) with check (true);
grant select, insert, update, delete on market.recruiter_prefs to svc_market;
alter table market.skills enable row level security;
alter table market.skills force row level security;
create policy skills_owner on market.skills for all to svc_market using (true) with check (true);
grant select, insert, update, delete on market.skills to svc_market;
alter table market.university_media enable row level security;
alter table market.university_media force row level security;
create policy university_media_owner on market.university_media for all to svc_market using (true) with check (true);
grant select, insert, update, delete on market.university_media to svc_market;
