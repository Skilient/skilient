/**
 * The demo world's students (docs/azure/preview-envs.md, "The demo world"): every person here is invented. The cast
 * is who the screenshots follow; the rest are drawn from the name lists, the same way on every run.
 */
export type Gender = "f" | "m";
export interface Person {
  key: string;
  fullName: string;
  username: string;
  gender: Gender;
  domain: string;
  department: string;
  year: number;
  bio: string;
  lookingFor: string[];
  /** A portrait, or the kind of picture students without one use. */
  face: boolean;
}

export const DOMAINS = {
  nutech: "nutech.edu.pk",
  nust: "nust.edu.pk",
  fast: "nu.edu.pk",
  comsats: "comsats.edu.pk",
  giki: "giki.edu.pk",
  lums: "lums.edu.pk",
  uet: "uet.edu.pk",
  air: "au.edu.pk",
  bahria: "bahria.edu.pk",
  ned: "neduet.edu.pk",
} as const;
export type Uni = keyof typeof DOMAINS;

type CastRow = [key: string, name: string, g: Gender, uni: Uni, dept: string, year: number, bio: string, looking?: string[]];
const CAST: CastRow[] = [
  ["hania", "Hania Tariq", "f", "nutech", "Computer Science", 2028, "Building Fasal Dost, crop disease alerts in Urdu for small farms. Full-stack, learning computer vision. General Secretary, NUTECH Computing Society.", ["teammates", "internship", "mentorship"]],
  ["daniyal", "Daniyal Ahmed", "m", "nutech", "Software Engineering", 2028, "Backend at Fasal Dost. Postgres, queues and anything that has to survive a bad connection.", ["project", "internship"]],
  ["zoya", "Zoya Rehman", "f", "nutech", "Software Engineering", 2027, "Interface designer who writes the front end too. I test with real users before I pick a colour.", ["project", "job"]],
  ["hamza", "Hamza Sheikh", "m", "nutech", "Artificial Intelligence", 2027, "Computer vision on small devices. Final-year project: leaf disease detection under 5 MB.", ["job", "mentorship"]],
  ["maham", "Maham Siddiqui", "f", "nutech", "Electrical Engineering", 2027, "Embedded systems and power electronics. Leading the Campus Energy Monitor.", ["teammates", "job"]],
  ["ibrahim", "Ibrahim Qureshi", "m", "nutech", "Computer Science", 2027, "President, NUTECH Computing Society. Distributed systems, and teaching people to read error messages.", ["job", "mentorship"]],
  ["areej", "Areej Fatima", "f", "nutech", "Civil Engineering", 2028, "Structures and low-cost housing. Working on a flood-resilient shelter prototype.", ["project", "teammates"]],
  ["usman", "Usman Ghani", "m", "nutech", "Mechanical Engineering", 2027, "Robotics Society president. CAD in the morning, soldering at night.", ["teammates", "job"]],
  ["sana", "Sana Mirza", "f", "nutech", "Data Science", 2028, "Statistics, public data and clear charts. Mapping air quality across Rawalpindi.", ["project", "internship"]],
  ["taimoor", "Taimoor Khan", "m", "nutech", "Cyber Security", 2027, "Capture-the-flag player and responsible disclosure advocate.", ["internship", "teammates"]],
  ["fizza", "Fizza Batool", "f", "nutech", "Computer Science", 2029, "Second-year. Contributing to open source one small pull request at a time.", ["mentorship", "project"]],
  ["shahzaib", "Shahzaib Akhtar", "m", "nutech", "Computer Science", 2028, "Mobile developer. Flutter, offline-first apps, and shipping before it is perfect.", ["project", "internship"]],
  ["laiba", "Laiba Noor", "f", "nust", "Biomedical Engineering", 2027, "Low-cost prosthetics and 3D printing. Founder, Haath.", ["teammates", "mentorship"]],
  ["rayyan", "Rayyan Malik", "m", "fast", "Computer Science", 2027, "Building tools for students who commute. Go, Kubernetes and a lot of buses.", ["teammates", "job"]],
  ["eman", "Eman Shahid", "f", "lums", "Economics", 2028, "Development economics and field surveys. Co-founder, Hunar Bazaar.", ["project", "mentorship"]],
  ["abdullah", "Abdullah Javed", "m", "giki", "Mechatronics Engineering", 2027, "Autonomous systems. Our drone finally lands where we tell it to.", ["teammates", "job"]],
  ["minahil", "Minahil Asif", "f", "comsats", "Software Engineering", 2028, "Accessibility first. Working on a sign-language learning app.", ["project", "internship"]],
  ["saad", "Saad Mehmood", "m", "uet", "Electrical Engineering", 2027, "Solar, storage and microgrids. Field work in South Punjab.", ["job", "project"]],
  ["hooria", "Hooria Aslam", "f", "ned", "Computer Engineering", 2028, "FPGA, signal processing and hardware you can hold.", ["internship", "teammates"]],
  ["zain", "Zain Raza", "m", "air", "Aerospace Engineering", 2027, "Wind tunnel regular. CFD and fixed-wing UAVs.", ["project", "job"]],
  ["amna", "Amna Yousaf", "f", "bahria", "Psychology", 2028, "Student wellbeing research. I run usability studies for technical teams.", ["project", "teammates"]],
  ["moiz", "Moiz Haider", "m", "nust", "Computer Science", 2028, "Compilers, systems programming and teaching assistants' favourite bug reports.", ["internship", "project"]],
  ["kinza", "Kinza Waheed", "f", "fast", "Data Science", 2027, "Urdu language processing. Collecting datasets the right way: with consent.", ["job", "project"]],
  ["arham", "Arham Siddiq", "m", "nutech", "Business Administration", 2028, "Finance and operations for student startups. I will ask about your unit costs.", ["teammates", "internship"]],
];

const FEMALE = "Ayesha Fatima Maryam Zainab Khadija Hira Iqra Mahnoor Noor Alina Aiman Anum Bisma Dua Esha Farah Hafsa Huma Javeria Kiran Komal Mishal Momina Nida Nimra Rabia Rida Rimsha Saba Sadia Samreen Sidra Sumbal Tooba Umme Wajiha Yumna Zara Zunaira Aleena".split(" ");
const MALE = "Ahmad Ali Bilal Hassan Hussain Omar Fahad Faisal Haris Hashir Huzaifa Junaid Kamran Khizar Mustafa Musa Nabeel Noman Osama Qasim Rehan Rizwan Salman Shayan Shoaib Sufyan Talha Umair Usama Waleed Waqas Yasir Yousuf Zubair Adeel Arslan Asad Awais Danish Ehtisham".split(" ");
const LAST = "Khan Ahmed Malik Butt Chaudhry Raza Iqbal Hussain Shah Mirza Baig Abbasi Awan Bhatti Cheema Dar Farooq Gondal Hashmi Janjua Kazmi Khattak Lodhi Mughal Naqvi Niazi Paracha Qazi Rana Rizvi Saleem Sethi Soomro Tareen Usmani Virk Warraich Yousafzai Zaidi Anwar".split(" ");
const DEPTS = ["Computer Science", "Software Engineering", "Artificial Intelligence", "Data Science", "Cyber Security", "Electrical Engineering", "Mechanical Engineering", "Civil Engineering", "Computer Engineering", "Business Administration", "Economics", "Biotechnology", "Mathematics", "Architecture"];
const BIOS = [
  "Working on my final-year project and documenting every step.",
  "Interested in applied research and open data.",
  "I like problems that start on a whiteboard and end in a lab.",
  "Learning in public. Currently: clean code and better commit messages.",
  "Looking for a serious team for a semester-long build.",
  "Research assistant this semester. Ask me about literature reviews.",
  "Hardware, firmware and the occasional burnt resistor.",
  "Turning coursework into things people can use.",
  "Focused on renewable energy and field testing.",
  "Competitive programmer moving into real systems.",
  "I write documentation other people actually read.",
  "Data analysis, dashboards and honest charts.",
  "Product-minded engineer. Users first, features second.",
  "Building a portfolio one finished project at a time.",
];
const LOOKING = [["teammates"], ["project"], ["internship"], ["teammates", "project"], ["internship", "project"], ["mentorship"], ["job"]];

/** A small seeded generator, so every run makes the same world. */
export function random(seed: number): () => number {
  let a = seed >>> 0;
  return () => {
    a = (a + 0x6d2b79f5) >>> 0;
    let t = Math.imul(a ^ (a >>> 15), 1 | a);
    t = (t + Math.imul(t ^ (t >>> 7), 61 | t)) ^ t;
    return ((t ^ (t >>> 14)) >>> 0) / 4294967296;
  };
}

const usernameOf = (name: string) => name.toLowerCase().replace(/[^a-z]+/g, "_").slice(0, 28);

/** The cast, then students drawn from the lists: about half at NUTECH, the rest across nine universities. */
export function students(total: number): Person[] {
  const next = random(20261230);
  const pick = <T>(xs: readonly T[]): T => xs[Math.floor(next() * xs.length)]!;
  const out: Person[] = CAST.map(([key, fullName, gender, uni, department, year, bio, lookingFor]) => ({
    key, fullName, username: usernameOf(fullName), gender, domain: DOMAINS[uni], department, year, bio, lookingFor: lookingFor ?? [], face: true,
  }));
  const names = new Set(out.map((p) => p.fullName));
  const others = (Object.keys(DOMAINS) as Uni[]).filter((u) => u !== "nutech");
  while (out.length < total) {
    const gender: Gender = next() < 0.46 ? "f" : "m";
    const fullName = `${pick(gender === "f" ? FEMALE : MALE)} ${pick(LAST)}`;
    if (names.has(fullName)) continue;
    names.add(fullName);
    const uni: Uni = next() < 0.5 ? "nutech" : pick(others);
    out.push({
      key: usernameOf(fullName), fullName, username: usernameOf(fullName), gender, domain: DOMAINS[uni],
      department: pick(DEPTS), year: 2027 + Math.floor(next() * 4), bio: pick(BIOS), lookingFor: pick(LOOKING), face: next() < 0.58,
    });
  }
  return out;
}
