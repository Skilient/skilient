import type { Uni } from "./people";

/** Societies and events of the demo world. Invented; `photo` names a slot in photos.json. */
export interface Society {
  key: string;
  name: string;
  category: "technology" | "business" | "debating" | "arts" | "sports" | "community" | "religious" | "other";
  uni: Uni;
  about: string;
  photo: string;
  /** The logo: a Phosphor-style glyph name and two colours (scripts/demo-logos.mjs). */
  mark: string;
  members: number;
}
const s = (key: string, name: string, category: Society["category"], uni: Uni, members: number, photo: string, about: string): Society => ({ key, name, category, uni, members, photo, about, mark: key });

export const SOCIETIES: Society[] = [
  s("computing", "NUTECH Computing Society", "technology", "nutech", 64, "coding-team", "We run weekly build nights, code reviews and the annual Build Week. Every member finishes at least one project with a team before the year ends."),
  s("robotics", "NUTECH Robotics Society", "technology", "nutech", 48, "robotics-lab", "Mechanical, electrical and software students building competition robots together. New members start on the line follower and finish on the arm."),
  s("ieee", "NUTECH Power and Electronics Circle", "technology", "nutech", 36, "circuit-lab", "Hands-on electronics: PCB design, power systems and measurement. Our lab hours are open to every department."),
  s("entrepreneurs", "NUTECH Entrepreneurship Society", "business", "nutech", 42, "startup-meeting", "From a problem statement to a first paying customer. We host founder clinics, pitch practice and a semester-long venture track."),
  s("debate", "NUTECH Debating Society", "debating", "nutech", 30, "public-speaking", "Parliamentary debate, policy research and public speaking. We train first-time speakers every Wednesday."),
  s("green", "NUTECH Green Campus Initiative", "community", "nutech", 39, "tree-planting", "Measuring and reducing the campus footprint: energy audits, waste sorting and native tree planting, with the data published each month."),
  s("women", "NUTECH Women in Engineering", "technology", "nutech", 44, "women-engineers", "Mentoring, technical workshops and lab visits for women across every engineering department. Everyone is welcome to attend and to help."),
  s("civil", "NUTECH Structures Forum", "technology", "nutech", 28, "civil-engineering", "Bridge models, site visits and low-cost housing design. We test everything we build until it fails, then write down why."),
  s("data", "NUTECH Data Science Circle", "technology", "nutech", 33, "data-analysis", "Paper readings, dataset clinics and a public dashboard every term. Bring a question; leave with a method."),
  s("media", "NUTECH Media and Design Club", "arts", "nutech", 26, "design-studio", "Photography, typography and product design for student projects. We make the posters, and we teach you to make them."),
  s("cyber", "NUTECH Cyber Security Club", "technology", "nutech", 31, "cyber-security", "Capture-the-flag training, secure coding reviews and responsible disclosure. Beginners' track every Monday."),
  s("volunteers", "NUTECH Community Service Society", "community", "nutech", 40, "volunteers", "Weekend teaching, digital literacy classes and relief logistics. Every hour is logged and verified."),
  s("nust-ai", "NUST Applied AI Group", "technology", "nust", 24, "machine-learning", "Reproducing papers and applying them to local problems in health, language and agriculture."),
  s("nust-bio", "NUST Biomedical Innovation Society", "technology", "nust", 18, "biomedical-lab", "Medical devices designed with clinicians, tested in the lab and documented in the open."),
  s("fast-dev", "FAST Developers Guild", "technology", "fast", 27, "laptop-code", "Open-source sprints, systems reading groups and interview preparation by students for students."),
  s("fast-nlp", "FAST Urdu Language Technology Lab", "technology", "fast", 16, "library-study", "Speech, text and datasets for Urdu and regional languages, collected with consent and released openly."),
  s("lums-social", "LUMS Social Enterprise Network", "business", "lums", 22, "business-students", "Student ventures that measure impact as carefully as revenue. Field visits every month."),
  s("lums-econ", "LUMS Economics Research Circle", "other", "lums", 15, "research-discussion", "Working-paper seminars, survey design and replication projects led by undergraduates."),
  s("giki-auto", "GIKI Autonomous Systems Team", "technology", "giki", 23, "drone", "Drones, rovers and the control software behind them. We compete, publish our designs and mentor new teams."),
  s("giki-motor", "GIKI Formula Student Workshop", "sports", "giki", 21, "car-workshop", "Designing, building and testing a student race car from a bare frame. Every weld is done by a student."),
  s("comsats-access", "COMSATS Accessible Technology Society", "community", "comsats", 17, "mobile-app", "Software and devices built with disabled students, not only for them."),
  s("comsats-iot", "COMSATS Internet of Things Lab", "technology", "comsats", 20, "electronics", "Sensors, low-power networks and dashboards for farms, hostels and hospitals."),
  s("uet-energy", "UET Renewable Energy Society", "technology", "uet", 25, "solar-panels", "Solar design, battery testing and rural electrification projects with field partners."),
  s("uet-build", "UET Construction Innovation Forum", "technology", "uet", 16, "construction-site", "New materials, site safety and digital models for the way we build."),
  s("ned-hw", "NED Hardware Hackers", "technology", "ned", 18, "microchip", "FPGA nights, oscilloscope clinics and an annual hardware showcase."),
  s("air-aero", "Air University Aeromodelling Club", "technology", "air", 19, "aircraft-model", "From balsa gliders to instrumented fixed-wing aircraft, designed and flown by students."),
  s("air-astro", "Air University Astronomy Society", "other", "air", 17, "telescope", "Observation nights, telescope building and public outreach with schools."),
  s("bahria-mind", "Bahria Student Wellbeing Society", "community", "bahria", 18, "group-discussion", "Peer support, research on student life and workshops on managing workload."),
  s("bahria-ocean", "Bahria Marine Sciences Circle", "other", "bahria", 13, "ocean-research", "Coastal surveys, water-quality sampling and student research on the Arabian Sea."),
  s("nust-math", "NUST Mathematics Circle", "other", "nust", 15, "mathematics", "Problem sessions, proof-writing workshops and an inter-university olympiad."),
];

export interface Event {
  society: string;
  title: string;
  type: "talk" | "workshop" | "hackathon" | "competition" | "other" | "social" | "volunteering";
  /** Days from now of the first session, and the hour it starts (Pakistan time). */
  day: number;
  hour: number;
  hours: number;
  place: string;
  seats: number;
  /** Fraction of seats taken. */
  filled: number;
  photo: string;
  text: string;
  all?: boolean;
  team?: [number, number];
}
const e = (society: string, type: Event["type"], title: string, day: number, hour: number, hours: number, place: string, seats: number, filled: number, photo: string, text: string, extra: Partial<Event> = {}): Event => ({ society, type, title, day, hour, hours, place, seats, filled, photo, text, ...extra });

export const EVENTS: Event[] = [
  e("computing", "hackathon", "Build Week 2027: 48 hours, one working product", 9, 9, 10, "Main Auditorium and Labs 1 to 4", 120, 0.72, "hackathon", "Form a team of two to four, choose one of six problem briefs from local clinics, farms and schools, and ship something a real user can try.\n\nMentors are on the floor throughout. Judging looks at one question: does it work for the person it was built for?", { all: true, team: [2, 4] }),
  e("computing", "workshop", "From idea to first commit: planning a semester project", 2, 15, 2, "Computer Lab 2", 45, 0.93, "whiteboard-planning", "Write a one-page brief, split it into weekly milestones and set up a repository your whole team can work in. Bring an idea, even a rough one."),
  e("computing", "talk", "What I learned shipping my final-year project", 5, 16, 2, "Seminar Hall B", 80, 0.61, "lecture-hall", "Four graduates walk through the decisions that saved their projects, and the ones that cost them a month. Questions are half the session."),
  e("robotics", "competition", "Line Follower Challenge: inter-department round", 6, 10, 6, "Mechatronics Workshop", 60, 0.8, "robot-competition", "Teams bring one robot under 25 cm. Three timed runs, best run counts. Designs and code are shared after the event so the next batch starts further ahead.", { team: [2, 5] }),
  e("robotics", "workshop", "Build a robotic arm in one weekend", 12, 10, 7, "Mechatronics Workshop", 30, 0.9, "robotic-arm", "Assemble, wire and program a four-axis arm. By the end you will have written the inverse kinematics yourself."),
  e("robotics", "workshop", "CAD for beginners: design a part that prints first time", 3, 14, 3, "Design Studio", 35, 0.74, "3d-printer", "Tolerances, orientation and supports, taught on a part you take home."),
  e("ieee", "workshop", "PCB design: from schematic to a board you can order", 4, 14, 4, "Electronics Lab", 28, 0.96, "circuit-board", "Lay out a sensor board, run the design checks and prepare the files for manufacture. We place one group order at the end."),
  e("ieee", "talk", "Inside a grid station: protection, switching and safety", 10, 11, 2, "Seminar Hall A", 70, 0.44, "power-lines", "A practising protection engineer explains how faults are found and cleared in milliseconds."),
  e("entrepreneurs", "competition", "Pitch Night: ten student ventures, five minutes each", 7, 17, 3, "Main Auditorium", 150, 0.66, "pitch-presentation", "Ten teams present a problem, a prototype and what they learned from their first users. Written feedback for every team.", { all: true }),
  e("entrepreneurs", "workshop", "Talk to users before you build", 1, 15, 2, "Innovation Centre", 40, 0.85, "user-interview", "Practise interviews that reveal what people do rather than what they say they would do. You will run three before you leave."),
  e("entrepreneurs", "talk", "Unit costs for engineers", 14, 16, 2, "Seminar Hall B", 60, 0.35, "finance-charts", "Price a product, find the cost that decides whether it survives, and defend your numbers."),
  e("debate", "competition", "NUTECH Parliamentary Debate Open", 16, 9, 8, "Block A, Rooms 101 to 112", 96, 0.58, "conference-speaker", "Four preliminary rounds and an open final on science, technology and public policy.", { all: true, team: [2, 2] }),
  e("debate", "workshop", "Present your research in five minutes", 2, 17, 2, "Seminar Hall A", 50, 0.7, "presentation", "Structure, slides and answering hard questions. Final-year students get priority feedback on their defence."),
  e("green", "volunteering", "Plant 500 native trees on the north campus", 8, 8, 4, "North Campus Gate", 110, 0.82, "planting-trees", "We plant, tag and map every sapling so its growth can be measured each term. Tools and water provided."),
  e("green", "workshop", "Campus energy audit: measure one building", 5, 10, 4, "Block C", 32, 0.78, "energy-meter", "Learn to log consumption, find the waste and write a recommendation the facilities team can act on."),
  e("women", "talk", "Careers in hardware: four engineers, four routes", 4, 14, 2, "Main Auditorium", 130, 0.69, "women-panel", "An honest conversation about first jobs, graduate study and changing direction, followed by small-group mentoring."),
  e("women", "workshop", "Introduction to embedded C", 11, 14, 3, "Electronics Lab", 30, 0.87, "microcontroller", "Registers, interrupts and a working sensor logger by the end of the afternoon. No previous hardware experience needed."),
  e("civil", "competition", "Bridge Load Test: 200 grams of spaghetti", 13, 10, 5, "Structures Lab", 64, 0.62, "bridge-model", "Design a span of 50 cm, submit your load prediction, then we test every bridge to failure.", { team: [2, 4] }),
  e("civil", "workshop", "Reading structural drawings on a live site", 6, 9, 4, "Site visit, meet at Gate 2", 25, 1, "construction-engineers", "Follow the drawings around a building under construction with the site engineer. Closed shoes and helmets required."),
  e("data", "workshop", "Clean one messy dataset together", 3, 16, 2, "Computer Lab 1", 40, 0.8, "data-workshop", "Real public air-quality data with every problem you will meet in practice. We publish the cleaned version at the end."),
  e("data", "talk", "How to read a paper in three passes", 9, 16, 1, "Seminar Hall A", 60, 0.52, "reading-research", "A method for deciding quickly what deserves a full read, with three papers to practise on."),
  e("media", "workshop", "Posters people read from three metres away", 5, 14, 2, "Design Studio", 30, 0.67, "graphic-design", "Hierarchy, type and contrast for conference and project posters. Bring your draft for a critique."),
  e("media", "other", "Student project photography day", 10, 10, 5, "Block B Atrium", 40, 0.55, "photography", "Bring your prototype. We photograph it properly for your portfolio, report or pitch."),
  e("cyber", "competition", "Capture the Flag: beginners' bracket", 7, 10, 8, "Computer Labs 3 and 4", 72, 0.86, "ctf", "Web, crypto and forensics challenges with hints that cost points, not pride.", { team: [2, 3] }),
  e("cyber", "workshop", "Secure your project before someone else checks it", 1, 14, 2, "Computer Lab 3", 36, 0.75, "security-code", "Walk through the ten mistakes we find most often in student projects, on your own code."),
  e("volunteers", "volunteering", "Weekend coding class for school students", 4, 9, 3, "Community School, I-12", 24, 0.92, "teaching-children", "Teach Scratch and basic Python to classes of fifteen. Lesson plans and training provided the day before."),
  e("volunteers", "volunteering", "Repair café: fix donated laptops for schools", 12, 11, 5, "Electronics Lab", 34, 0.5, "laptop-repair", "Diagnose, repair and reinstall forty donated machines. Every working laptop goes to a partner school."),
  e("nust-ai", "workshop", "Train a vision model on one laptop", 6, 14, 3, "SEECS Lab 5", 40, 0.88, "neural-network", "Transfer learning, sensible augmentation and knowing when to stop.", { all: true }),
  e("nust-ai", "talk", "Evaluating models honestly", 15, 16, 2, "SEECS Seminar Hall", 90, 0.4, "auditorium", "Leakage, baselines and what to report when the result is not what you hoped.", { all: true }),
  e("nust-bio", "hackathon", "MedTech Weekend: devices for district hospitals", 18, 9, 10, "Biomedical Workshop", 70, 0.6, "medical-device", "Clinicians bring five problems; teams bring prototypes by Sunday evening.", { all: true, team: [3, 5] }),
  e("fast-dev", "workshop", "Your first open-source pull request", 3, 15, 3, "Block D, Lab 6", 50, 0.84, "pair-programming", "Find an issue, reproduce it, fix it and respond to a review. Maintainers of three student projects will be in the room.", { all: true }),
  e("fast-dev", "competition", "Systems Sprint: make it ten times faster", 11, 10, 6, "Block D, Lab 6", 60, 0.57, "server-room", "The same slow service for every team. The best measured improvement with a readable diff wins.", { all: true, team: [2, 3] }),
  e("fast-nlp", "other", "Urdu speech recording day", 8, 10, 6, "Audio Lab", 80, 0.48, "microphone", "Contribute fifteen minutes of read speech to an open dataset. Consent forms and the licence are explained first."),
  e("lums-social", "competition", "Social Enterprise Case Challenge", 13, 10, 7, "SDSB Atrium", 80, 0.65, "team-discussion", "One real enterprise, one real decision and four hours to make a recommendation with numbers.", { all: true, team: [3, 4] }),
  e("lums-econ", "workshop", "Designing a survey people finish", 6, 15, 2, "Academic Block, Room 204", 35, 0.71, "survey", "Question order, sampling and pilots, using three real questionnaires."),
  e("giki-auto", "competition", "Autonomous Drone Trials", 20, 8, 9, "Sports Ground", 90, 0.7, "drone-flying", "Take off, find three markers and land inside a one-metre square with nobody touching the controls.", { all: true, team: [3, 6] }),
  e("giki-auto", "workshop", "PID control you can feel", 4, 15, 3, "Control Lab", 30, 0.93, "control-lab", "Tune a balancing rig by hand, then prove why it works."),
  e("giki-motor", "other", "Open Workshop: see the 2027 car on the bench", 9, 12, 4, "Automotive Workshop", 100, 0.43, "racing-car", "Meet the team, see the chassis and ask anything about the build."),
  e("comsats-access", "workshop", "Test your app with a screen reader", 5, 14, 2, "Software House, Lab 2", 40, 0.68, "phone-testing", "Bring a project, close your eyes and try to use it. Then fix the first three things.", { all: true }),
  e("comsats-iot", "workshop", "Low-power sensor networks for farms", 7, 13, 4, "IoT Lab", 32, 0.81, "smart-farming", "Set up a node, a gateway and a dashboard, then calculate how many months the battery lasts.", { all: true }),
  e("uet-energy", "workshop", "Size a rooftop solar system", 3, 11, 3, "Energy Lab", 45, 0.76, "solar-roof", "Loads, panels, storage and payback, worked through for a real school building."),
  e("uet-energy", "talk", "Lessons from ten village microgrids", 12, 15, 2, "Main Seminar Hall", 100, 0.5, "rural-energy", "What broke, what lasted and what the community would change.", { all: true }),
  e("uet-build", "talk", "Building with recycled aggregate", 10, 14, 2, "Civil Seminar Room", 60, 0.38, "concrete", "Test results from three years of student research, and where the material should not be used."),
  e("ned-hw", "hackathon", "Hardware Showcase and 24-hour build", 17, 10, 10, "Block 4, Hardware Lab", 66, 0.64, "hardware-project", "One microcontroller, one box of parts and one day.", { all: true, team: [2, 4] }),
  e("air-aero", "competition", "Glider Design Trials", 14, 9, 5, "Parade Ground", 58, 0.6, "aeromodelling", "Longest measured flight from a fixed launch rail. Design report counts for a third of the score.", { team: [2, 4] }),
  e("air-astro", "social", "Observation Night: Jupiter and its moons", 6, 19, 3, "Rooftop, Block 2", 75, 0.89, "night-sky", "Four telescopes, clear charts and a short introduction to recording what you see.", { all: true }),
  e("bahria-mind", "workshop", "Planning a heavy semester without burning out", 2, 14, 2, "Psychology Seminar Room", 45, 0.77, "study-planning", "Evidence-based planning, and a schedule you can keep.", { all: true }),
  e("bahria-ocean", "volunteering", "Coastal water sampling field day", 19, 7, 8, "Karachi coast, transport provided", 30, 0.83, "coast", "Collect, label and test samples from six points along the coast."),
  e("nust-math", "competition", "Inter-University Problem Olympiad", 21, 10, 4, "School of Natural Sciences", 100, 0.54, "blackboard", "Six problems, four hours, full solutions required.", { all: true }),
  e("computing", "talk", "Reading other people's code", 0, 16, 3, "Seminar Hall B", 70, 0.94, "code-screen", "Open three unfamiliar repositories and find your way around each in ten minutes. Runs as a live session."),
];

/** A society's open call for people: roles, one question, and how many days it stays open (30 at most). */
export interface Round {
  society: string;
  title: string;
  text: string;
  days: number;
  roles: [title: string, seats: number][];
  question: string;
}

export const ROUNDS: Round[] = [
  { society: "computing", title: "Build Week project mentors", days: 6, text: "Mentors sit with two teams each during Build Week, review their plan on the first evening and their code on the second.", roles: [["Web mentor", 4], ["Mobile mentor", 3], ["Embedded mentor", 2]], question: "Describe a project you finished and one thing you would now build differently." },
  { society: "robotics", title: "Competition robot team, spring season", days: 12, text: "We are forming the team that designs, builds and drives this season's arm. Expect two lab evenings a week until the final.", roles: [["Mechanical design", 3], ["Control software", 3], ["Power electronics", 2]], question: "What have you built that moves, and what broke first?" },
  { society: "women", title: "Workshop leads for first-year students", days: 9, text: "Plan and teach one hands-on session a month: soldering, version control or reading a data sheet. We train you first.", roles: [["Workshop lead", 5], ["Lab assistant", 6]], question: "Which skill would you teach in one hour, and how?" },
  { society: "data", title: "Public dashboard team", days: 15, text: "This term's dashboard tracks water quality across the twin cities. We need people to collect, clean and explain the data.", roles: [["Data engineering", 2], ["Analysis", 3], ["Visual design", 1]], question: "Link or describe an analysis you are proud of." },
  { society: "green", title: "Campus energy audit volunteers", days: 18, text: "Measure four buildings, find the largest losses and present a costed plan to the facilities office.", roles: [["Field measurement", 8], ["Report writing", 2]], question: "Why does this audit matter to you?" },
  { society: "entrepreneurs", title: "Founder clinic organisers", days: 21, text: "Run the fortnightly clinic where student teams bring one problem and leave with a next step.", roles: [["Programme lead", 1], ["Mentor relations", 2]], question: "Tell us about something you organised from start to finish." },
  { society: "fast-dev", title: "Open-source sprint maintainers", days: 10, text: "Maintainers pick the issues, review pull requests and help newcomers land their first contribution.", roles: [["Maintainer", 4]], question: "Which project would you like us to contribute to, and why?" },
  { society: "giki-auto", title: "Flight software team", days: 14, text: "Join the group writing navigation and telemetry for this year's survey drone.", roles: [["Navigation", 2], ["Telemetry", 2]], question: "What is your experience with C++ or ROS?" },
];
