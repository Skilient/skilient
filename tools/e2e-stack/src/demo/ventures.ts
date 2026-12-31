import type { Uni } from "./people";

/** Ventures, project ideas and chats of the demo world. Invented. */
export interface Venture {
  key: string;
  owner: string;
  uni: Uni;
  title: string;
  type: "project" | "startup";
  stage: "idea" | "prototype" | "launched" | "revenue";
  status: "recruiting" | "in_progress" | "completed";
  skills: string[];
  team: string[];
  /** More members drawn from the university. */
  extra: number;
  roles: [title: string, skills: string[], slots: number][];
  text: string;
  updates: [text: string, photo?: string][];
  followers: number;
  /** An invitation post for ventures that recruit. */
  invite?: string;
}
const v = (key: string, owner: string, uni: Uni, type: Venture["type"], stage: Venture["stage"], status: Venture["status"], title: string, skills: string[], extra: number, followers: number, text: string, more: Partial<Venture> = {}): Venture =>
  ({ key, owner, uni, type, stage, status, title, skills, extra, followers, text, team: [], roles: [], updates: [], ...more });

export const VENTURES: Venture[] = [
  v("fasal", "hania", "nutech", "startup", "prototype", "recruiting", "Fasal Dost", ["react-native", "nodejs", "postgresql", "python", "opencv"], 0, 86,
    "Crop disease alerts in Urdu, by voice, on phones that lose signal.\n\nA farmer photographs a leaf. The model runs on the phone, names the likely disease and reads out what to do today, with the cost of each option. When the phone finds signal, the photo joins a map that warns neighbouring farms.\n\nWe have 50 farmers in Chakwal, 1,400 labelled photos and a working prototype. We are preparing a 200-farmer trial for the spring wheat season.",
    { team: ["daniyal", "zoya", "hamza", "arham"], roles: [["Android developer", ["kotlin", "android"], 1], ["Field research lead", [], 1]],
      updates: [["50 farmers are using the prototype. Three asked us to add cotton, so we now have a waiting list and a problem we like.", "farmer-phone"], ["The model now runs offline in 340 ms on a Rs 18,000 phone. Advice is read aloud in Urdu, with Punjabi in testing.", "leaf-phone"], ["Second field visit complete: 18 interviews, 260 new photos and a much shorter home screen.", "field-visit"], ["We cut the first release to one crop and four diseases. Doing less, properly.", "wheat-field"]],
      invite: "Fasal Dost is looking for an Android developer and a field research lead.\n\nYou would join a team of five preparing a 200-farmer trial for the spring wheat season. The prototype works, 50 farmers use it, and the next version depends on people who care about the details." }),
  v("energy", "maham", "nutech", "project", "launched", "in_progress", "Campus Energy Monitor", ["c", "arduino", "python", "postgresql", "react"], 1, 61,
    "Live electricity use for every building on campus, down to the panel.\n\nClip-on sensors built for Rs 6,500 each send readings every ten seconds. A public dashboard shows where the energy goes, and a weekly report gives the facilities team three actions ranked by savings.\n\nThe first fix, one air handler on a bad schedule, cut a wing's consumption by 18%.",
    { team: ["hania", "sana", "saad"], roles: [["Firmware engineer", ["c", "cpp"], 1]],
      updates: [["Block C's air handler schedule is fixed: 18% less energy in that wing this week.", "energy-dashboard"], ["14 panels are live. Sampling is stable at ten seconds with less than 0.2% loss.", "electric-panel"], ["Calibration finished against the lab meter. Error is under 1.5% across the working range.", "energy-meter"]] }),
  v("haath", "laiba", "nust", "startup", "prototype", "recruiting", "Haath", ["cpp", "arduino", "python"], 3, 74,
    "A light, affordable prosthetic hand, designed with the people who wear it.\n\nParts cost under Rs 14,000. The shell is 3D printed to each person's measurements and can be repaired by a local technician. Three fittings are complete and every measurement is documented.",
    { team: ["maham", "amna"], roles: [["Firmware developer", ["cpp", "c"], 1], ["Test engineer", ["python"], 1]],
      updates: [["The third prototype weighs 310 grams, and our first user drank a glass of water with it today.", "prosthetic-hand"], ["New socket design printed and tested for eight hours of wear.", "3d-printing-lab"]],
      invite: "Haath is recruiting a firmware developer and a test engineer. Third prototype fitted, fourth on the bench. You will see your work used by a person, not a slide." }),
  v("safar", "rayyan", "fast", "startup", "launched", "in_progress", "Safar", ["go", "flutter", "postgresql", "redis"], 3, 68,
    "Live university bus tracking that begins with the driver.\n\nOne large button for drivers, one clear answer for students: where is my bus right now? Running on six routes with 312 daily riders.",
    { team: ["shahzaib"], updates: [["Live on six routes with 312 daily riders. Median arrival error is 1.8 minutes.", "bus-students"], ["Drivers asked for one button instead of three. They were right.", "map-phone"]] }),
  v("ishara", "minahil", "comsats", "project", "launched", "recruiting", "Ishara", ["flutter", "firebase", "python"], 3, 55,
    "Learn Pakistan Sign Language with deaf instructors.\n\n120 signs recorded and reviewed, short daily lessons, and practice sessions for families. Free for every school that asks.",
    { roles: [["Flutter developer", ["flutter", "dart"], 1], ["Content coordinator", [], 1]], updates: [["120 signs recorded and reviewed by two teachers.", "sign-language"]],
      invite: "Ishara needs a Flutter developer and a content coordinator. Our instructors are recording faster than we can publish, which is a wonderful problem to have." }),
  v("hunar", "eman", "lums", "startup", "revenue", "in_progress", "Hunar Bazaar", ["nextjs", "typescript", "postgresql"], 4, 49,
    "Fair online sales for artisans, with prices agreed in the workshop.\n\n38 artisans, 210 products and a public breakdown of where every rupee goes.", { updates: [["38 artisans have now sold online. Average order value is up 22% since we started showing the maker's story.", "artisan"]] }),
  v("shelter", "areej", "nutech", "project", "prototype", "recruiting", "Flood-Resilient Shelter", ["python", "matlab"], 3, 44,
    "A bamboo and lime shelter that two people can put up in three hours, and take down and reuse.\n\nThe first panel held 1.9 times its design load. Wet-condition testing is next.",
    { roles: [["Mechanical engineer", [], 1]], updates: [["The panel held 1.9 times its design load. It failed at the joint we predicted.", "structure-test"], ["Second frame assembled in 2 hours 40 minutes by two people.", "bamboo-structure"]],
      invite: "The Flood-Resilient Shelter team needs a mechanical engineer to design a folding joint. We have lab access, a tested panel and a clear next step." }),
  v("arm", "usman", "nutech", "project", "prototype", "in_progress", "Open Robotic Arm", ["cpp", "python", "opencv"], 4, 52,
    "A four-axis arm any lab can build for under Rs 45,000, with every file published.\n\nThe arm completes a full pick-and-place cycle within 4 mm. Vision is the next milestone.", { updates: [["First full pick-and-place cycle, within 4 mm of the target.", "robotic-arm-lab"]] }),
  v("air", "sana", "nutech", "project", "launched", "in_progress", "Rawalpindi Air Map", ["python", "pandas", "postgresql", "react"], 3, 47,
    "Street-level air quality from 14 low-cost sensors, with calibration notes and gaps shown.\n\nOpen data, updated hourly, used by two school projects and one household survey.", { team: ["fizza"], updates: [["Six months of readings are public, with every gap marked.", "air-quality-chart"]] }),
  v("microgrid", "saad", "uet", "startup", "launched", "in_progress", "Roshan Microgrids", ["python", "c", "postgresql"], 3, 58,
    "Small solar grids for village schools and clinics, maintained by the people who use them.\n\nOne school has completed a month without an outage. Three more sites are surveyed.", { updates: [["One full month without an outage at our first school.", "solar-village"]] }),
  v("seats", "shahzaib", "nutech", "project", "launched", "completed", "Library Seat Finder", ["flutter", "firebase"], 3, 38, "Reserve a library seat, get a reminder to release it, and find a quiet corner during exams.\n\n1,000 bookings in the first term. Handed over to the library team with documentation."),
  v("compiler", "moiz", "nust", "project", "launched", "in_progress", "Teaching Compiler", ["rust", "typescript"], 3, 41, "A small compiler that explains type errors in plain language, built for first-year programming courses."),
  v("speech", "kinza", "fast", "project", "launched", "in_progress", "Open Urdu Speech", ["python", "pytorch", "fastapi"], 3, 63, "40 hours of consented Urdu speech from 310 speakers, with transcripts, documentation and an open licence."),
  v("drone", "abdullah", "giki", "project", "prototype", "recruiting", "Precision Landing Drone", ["cpp", "python", "opencv"], 4, 46, "Autonomous landing inside a one-metre square in real wind, for medical deliveries to places without a runway.",
    { roles: [["Flight software tester", ["cpp", "python"], 2]], invite: "Two places are open on the Precision Landing Drone team. You will write tests first and flight code second. Bring patience and a hat." }),
  v("fpga", "hooria", "ned", "project", "prototype", "in_progress", "FPGA Hearing Aid", ["verilog", "vhdl", "matlab"], 2, 29, "Real-time noise reduction on affordable hardware, tuned for crowded classrooms."),
  v("uavwing", "zain", "air", "project", "prototype", "in_progress", "Survey Wing", ["matlab", "python", "c"], 3, 31, "A fixed-wing aircraft for mapping farmland. 42 minutes of flight on one battery."),
  v("ctf", "taimoor", "nutech", "project", "launched", "recruiting", "Secure Student Projects", ["python", "docker", "linting"], 2, 35, "A free security review for student projects: automated checks, a readable report and one hour with a reviewer.",
    { roles: [["Backend developer", ["python", "docker"], 1]], invite: "Secure Student Projects is looking for a backend developer. We have reviewed 26 projects this term and the waiting list is growing." }),
  v("timetable", "", "nutech", "project", "launched", "completed", "Clash-Free Timetables", ["python", "django", "postgresql"], 3, 33, "Resolves timetable clashes for 1,900 students in under four seconds. In use by two departments."),
  v("water", "", "nutech", "project", "prototype", "recruiting", "Hostel Water Watch", ["arduino", "python"], 2, 24, "Flow sensors that find leaks early. Two found and repaired in the first month.", { roles: [["Dashboard developer", ["react", "typescript"], 1]], invite: "Hostel Water Watch needs a dashboard developer. The sensors work, the leaks are real and the data is waiting for someone to make it readable." }),
  v("reminder", "", "nutech", "startup", "revenue", "in_progress", "Yaad Dehani", ["nodejs", "typescript", "mysql"], 2, 27, "Appointment reminders in Urdu for small clinics. Paying customers in Rawalpindi, with pricing per patient."),
  v("notes", "", "nutech", "project", "launched", "in_progress", "Offline Notes", ["react-native", "sqlite", "typescript"], 2, 22, "Notes that work without a connection and never lose a paragraph when two people edit."),
  v("ground", "", "nutech", "project", "idea", "recruiting", "Groundwater Dashboard", ["python", "plotly", "postgresql"], 2, 26, "Well levels, rainfall and land use on one map, for the people who decide where to drill.", { roles: [["GIS developer", ["python"], 1], ["Front-end developer", ["react"], 1]], invite: "We are building a groundwater dashboard with a geologist, a programmer and an economist. We need someone who knows maps and someone who can make them clear." }),
  v("quiet", "", "nutech", "project", "prototype", "recruiting", "Quiet Room Finder", ["react", "nodejs"], 2, 19, "Find an empty room for exam preparation in two taps, updated by the people already there.", { roles: [["Designer", ["css", "html"], 1]] }),
  v("queue", "", "nust", "project", "prototype", "recruiting", "Clinic Queue Display", ["vue", "nodejs", "sqlite"], 2, 23, "A queue display for busy clinics that keeps working through power cuts.", { roles: [["Full-stack developer", ["vue", "nodejs"], 1]] }),
  v("glove", "", "nust", "project", "prototype", "in_progress", "Tremor Glove", ["c", "python", "matplotlib"], 3, 28, "A wearable that measures tremor through the day, reviewed by two neurologists."),
  v("grader", "", "nust", "project", "launched", "in_progress", "Explain My Test", ["python", "docker", "pytest"], 2, 30, "An automatic grader that explains why a test failed instead of only saying that it did."),
  v("search", "", "fast", "project", "launched", "completed", "Senior Notes Search", ["elasticsearch", "python", "react"], 3, 34, "Search nine years of student notes in one second."),
  v("spell", "", "fast", "project", "launched", "in_progress", "Imla", ["python", "spacy", "fastapi"], 2, 32, "Urdu spelling suggestions that are right the first time 88% of the time."),
  v("greenhouse", "", "comsats", "project", "launched", "in_progress", "Greenhouse Controller", ["arduino", "python", "grafana"], 3, 21, "Holds greenhouse temperature within one degree using parts any market sells."),
  v("soil", "", "comsats", "startup", "prototype", "recruiting", "Mitti Sensors", ["c", "python", "influxdb"], 2, 37, "Soil moisture sensors that tell a farmer when to irrigate, and when to wait.", { roles: [["Embedded engineer", ["c", "arduino"], 1]] }),
  v("car", "", "giki", "project", "prototype", "in_progress", "Formula Student 2027", ["matlab", "cpp"], 5, 57, "A student-built race car, from bare frame to track day."),
  v("rover", "", "giki", "project", "prototype", "in_progress", "Gravel Rover", ["cpp", "python"], 3, 25, "A rover that plans for slip instead of pretending there is none."),
  v("tutor", "", "lums", "startup", "revenue", "in_progress", "Sabaq Match", ["nextjs", "typescript", "prisma"], 3, 40, "Matches school students with university tutors in about a day. 200 students so far."),
  v("inverter", "", "uet", "project", "prototype", "in_progress", "High-Efficiency Inverter", ["c", "matlab"], 2, 20, "96.1% efficiency at half load, with a published design and test method."),
  v("board", "", "ned", "project", "launched", "recruiting", "Karachi Dev Board", ["c", "rust"], 2, 27, "A clearly labelled development board for first hardware courses.", { roles: [["Documentation writer", [], 1]] }),
  v("coast", "", "bahria", "project", "prototype", "in_progress", "Coastal Water Record", ["python", "pandas"], 2, 18, "Monthly water-quality samples from six coastal points, published with methods."),
];

/** by, title, problem, skills, votes, teams started from it (venture keys), comments. */
export const IDEAS: { by: string; title: string; text: string; skills: string[]; votes: number; ventures?: string[]; comments: [string, string][] }[] = [
  { by: "eman", title: "A shared map of working lab equipment across universities", text: "Every campus has a machine that sits idle and a student who needs it. A shared, searchable list with booking contacts would let projects use what already exists. Start with 3D printers, oscilloscopes and wind tunnels.", skills: ["nextjs", "postgresql"], votes: 142, comments: [["usman", "We would list our printers on day one."], ["zain", "Wind tunnel time is the first thing every aero team asks for."], ["laiba", "Add training requirements for each machine. That is what stops most requests."]] },
  { by: "sana", title: "Early flood warnings by automated voice call", text: "River gauge data is public but arrives as tables. Turn it into a phone call in the local language for the villages downstream, with a clear action and a time. Needs work on thresholds, trust and false alarms.", skills: ["python", "fastapi", "postgresql"], votes: 128, comments: [["areej", "Our shelter team would like to work with whoever takes this."], ["kinza", "The speech part is realistic now. Regional voices need care."], ["saad", "False alarms matter most. People stop listening after two."]] },
  { by: "laiba", title: "Recycle failed 3D prints into new filament on campus", text: "Our lab throws away around four kilograms of plastic each month. A small extruder and a sorting process could return most of it. The hard part is consistent diameter.", skills: ["arduino", "c"], votes: 97, comments: [["usman", "Diameter control is a lovely control-systems project."], ["abdullah", "Our workshop can contribute PETG waste."]] },
  { by: "hania", title: "One clear page for every scholarship a student qualifies for", text: "Scholarship notices are spread over dozens of sites and expire quietly. Students enter their programme, year and district once, and see only what they can apply for, sorted by deadline.", skills: ["typescript", "nextjs", "postgresql"], votes: 118, comments: [["fizza", "I missed two deadlines this year because of exactly this."], ["arham", "Finding the source for each notice will be the real work. Worth it."]] },
  { by: "moiz", title: "A public library of final-year projects, with working code", text: "Most final-year projects disappear after the defence. A searchable library with code, report and a contact would let the next batch continue instead of starting again.", skills: ["python", "elasticsearch", "react"], votes: 109, ventures: ["search"], comments: [["ibrahim", "Please make 'what we would do next' a required field."], ["hamza", "I would have saved six weeks."]] },
  { by: "maham", title: "Detect failing ceiling fans before they burn out", text: "A motor's current changes shape weeks before it fails. A clip-on sensor could flag the ten worst fans in a building each month.", skills: ["c", "python", "scikit-learn"], votes: 74, comments: [["saad", "We have current traces from 60 homes you could start with."]] },
  { by: "minahil", title: "Captions for recorded lectures in Urdu and English", text: "Lectures switch language mid-sentence, and existing tools give up. Even a rough transcript that students can correct together would help deaf students and everyone revising.", skills: ["python", "pytorch", "react"], votes: 103, comments: [["kinza", "Mixed-language speech is our next dataset. Let us talk."], ["amna", "Happy to run the usability study."]] },
  { by: "saad", title: "Second life for laptop batteries in school lighting", text: "Many discarded laptop packs still hold 60 to 70% capacity. Test, sort and rebuild them into safe lighting packs for schools with long outages.", skills: ["c", "arduino"], votes: 88, comments: [["maham", "Safety testing has to come first. I can help write the procedure."]] },
  { by: "areej", title: "A pothole map that sorts itself by urgency", text: "Phones already feel every pothole. Combine motion data with a photo, estimate severity and give the city a ranked list rather than a thousand complaints.", skills: ["flutter", "python", "opencv"], votes: 81, comments: [["rayyan", "Our buses could collect this data every day."]] },
  { by: "daniyal", title: "A practice server for students learning operations", text: "A safe server that breaks in a new way every week, with a scoreboard for the clearest incident report rather than the fastest fix.", skills: ["docker", "shell", "nginx"], votes: 66, comments: [["ibrahim", "Scoring the report is the best part of this idea."]] },
  { by: "amna", title: "Study groups matched by working style, not only by course", text: "Groups fail because of schedules and habits, not ability. A short questionnaire and a trial session would make better matches.", skills: ["react", "nodejs"], votes: 59, comments: [["zoya", "I would design this tomorrow."]] },
  { by: "zain", title: "A shared wind-tunnel dataset for student aircraft", text: "Every team tests similar sections and nobody publishes. One format, one repository and a short quality check would save each new team a term.", skills: ["python", "matlab"], votes: 47, comments: [] },
  { by: "hooria", title: "A low-cost logic analyser for home practice", text: "Lab hours are the bottleneck in every digital design course. An eight-channel analyser under Rs 2,000 would let students debug at home.", skills: ["c", "vhdl"], votes: 53, comments: [["moiz", "I would write the decoder software for this."]] },
  { by: "taimoor", title: "A plain-language privacy checker for student apps", text: "Paste your data model and get a short list: what you collect, why, and what you should delete. Useful before any project meets real users.", skills: ["typescript", "nodejs"], votes: 62, comments: [["sana", "We would run our survey tools through this."]] },
  { by: "fizza", title: "Beginner-friendly issues collected from student projects", text: "Student repositories need help, and beginners need somewhere kind to start. Collect labelled issues in one place, with a named mentor on each.", skills: ["graphql", "react"], votes: 91, comments: [["ibrahim", "The society will provide ten mentors."], ["shahzaib", "Count our project in."]] },
  { by: "arham", title: "Shared bookkeeping for student ventures", text: "Most student ventures lose track of money before they lose customers. A simple shared ledger with three reports would be enough.", skills: ["laravel", "mysql"], votes: 44, comments: [] },
  { by: "kinza", title: "Reading practice for children that listens in Urdu", text: "A child reads aloud and the app follows along, marking difficult words for the teacher. Works offline on the school's existing tablets.", skills: ["flutter", "pytorch"], votes: 95, comments: [["minahil", "Teachers have asked us for this twice."]] },
  { by: "abdullah", title: "Open flight logs from student drone teams", text: "We all crash for the same reasons. A shared log format with a one-paragraph cause would make every team safer.", skills: ["python", "plotly"], votes: 38, comments: [] },
];

/** The main student's direct chats, newest last: "me" is her. Chats mix Roman Urdu and English. */
export const DMS: { with: string; ago: number; unread?: boolean; lines: ["me" | "them", string][] }[] = [
  { with: "daniyal", ago: 4, unread: true, lines: [
    ["them", "Sync queue ka fix push kar diya hai. Ab offline photos order mein upload hoti hain."], ["me", "Zabardast! Retry limit kya rakhi?"], ["them", "5 attempts, phir farmer ko simple message dikhata hai. Error code nahi."],
    ["me", "Perfect. Kal field test se pehle staging pe daal dein?"], ["them", "Already deployed. Tests bhi green hain."], ["me", "You are the best. Main trial wali list final kar rahi hoon, 200 farmers, 6 villages."], ["them", "Bhej dena, main capacity check kar leta hoon"], ["them", "Aur ek cheez: audio files compress kar dein to data cost half ho jayegi. Try karun?"]] },
  { with: "laiba", ago: 22, unread: true, lines: [
    ["them", "Hania, your interview guide was so useful. Humne same structure use kiya."], ["me", "I'm so glad! Kitne interviews hue?"], ["them", "Nine so far. Sab ne grip se zyada weight ki baat ki."], ["me", "Same yahan. Jo hum sochte hain important hai, woh usually second hota hai."], ["them", "Exactly. Would you review our summary before we send it to the clinic?"]] },
  { with: "zoya", ago: 48, lines: [
    ["them", "New home screen ready hai. Sirf teen buttons: photo, voice, history."], ["me", "Love it. Farmers ko text parhna hi nahi parega."], ["them", "Haan, icons pe test kiya 6 logon ke saath, 6/6 samajh gaye."], ["me", "Demo ke liye yehi final karte hain."], ["them", "Done. Build Week ke slides bhi isi style mein bana rahi hoon."]] },
  { with: "maham", ago: 95, lines: [["me", "Dashboard ka weekly report page ready hai. Top 3 actions upar, details neeche."], ["them", "Facilities team ko bohat pasand aaya! They want it for the hostels too."], ["me", "Data format same rahega?"], ["them", "Same format, bas building code naya. Main list bhej dungi."], ["me", "Great, phir sirf config change hai."]] },
  { with: "ibrahim", ago: 160, lines: [["them", "Build Week ke judges confirm ho gaye. 4 out of 5."], ["me", "Amazing. Problem briefs main aaj raat tak edit kar deti hoon."], ["them", "Dairy farm wala brief thora short kar dena, ek page se zyada koi nahi parhta."], ["me", "Agreed. One page, one user, one measurable outcome."]] },
  { with: "hamza", ago: 230, lines: [["them", "Rust class ka recall 0.89 ho gaya, new photos ke baad."], ["me", "Wow, pehle 0.74 tha na?"], ["them", "Yes. Data hi answer tha, model nahi."], ["me", "Isko report mein zaroor likhna. Judges ko yeh kahani pasand aayegi."]] },
  { with: "eman", ago: 400, lines: [["them", "Hi Hania! We start fieldwork in January. Could we borrow your consent form?"], ["me", "Of course, sending both versions, English and Urdu."], ["them", "Thank you! We will share our sampling plan in return."]] },
  { with: "arham", ago: 720, lines: [["them", "Cost per farmer Rs 41 a month aa raha hai. SMS sab se bara hissa hai."], ["me", "Agar voice notes app ke andar rakhein?"], ["them", "Phir Rs 23. That is a real business."], ["me", "Is number ko pitch ki first slide pe rakhte hain."]] },
  { with: "fizza", ago: 1500, lines: [["them", "Thank you for the review! Test add kar diya hai."], ["me", "Bohat achha kaam. Next issue thora mushkil dhoondte hain?"], ["them", "Yes please, I'm ready."]] },
];

export const GROUP_CHATS: { kind: "venture" | "society" | "event"; of: string; ago: number; lines: [string, string][] }[] = [
  { kind: "venture", of: "fasal", ago: 11, lines: [
    ["hania", "Team, trial plan: 200 farmers, 6 villages, start 18 January. Agenda pinned hai."], ["daniyal", "Backend ready. Load test 500 users pe kiya, p95 210 ms."], ["zoya", "Printed guide bhi bana di hai, ek page, sirf pictures."], ["hamza", "Model v7 kal freeze karta hoon. Uske baad sirf bug fixes."], ["arham", "Travel budget approve ho gaya. Do gaariyan, 3 weekends."], ["hania", "Superb. Kal 5 baje demo rehearsal, sab on time please."], ["zoya", "Main farmer ka role play karungi, mushkil sawal ready hain 😄"], ["hamza", "Phir to asli test yehi hai"]] },
  { kind: "society", of: "computing", ago: 35, lines: [
    ["ibrahim", "Build Week: 86 registrations in four days. Shukriya sab ka."], ["fizza", "Mentor list mein 11 log confirm hain."], ["hania", "Problem briefs final hain. Ek page each, contact person ke saath."], ["shahzaib", "Wi-Fi aur power ka plan IT se confirm ho gaya."], ["taimoor", "Security briefing 10 minutes ki rakh raha hoon, simple English mein."], ["ibrahim", "Perfect. Next meeting Thursday 4 baje, Lab 2."]] },
  { kind: "venture", of: "energy", ago: 130, lines: [["maham", "Block C savings confirmed: 18% this week."], ["sana", "Graph update kar diya, weather se adjust kar ke bhi 16% hai."], ["hania", "Yeh number report ke top pe jana chahiye."], ["saad", "Library ke liye bigger clamps chahiye honge, main order kar deta hoon."]] },
  { kind: "event", of: "Reading other people's code", ago: 65, lines: [["ibrahim", "Welcome everyone! Laptops charged rakhein, repo links yahan share honge."], ["fizza", "Kya beginners join kar sakte hain?"], ["ibrahim", "Absolutely. The first repository is only 300 lines."], ["shahzaib", "Looking forward to it. Laptop aur charger dono ready hain."]] },
];

/** What members log on a venture; the owner and a teammate confirm them. The main ventures have their own lists. */
export const WORK_LOG: Record<string, [kind: string, text: string, hours: number][]> = {
  fasal: [
    ["research", "Ran 18 farmer interviews in Chakwal and wrote the summary that changed our home screen.", 26],
    ["code", "Built the offline sync queue: ordered uploads, five retries and a plain message when it gives up.", 34],
    ["design", "Redesigned the home screen to three buttons and tested the icons with six farmers.", 18],
    ["code", "Reduced the leaf model from 92 MB to 4.8 MB and got it running offline in 340 ms.", 41],
    ["management", "Costed the 200-farmer trial: travel, data and support, at Rs 23 per farmer each month.", 12],
  ],
  energy: [
    ["code", "Wrote the sampling firmware for 14 panels, with less than 0.2% of readings lost.", 38],
    ["code", "Built the weekly report page that ranks the three best savings first.", 22],
    ["research", "Adjusted the Block C savings for weather, so the 18% figure stands up to questions.", 14],
    ["other", "Installed and labelled clamps on six panels with the facilities team.", 10],
  ],
  other: [
    ["code", "Built the first working version and the tests that protect it.", 24],
    ["research", "Tested with first users and wrote up what changed.", 12],
    ["design", "Designed the main screens and checked them with three users.", 15],
    ["docs", "Wrote the setup guide so a new member can run the project in ten minutes.", 8],
    ["management", "Planned the milestones and kept the weekly review running.", 9],
  ],
};
