-- Migration: 002_seed_portfolio.sql
-- Purpose:   Seed initial portfolio content matching the starter layout so a
--            fresh deployment looks complete immediately and can be edited via /admin.
-- Note:      Admin credentials are NOT hardcoded here for security; bootstrap the
--            first admin account via environment variables or /admin/setup.

-- 1. Site Profile (single row)
INSERT INTO site_profile (
    id,
    brand_badge,
    display_name,
    is_available,
    availability_text,
    avatar_badge,
    hero_eyebrow,
    hero_title,
    hero_title_accent,
    hero_subtitle,
    hero_bio,
    primary_cta_label,
    primary_cta_url,
    secondary_cta_label,
    secondary_cta_url,
    hero_tags,
    profile_heading,
    profile_summary,
    contact_heading,
    contact_summary,
    footer_quote,
    footer_label
) VALUES (
    1,
    'SEC',
    '[YOUR NAME]',
    TRUE,
    'AVAILABLE FOR OPPORTUNITIES',
    'RED + BLUE',
    'HELLO WORLD! I''M',
    'Curious mind.',
    'Calm under pressure.',
    'Cybersecurity Student | Security Researcher | Ethical Hacking Enthusiast',
    'I''m a cybersecurity student who loves turning messy security problems into clear, human-readable fixes. From mobile forensics to network threat hunting, I build and break things in controlled labs so real users stay safer online.',
    'Explore My Work',
    '#projects',
    'Get In Touch',
    '#contact',
    '[
        {"label": "Cyber Enthusiast", "accent": "neutral"},
        {"label": "Ethical Hacking", "accent": "red"},
        {"label": "Security Research", "accent": "blue"},
        {"label": "Continuous Learner", "accent": "neutral"}
    ]'::jsonb,
    'Beyond the Firewall.',
    'My approach blends red-team empathy with blue-team precision: every vulnerability is a story about how software was built under deadline, and every detection rule is a guardrail for the people who rely on it.',
    'Start a Conversation.',
    'Available for cybersecurity internships, SOC analyst roles, and collaborative security research.',
    '$ Stay curious. Keep learning. Stay secure.',
    'Threat Desk Workbench'
)
ON CONFLICT (id) DO NOTHING;

-- 2. Focus Areas (01 // PROFILE)
DO $$
BEGIN
    IF NOT EXISTS (SELECT 1 FROM focus_areas) THEN
        INSERT INTO focus_areas (title, subtitle, icon_key, accent_color, display_order) VALUES
            ('Mobile Forensics',    'APK & SQLite triage',      'smartphone',   'red',  1),
            ('Network Security',    'PCAP & Zeek monitoring',   'network',      'blue', 2),
            ('VAPT',                'Scoped pentesting',        'target',       'red',  3),
            ('DFIR',                'Memory & log forensics',   'file-search',  'blue', 4),
            ('Web App Security',    'OWASP Top 10 & APIs',      'shield-alert', 'red',  5),
            ('Malware Analysis',    'YARA & sandbox triage',    'bug',          'red',  6),
            ('OSINT',               'Surface & leak intel',     'radar',        'blue', 7),
            ('Cloud Security',      'IAM & containers',         'cloud',        'blue', 8),
            ('Cryptography',        'TLS & key hygiene',        'key-round',    'red',  9),
            ('Reverse Engineering', 'Ghidra & JADX',            'cpu',          'red',  10);
    END IF;
END $$;

-- 3. Experiences (02 // EXPERIENCE)
DO $$
BEGIN
    IF NOT EXISTS (SELECT 1 FROM experiences) THEN
        INSERT INTO experiences (
            role_title, organization, work_mode, status_label, role_type,
            date_range, is_current, description, accent_color, display_order
        ) VALUES
            (
                'Security Research Assistant',
                'University Cyber Defense Lab',
                'Remote',
                'Current',
                'Research',
                '2025 – Present',
                TRUE,
                'Auditing Android builds with Frida & MobSF and writing student lab guides.',
                'blue',
                1
            ),
            (
                'Junior VAPT Intern',
                'AegisSec Advisory',
                'Hybrid',
                'Completed',
                'Internship',
                'Summer 2024',
                FALSE,
                'Supported web/API pentests and authored clear fix verification reports.',
                'red',
                2
            );
    END IF;
END $$;

-- 4. Education (03 // EDUCATION)
DO $$
BEGIN
    IF NOT EXISTS (SELECT 1 FROM education) THEN
        INSERT INTO education (
            degree, institution, date_range, gpa_honors, coursework, accent_color, display_order
        ) VALUES (
            'B.S. Cybersecurity & DFIR',
            'State Institute of Technology',
            '2022 – 2026',
            'CGPA: 3.86 / 4.0 • Dean''s List',
            'Network Defense, Digital Forensics, Applied Cryptography, Malware Analysis.',
            'blue',
            1
        );
    END IF;
END $$;

-- 5. Projects (04 // PROJECTS)
INSERT INTO projects (
    title, slug, category_label, filter_key, summary, content_markdown,
    tech_stack, accent_color, is_featured, is_published, display_order
) VALUES
    (
        'DroidTrace Forensics',
        'droidtrace-forensics',
        'Mobile Forensics',
        'Mobile',
        'Automated Android SQLite recovery and Frida hook runner.',
        '## DroidTrace Forensics' || E'\n\n' || 'Automated Android SQLite recovery and Frida hook runner for authorized mobile lab investigations.',
        ARRAY['Python', 'Frida', 'SQLite', 'Android'],
        'red',
        TRUE,
        TRUE,
        1
    ),
    (
        'PacketPulse IDS',
        'packetpulse-ids',
        'Network Security',
        'Network',
        'Zeek + Suricata alert triage with clean human-readable summaries.',
        '## PacketPulse IDS' || E'\n\n' || 'Zeek + Suricata alert triage pipeline turning noisy packet captures into concise defender summaries.',
        ARRAY['Zeek', 'Suricata', 'Python', 'PCAP'],
        'blue',
        TRUE,
        TRUE,
        2
    ),
    (
        'ScopeCheck Recon',
        'scopecheck-recon',
        'VAPT',
        'VAPT',
        'Scope-locked recon helper with Markdown report output.',
        '## ScopeCheck Recon' || E'\n\n' || 'Scope-enforced reconnaissance helper that validates targets against authorized CIDRs before running checks.',
        ARRAY['Bash', 'Nmap', 'Markdown'],
        'red',
        TRUE,
        TRUE,
        3
    )
ON CONFLICT (slug) DO NOTHING;

-- 6. Skills (05 // SKILLS)
INSERT INTO skills (name, category, display_order) VALUES
    ('Burp Suite',   'AppSec',    1),
    ('Nmap',         'Network',   2),
    ('Wireshark',    'Network',   3),
    ('Volatility 3', 'DFIR',      4),
    ('Frida',        'Mobile',    5),
    ('JADX',         'Reverse',   6),
    ('MobSF',        'Mobile',    7),
    ('Python',       'Scripting', 8),
    ('Bash',         'Scripting', 9),
    ('Kali Linux',   'OS',        10)
ON CONFLICT (name) DO NOTHING;

-- 7. Certifications (06 // CERTIFICATIONS)
DO $$
BEGIN
    IF NOT EXISTS (SELECT 1 FROM certifications) THEN
        INSERT INTO certifications (
            name, issuer, status_label, year_label, accent_color, display_order
        ) VALUES
            ('CompTIA Security+', 'CompTIA',      'Verified', '2025', 'blue', 1),
            ('eJPT Pentester',    'INE Security', 'Verified', '2024', 'red',  2);
    END IF;
END $$;

-- 8. Writeups / Blogs (07 // BLOGS)
INSERT INTO writeups (
    title, slug, category_label, excerpt, content_markdown,
    tags, reading_time_mins, accent_color, is_published, published_at
) VALUES
    (
        'Frida Hooking for Beginners',
        'frida-hooking-for-beginners',
        'Mobile Security',
        'Inspecting Android SSL pinning in authorized test labs.',
        '## Frida Hooking for Beginners' || E'\n\n' || 'A practical walkthrough of inspecting Android SSL pinning in authorized lab environments.',
        ARRAY['Frida', 'Android', 'Mobile Security'],
        6,
        'red',
        TRUE,
        NOW() - INTERVAL '14 days'
    ),
    (
        'Volatility 3 Memory Forensics',
        'volatility-3-memory-forensics',
        'DFIR',
        'Tracking injected processes across Windows RAM images.',
        '## Volatility 3 Memory Forensics' || E'\n\n' || 'How to triage suspicious process trees and injected memory regions using Volatility 3 plugins.',
        ARRAY['Volatility 3', 'DFIR', 'Memory Forensics'],
        8,
        'blue',
        TRUE,
        NOW() - INTERVAL '7 days'
    )
ON CONFLICT (slug) DO NOTHING;
