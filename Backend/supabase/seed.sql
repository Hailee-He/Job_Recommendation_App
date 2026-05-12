-- ============================================================================
-- JobRecApp - Seed Jobs
--
-- Run this AFTER schema.sql.
--
-- This file replaces old SAMPLE rows with REAL_SEED rows that use public job
-- posting URLs. USAJOBS rows are NOT deleted.
-- ============================================================================

delete from public.favorites
where job_id in (
  select id from public.jobs
  where source in ('SAMPLE', 'REAL_SEED')
);

delete from public.jobs
where source in ('SAMPLE', 'REAL_SEED');

insert into public.jobs (
  source,
  external_id,
  title,
  company,
  location,
  category,
  description,
  requirements,
  skills,
  key_requirements,
  is_remote,
  posted_at,
  job_url
)
values
(
  'REAL_SEED',
  'real-secureframe-new-grad-software-engineer-product',
  'New Grad Software Engineer, Product',
  'Secureframe',
  'Remote / United States',
  'software engineering',
  $$Build and ship product features for a security and compliance software platform. Work across frontend, backend, APIs, and product workflows while learning from senior engineers in a startup environment.$$, 
  array[
    $$Bachelor's degree in Computer Science, Engineering, Physics, Math, or related field.$$, 
    $$Graduation date around Winter 2025 or Spring 2026.$$, 
    $$Experience from internships, co-ops, startups, or strong technical projects.$$, 
    $$Modern programming language experience such as Ruby, TypeScript, or Python.$$
  ],
  array['Python', 'TypeScript', 'Ruby', 'REST', 'Computer Science', 'Software Engineering'],
  array[
    $$Education: Bachelor's degree in Computer Science, Engineering, Physics, Math, or related field$$,
    $$Experience: New grad with internship, startup, co-op, or project experience$$,
    $$Major: Computer Science, Engineering, Physics, or Mathematics is relevant$$,
    $$Focus: Product engineering, APIs, full-stack development, and startup execution$$
  ],
  true,
  now() - interval '1 day',
  'https://jobs.lever.co/secureframe/5138ce50-65dc-4818-8940-a78b3d0bbd4f'
),
(
  'REAL_SEED',
  'real-pyka-software-engineering-intern',
  'Software Engineering Intern',
  'Pyka',
  'Alameda, CA',
  'software engineering',
  $$Work on software systems for autonomous electric aircraft. Contribute to safety-critical systems, robotics, aviation software, Linux tooling, and C++ development.$$, 
  array[
    $$Currently pursuing a degree in Computer Science, Software Engineering, Robotics, or related field.$$, 
    $$Graduating in 2026 or 2027.$$, 
    $$Experience with C++, Linux, Git, and complex technical codebases.$$, 
    $$Interest in robotics, aviation, autonomous systems, or sustainability.$$
  ],
  array['C++', 'Linux', 'Git', 'Robotics', 'Computer Science', 'Software Engineering'],
  array[
    $$Education: Pursuing Computer Science, Software Engineering, Robotics, or related degree$$,
    $$Experience: Internship level; graduating in 2026 or 2027$$,
    $$Major: Computer Science, Software Engineering, or Robotics is relevant$$,
    $$Focus: C++, Linux, autonomous systems, robotics, and aviation software$$
  ],
  false,
  now() - interval '1 day',
  'https://jobs.lever.co/pyka/5c1e9c86-9dce-4f01-b773-9562c08d5ecf'
),
(
  'REAL_SEED',
  'real-actian-ai-engineering-intern',
  'AI Engineering Intern',
  'Actian',
  'Remote / United States',
  'machine learning',
  $$Join an AI engineering team building AI-powered applications and tools. Work on software development tasks that integrate machine learning models into real-world products and services.$$, 
  array[
    $$Internship role for students interested in AI engineering and software development.$$, 
    $$Experience with Python, APIs, machine learning concepts, or production software is helpful.$$, 
    $$Ability to contribute to AI-powered applications and collaborate with experienced engineers.$$
  ],
  array['Python', 'Machine Learning', 'AI', 'REST', 'Software Engineering', 'Computer Science'],
  array[
    $$Education: Computer Science, AI, Data Science, or related technical field is relevant$$,
    $$Experience: Internship-level AI or software engineering experience$$,
    $$Major: Computer Science, AI, Data Science, or Engineering is relevant$$,
    $$Focus: AI applications, machine learning integration, APIs, and software development$$
  ],
  true,
  now() - interval '2 days',
  'https://jobs.lever.co/actian/7e55f709-5eb0-472e-bdc4-d89f93b0608f'
),
(
  'REAL_SEED',
  'real-symmetry-full-stack-software-engineer-intern',
  'Full Stack Software Engineer - 2026 Summer Intern',
  'Symmetry Systems',
  'Remote',
  'full stack',
  $$Assist in developing and testing new features for a security platform. Work with cross-functional teams on data analysis, visualization, research, documentation, and software development.$$, 
  array[
    $$2026 summer internship, 10-12 weeks.$$, 
    $$Experience with full-stack development, testing, data visualization, or security-related projects is helpful.$$, 
    $$Interest in emerging threats, security platforms, and software development.$$
  ],
  array['JavaScript', 'Python', 'REST', 'Testing', 'Cybersecurity', 'Data Analysis', 'Computer Science'],
  array[
    $$Education: Computer Science, Cybersecurity, Data Science, or related field is relevant$$,
    $$Experience: Internship or project experience in full-stack development$$,
    $$Major: Computer Science, Cybersecurity, or Data Science is relevant$$,
    $$Focus: Full-stack features, testing, security platform development, and data visualization$$
  ],
  true,
  now() - interval '2 days',
  'https://jobs.lever.co/SymmetrySystems/dbca271b-a99b-48ab-83f2-b596a037ad65'
),
(
  'REAL_SEED',
  'real-woven-software-engineer-arene-tooling-internship',
  'Software Engineer, Arene Tooling Internship',
  'Woven by Toyota',
  'Tokyo, Japan',
  'software engineering',
  $$Work on developer tooling and software engineering systems for Woven by Toyota. The internship is on-site and focuses on engineering tools, software quality, and technical development.$$, 
  array[
    $$Currently pursuing an Associate's, Bachelor's, Master's, or PhD degree.$$, 
    $$Expected graduation by the end of March 2028.$$, 
    $$No more than 24 months of professional full-time work experience.$$, 
    $$Must be available for a 3-month on-site internship in 2026.$$
  ],
  array['Software Engineering', 'Developer Tools', 'Testing', 'Computer Science'],
  array[
    $$Education: Associate's, Bachelor's, Master's, or PhD program accepted$$,
    $$Experience: Internship level; no more than 24 months full-time experience$$,
    $$Major: Computer Science or Engineering is relevant$$,
    $$Focus: Developer tooling, software quality, and engineering systems$$
  ],
  false,
  now() - interval '3 days',
  'https://jobs.lever.co/woven-by-toyota/5d3711a5-e70a-4149-9abe-f33f2c6d8794'
),
(
  'REAL_SEED',
  'real-google-software-engineer-iii-full-stack-ai-tools',
  'Software Engineer III, Full Stack, AI Development Tools',
  'Google',
  'United States',
  'software engineering',
  $$Build full-stack software for AI development tools. Work on scalable systems, UI, APIs, infrastructure, and developer-facing features used by technical teams.$$, 
  array[
    $$Bachelor's degree or equivalent practical experience.$$, 
    $$2 years of experience with software development in one or more programming languages.$$, 
    $$Experience with full-stack development, APIs, UI, infrastructure, or developer tools.$$
  ],
  array['Java', 'Python', 'JavaScript', 'REST', 'System Design', 'Computer Science'],
  array[
    $$Education: Bachelor's degree or equivalent practical experience$$,
    $$Experience: 2+ years of software development experience$$,
    $$Major: Computer Science or related technical field is relevant$$,
    $$Focus: Full-stack engineering, AI developer tools, APIs, and scalable systems$$
  ],
  false,
  now() - interval '3 days',
  'https://careers.google.com/jobs/results/133412771625607878-software-engineer-iii/'
),
(
  'REAL_SEED',
  'real-google-software-engineer-iii-infrastructure',
  'Software Engineer III, Infrastructure',
  'Google',
  'United States',
  'infrastructure',
  $$Work on infrastructure systems supporting large-scale Google products. Build reliable distributed systems, improve performance, and solve problems in computing, storage, and networking.$$, 
  array[
    $$Bachelor's degree or equivalent practical experience.$$, 
    $$2+ years of software engineering experience.$$, 
    $$Experience with distributed systems, infrastructure, data storage, networking, or system design.$$
  ],
  array['Java', 'Python', 'Go', 'System Design', 'Distributed Systems', 'Computer Science'],
  array[
    $$Education: Bachelor's degree or equivalent practical experience$$,
    $$Experience: 2+ years of software engineering experience$$,
    $$Major: Computer Science or Engineering is relevant$$,
    $$Focus: Infrastructure, distributed systems, networking, and large-scale software$$
  ],
  false,
  now() - interval '4 days',
  'https://careers.google.com/jobs/results/126954875979211462-software-engineer-iii/'
),
(
  'REAL_SEED',
  'real-sofi-staff-software-engineer-loans-platform',
  'Staff Software Engineer, Loans Platform',
  'SoFi',
  'United States',
  'backend',
  $$Serve as a technical leader designing and implementing backend services for a next-generation lending platform. Own architecture, APIs, reliability, and large-scale platform decisions.$$, 
  array[
    $$Senior or staff-level backend engineering experience.$$, 
    $$Strong background in backend services, APIs, distributed systems, and platform architecture.$$, 
    $$Ability to lead technical design and mentor other engineers.$$
  ],
  array['Java', 'REST', 'System Design', 'Distributed Systems', 'Backend', 'Leadership'],
  array[
    $$Education: Computer Science, Engineering, or equivalent experience is relevant$$,
    $$Experience: Staff-level backend engineering experience$$,
    $$Major: Computer Science or Engineering is relevant$$,
    $$Focus: Backend services, APIs, lending platform architecture, and technical leadership$$
  ],
  false,
  now() - interval '4 days',
  'https://boards.greenhouse.io/sofi/jobs/7632139003'
),
(
  'REAL_SEED',
  'real-power-digital-ai-data-engineer',
  'AI Data Engineer',
  'Power Digital',
  'Remote - United States',
  'data engineering',
  $$Build data and AI systems for a growth marketing and data intelligence firm. Work across data pipelines, AI-powered analytics, and scalable data products.$$, 
  array[
    $$Experience with data engineering, analytics, AI systems, or marketing data platforms.$$, 
    $$Strong SQL, Python, data modeling, pipeline, or data platform experience.$$, 
    $$Ability to work cross-functionally with marketing, consulting, and data teams.$$
  ],
  array['Python', 'SQL', 'Data Engineering', 'AI', 'Data Analysis', 'Computer Science'],
  array[
    $$Education: Computer Science, Data Science, Information Systems, or related field is relevant$$,
    $$Experience: Data engineering or AI data systems experience$$,
    $$Major: Computer Science, Data Science, or Information Systems is relevant$$,
    $$Focus: Data pipelines, AI analytics, SQL, Python, and data intelligence$$
  ],
  true,
  now() - interval '5 days',
  'https://boards.greenhouse.io/powerdigitalmarketing/jobs/5133634007'
),
(
  'REAL_SEED',
  'real-goodway-global-data-engineer',
  'Global Data Engineer',
  'Goodway Group',
  'Remote',
  'data engineering',
  $$Work on data engineering for a remote-first media and marketing services company. Build data pipelines, support reporting, and help power data-driven digital media products.$$, 
  array[
    $$Experience with data engineering, ETL, analytics, or data platform work.$$, 
    $$SQL, Python, data modeling, warehouse, or pipeline experience preferred.$$, 
    $$Ability to work in a remote-first data-driven organization.$$
  ],
  array['Python', 'SQL', 'Data Engineering', 'Data Analysis', 'Remote', 'Computer Science'],
  array[
    $$Education: Computer Science, Data Science, Information Systems, or related field is relevant$$,
    $$Experience: Data engineering or analytics engineering experience$$,
    $$Major: Computer Science, Data Science, or Information Systems is relevant$$,
    $$Focus: Data pipelines, reporting, analytics, and digital media data systems$$
  ],
  true,
  now() - interval '5 days',
  'https://boards.greenhouse.io/goodwaygroup/jobs/5991794004'
),
(
  'REAL_SEED',
  'real-launch-potato-senior-data-engineer',
  'Senior Data Engineer',
  'Launch Potato',
  'Rosario, Argentina / Remote',
  'data engineering',
  $$Join a data-driven media and technology company building systems that connect consumers with brands. Work on data infrastructure, pipelines, analytics, and conversion systems.$$, 
  array[
    $$Senior-level data engineering experience.$$, 
    $$Strong SQL, Python, data pipeline, warehouse, or analytics engineering background.$$, 
    $$Experience supporting data-driven products, content, or marketing platforms.$$
  ],
  array['Python', 'SQL', 'Data Engineering', 'Data Analysis', 'Analytics', 'Computer Science'],
  array[
    $$Education: Computer Science, Data Science, or equivalent experience is relevant$$,
    $$Experience: Senior-level data engineering experience$$,
    $$Major: Computer Science, Data Science, or Information Systems is relevant$$,
    $$Focus: Data pipelines, analytics, warehouse systems, and conversion products$$
  ],
  true,
  now() - interval '6 days',
  'https://boards.greenhouse.io/launch2/jobs/5987311004'
),
(
  'REAL_SEED',
  'real-cascade-data-engineer',
  'Data Engineer',
  'Cascade Loans',
  'Remote, USA',
  'data engineering',
  $$Build and maintain data systems for lending and financial services. Work with Python, SQL, Docker, CI/CD, Postgres, Microsoft SQL, SSIS, and data workflow automation.$$, 
  array[
    $$Experience with Python and SQL.$$, 
    $$Experience with Docker, CI/CD, Jenkins, Postgres, Microsoft SQL, or SSIS.$$, 
    $$Data engineering, ETL, or backend data pipeline experience.$$
  ],
  array['Python', 'SQL', 'PostgreSQL', 'Docker', 'CI/CD', 'Data Engineering'],
  array[
    $$Education: Computer Science, Data Science, Information Systems, or equivalent experience is relevant$$,
    $$Experience: Data engineering or backend data pipeline experience$$,
    $$Major: Computer Science, Data Science, or Information Systems is relevant$$,
    $$Focus: Python, SQL, Docker, CI/CD, Postgres, Microsoft SQL, and SSIS$$
  ],
  true,
  now() - interval '6 days',
  'https://boards.greenhouse.io/cascadeloans/jobs/7669362003'
),
(
  'REAL_SEED',
  'real-material-security-staff-machine-learning-engineer',
  'Staff Machine Learning Engineer',
  'Material Security',
  'Remote-first / San Francisco, CA',
  'machine learning',
  $$Build machine learning systems for security products. Work on model development, production ML systems, risk detection, and collaboration across product and engineering teams.$$, 
  array[
    $$Staff-level machine learning engineering experience.$$, 
    $$Experience building and deploying ML systems in production.$$, 
    $$Strong Python, data, modeling, evaluation, and software engineering background.$$
  ],
  array['Python', 'Machine Learning', 'Security', 'Data Analysis', 'Computer Science'],
  array[
    $$Education: Computer Science, Machine Learning, Statistics, or equivalent experience is relevant$$,
    $$Experience: Staff-level machine learning engineering experience$$,
    $$Major: Computer Science, Data Science, Mathematics, or Statistics is relevant$$,
    $$Focus: Production ML, security detection, model evaluation, and software systems$$
  ],
  true,
  now() - interval '7 days',
  'https://jobs.ashbyhq.com/materialsecurity/576a136a-a7fd-4e7f-96c6-8b20a0d01ad4'
),
(
  'REAL_SEED',
  'real-reka-mts-machine-learning-engineer',
  'Member of Technical Staff: Machine Learning Engineer',
  'Reka',
  'Remote',
  'machine learning',
  $$Work on machine learning systems and model capabilities. Participate in applied ML research and engineering, and apply advances in machine learning to product and platform development.$$, 
  array[
    $$Strong machine learning engineering or research experience.$$, 
    $$Experience with Python, model training, evaluation, distributed systems, or applied AI.$$, 
    $$Ability to follow and apply advances in machine learning.$$
  ],
  array['Python', 'Machine Learning', 'AI', 'Research', 'Distributed Systems', 'Computer Science'],
  array[
    $$Education: Computer Science, Machine Learning, AI, Mathematics, or equivalent experience is relevant$$,
    $$Experience: Machine learning engineering or applied research experience$$,
    $$Major: Computer Science, AI, Mathematics, or Data Science is relevant$$,
    $$Focus: ML systems, model training, evaluation, and applied AI research$$
  ],
  true,
  now() - interval '7 days',
  'https://jobs.ashbyhq.com/reka/87ec3e1d-3083-4dc8-9167-89167dc683e1'
),
(
  'REAL_SEED',
  'real-thatgamecompany-senior-machine-learning-engineer',
  'Senior Machine Learning Engineer',
  'thatgamecompany',
  'Remote US & Canada',
  'machine learning',
  $$Build ML systems for interactive entertainment and product experiences. Work independently on production machine learning, data-driven features, and scalable systems.$$, 
  array[
    $$Senior-level machine learning engineering experience.$$, 
    $$Experience with Python, ML model development, production deployment, or data-driven product systems.$$, 
    $$Ability to work autonomously in a remote engineering environment.$$
  ],
  array['Python', 'Machine Learning', 'Data Analysis', 'AI', 'Computer Science'],
  array[
    $$Education: Computer Science, Machine Learning, Data Science, or equivalent experience is relevant$$,
    $$Experience: Senior-level machine learning engineering experience$$,
    $$Major: Computer Science, Data Science, Mathematics, or Statistics is relevant$$,
    $$Focus: Production ML, data-driven features, and scalable systems$$
  ],
  true,
  now() - interval '8 days',
  'https://jobs.ashbyhq.com/thatgamecompany/6eb64738-c5cf-43a7-852e-fac538ed5759'
),
(
  'REAL_SEED',
  'real-guidepoint-cnapp-cloud-security-engineer',
  'CNAPP Cloud Security Engineer',
  'GuidePoint Security',
  'Boston, MA / Remote Northeast Region',
  'cybersecurity',
  $$Advise and implement CNAPP cloud security solutions for customers. Work with CSPM, CWPP, IaC security, cloud security platforms, and enterprise security architecture.$$, 
  array[
    $$Cloud security engineering experience.$$, 
    $$Experience with CNAPP, CSPM, CWPP, IaC, cloud platforms, or security tooling.$$, 
    $$Ability to advise customers and deliver security solutions across environments.$$
  ],
  array['Cybersecurity', 'Cloud Security', 'AWS', 'Security', 'Infrastructure', 'Computer Science'],
  array[
    $$Education: Cybersecurity, Computer Science, Information Systems, or equivalent experience is relevant$$,
    $$Experience: Cloud security or CNAPP implementation experience$$,
    $$Major: Cybersecurity, Computer Science, or Information Systems is relevant$$,
    $$Focus: CNAPP, CSPM, CWPP, IaC security, and cloud security architecture$$
  ],
  true,
  now() - interval '8 days',
  'https://boards.greenhouse.io/guidepointsecurity/jobs/5987458004'
),
(
  'REAL_SEED',
  'real-guidepoint-network-security-engineer-zscaler',
  'Network Security Engineer (Zscaler)',
  'GuidePoint Security',
  'Remote - EST Preferred',
  'cybersecurity',
  $$Deliver network security engineering services with a focus on Zscaler and cloud security. Support customer security architecture, implementation, troubleshooting, and advisory work.$$, 
  array[
    $$Network security engineering experience.$$, 
    $$Experience with Zscaler, remote access, cloud security, or security architecture.$$, 
    $$Ability to work with customers on implementation and troubleshooting.$$
  ],
  array['Cybersecurity', 'Network Security', 'Cloud Security', 'Security', 'Infrastructure'],
  array[
    $$Education: Cybersecurity, Computer Science, Information Systems, or equivalent experience is relevant$$,
    $$Experience: Network security or Zscaler implementation experience$$,
    $$Major: Cybersecurity, Computer Science, or Information Systems is relevant$$,
    $$Focus: Network security, Zscaler, cloud access, and customer implementation$$
  ],
  true,
  now() - interval '9 days',
  'https://boards.greenhouse.io/guidepointsecurity/jobs/5835641004'
),
(
  'REAL_SEED',
  'real-applied-intuition-embedded-security-engineer',
  'Embedded Security Engineer',
  'Applied Intuition',
  'Sunnyvale, CA',
  'cybersecurity',
  $$Work on embedded security for autonomy and automotive systems. Contribute to security architecture, embedded systems protection, threat analysis, and secure software development.$$, 
  array[
    $$Security engineering experience in embedded systems, automotive, robotics, or software platforms.$$, 
    $$Experience with secure software, systems security, threat modeling, or embedded engineering.$$, 
    $$Strong engineering fundamentals and ability to work with safety-critical systems.$$
  ],
  array['Cybersecurity', 'Embedded Systems', 'C++', 'Security', 'Engineering', 'Computer Science'],
  array[
    $$Education: Computer Science, Cybersecurity, Engineering, or equivalent experience is relevant$$,
    $$Experience: Embedded security or systems security experience$$,
    $$Major: Computer Science, Cybersecurity, or Engineering is relevant$$,
    $$Focus: Embedded security, threat analysis, automotive systems, and secure software$$
  ],
  false,
  now() - interval '9 days',
  'https://boards.greenhouse.io/appliedintuition/jobs/4434973005'
),
(
  'REAL_SEED',
  'real-aledade-technical-product-manager-patient-outreach',
  'Technical Product Manager - Patient Outreach',
  'Aledade',
  'Remote, United States',
  'product',
  $$Lead technical product work for patient outreach products. Partner with engineering, data, operations, and healthcare stakeholders to define requirements and improve product workflows.$$, 
  array[
    $$Technical product management experience.$$, 
    $$Knowledge of SQL, ideally PostgreSQL.$$, 
    $$Experience translating business needs into product requirements and working with engineering teams.$$
  ],
  array['Product Management', 'SQL', 'PostgreSQL', 'Data Analysis', 'Business', 'Healthcare'],
  array[
    $$Education: Business, Computer Science, Information Systems, or equivalent experience is relevant$$,
    $$Experience: Technical product management experience$$,
    $$Major: Business, Computer Science, or Information Systems is relevant$$,
    $$Focus: SQL, product requirements, healthcare workflows, and cross-functional execution$$
  ],
  true,
  now() - interval '10 days',
  'https://jobs.lever.co/aledade/0b7d9db7-72a0-4c7f-af1f-1dab1d9d0973'
),
(
  'REAL_SEED',
  'real-pointclickcare-associate-product-manager-data-projects',
  'Associate Product Manager - Data Projects',
  'PointClickCare',
  'Remote, USA',
  'product',
  $$Support product management for data projects. Work with product, engineering, analytics, and stakeholders to define data requirements, coordinate delivery, and improve healthcare data products.$$, 
  array[
    $$Associate product management or data project experience.$$, 
    $$Experience with data products, analytics, stakeholder communication, or technical requirements.$$, 
    $$Business, Computer Science, Information Systems, Data Science, or related background is relevant.$$
  ],
  array['Product Management', 'Data Analysis', 'Business', 'SQL', 'Information Systems'],
  array[
    $$Education: Business, Computer Science, Information Systems, Data Science, or related field is relevant$$,
    $$Experience: Associate-level product or data project experience$$,
    $$Major: Business, Computer Science, Information Systems, or Data Science is relevant$$,
    $$Focus: Data projects, product requirements, analytics, and stakeholder coordination$$
  ],
  true,
  now() - interval '10 days',
  'https://jobs.lever.co/pointclickcare/116ecefc-4316-44ae-87ed-889bd206fca6'
);

-- Quick check:
-- select source, count(*) from public.jobs group by source order by source;
