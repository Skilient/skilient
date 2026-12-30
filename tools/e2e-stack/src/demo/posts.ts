/** Posts of the demo world: `by` is a cast key, a university, or "" for any NUTECH student. Invented. */
export interface Post {
  by: string;
  topic: Topic;
  body: string;
  photos?: string[];
  poll?: { options: string[]; split: number[] };
  global?: boolean;
  /** Hand-written replies: [cast key or "", text]. More are drawn from the topic's list. */
  replies?: [string, string][];
  /** How much discussion it draws, 0 to 3. */
  heat?: number;
}
export type Topic = "build" | "hardware" | "ai" | "research" | "startup" | "team" | "career" | "field";

const p = (by: string, topic: Topic, body: string, extra: Partial<Post> = {}): Post => ({ by, topic, body, ...extra });

export const POSTS: Post[] = [
  // --- The posts the screenshots open on ---------------------------------------------------------------------
  p("usman", "hardware", "First full pick-and-place cycle, no human help.\n\nThe arm found the block, lifted it and put it down within 4 mm of the target. It took 11 failed gripper designs, and the one that worked is the simplest of them all.\n\nThank you to everyone who stayed until the lab closed this week.", { photos: ["robotic-arm-lab"], global: true, heat: 3, replies: [["maham", "The current-sensing trick for grip force made such a difference. Please write that up."], ["abdullah", "4 mm is excellent for printed parts. Are you closing the loop on vision or only on the encoders?"], ["usman", "Encoders only for now. Vision is the next milestone."]] }),
  p("hamza", "ai", "Our leaf disease model now runs on a Rs 18,000 phone in 340 ms, with no internet.\n\nThree months ago it was 92 MB and needed a server. What got us here: a smaller backbone, quantisation, and 1,400 photos we took ourselves in Chakwal because the public dataset had almost no wheat rust in real light.\n\nNext: testing with 20 farmers in January.", { photos: ["leaf-phone", "wheat-field"], global: true, heat: 3, replies: [["hania", "The offline part is what made the farmers take it seriously. The first question in every interview was about signal."], ["kinza", "How did you label the 1,400 photos? Did an agronomist check a sample?"], ["hamza", "Two agronomy students labelled everything, and a plant pathologist reviewed 200 at random. Agreement was 91%."], ["moiz", "Would love to read about the quantisation step. Did accuracy drop on the rare classes?"]] }),
  p("laiba", "hardware", "Haath's third prototype hand was fitted this morning.\n\nIt weighs 310 grams, costs under Rs 14,000 in parts and closes with a shoulder movement. Our first user picked up a glass of water on the second try.\n\nWe are looking for one firmware developer and one person who enjoys testing things until they break.", { photos: ["prosthetic-hand", "3d-printing-lab"], global: true, heat: 3, replies: [["maham", "I can help with the firmware review. What are you running on?"], ["laiba", "An STM32 with two EMG channels. Sending you the repository now."], ["amna", "Happy to help design the user testing sessions so the feedback is comparable between fittings."]] }),
  p("ibrahim", "team", "Build Week 2027 registration is open.\n\n48 hours. Six problem briefs written by a clinic, two schools, a dairy farm, a bus operator and a library. One rule: somebody outside your team must be able to use what you made.\n\nNo team yet? Reply with one skill you bring and one you want to learn.", { photos: ["hackathon"], global: true, heat: 3, replies: [["fizza", "I bring: Python and patience. I want to learn: how to deploy something properly."], ["shahzaib", "I bring: Flutter. I want to learn: backend. Fizza, shall we talk?"], ["areej", "Can civil engineers join? I bring structural analysis and a car."], ["ibrahim", "Yes. The dairy farm brief needs exactly that."]] }),
  p("sana", "research", "Six months, 14 low-cost sensors, one map.\n\nOur air-quality readings across Rawalpindi are now public, with the calibration notes and every gap in the data marked. Morning traffic near schools is the clearest pattern we found.\n\nUse it, check it, and tell us where we are wrong.", { photos: ["air-quality-chart", "city-traffic"], global: true, heat: 3, replies: [["eman", "The gap markers are the best part. Could we use this in our household survey paper?"], ["sana", "Please do. The licence is in the readme, and I would love to see the draft."], ["saad", "Did humidity affect the low-cost sensors in August? Ours drifted badly."]] }),
  p("maham", "hardware", "The Campus Energy Monitor found its first real saving.\n\nOne air handler in Block C was running all night, every night. Facilities changed the schedule on Monday and consumption in that wing fell by 18% this week.\n\nSix buildings to go.", { photos: ["energy-dashboard", "electric-panel"], heat: 3, replies: [["hania", "The hourly chart made it impossible to argue with. Proud of this team."], ["saad", "Excellent. What are you using for current measurement?"], ["maham", "Split-core clamps and an ESP32 per panel. About Rs 6,500 each."]] }),
  p("rayyan", "startup", "Safar went live for 312 student commuters today.\n\nIt answers one question: where is my bus right now? We built it with four drivers, one very patient transport officer and a spreadsheet that we have finally retired.\n\nLesson: the drivers' app mattered more than the students' app.", { photos: ["bus-students", "map-phone"], global: true, heat: 3, replies: [["hania", "Designing for the drivers first is such a good insight. How did you handle phones going to sleep?"], ["rayyan", "A foreground service and a large button. The button did more than the service."], ["zoya", "Can we interview you for our user research session?"]] }),
  p("areej", "field", "Our flood shelter panel held 1.9 times its design load before cracking.\n\nBamboo frame, lime plaster, no welding on site. Two people can put it up in under three hours. The failure was at the joint we predicted, which might be the best news of the day.", { photos: ["structure-test", "bamboo-structure"], global: true, heat: 2, replies: [["usman", "Predicting the failure point is the real result. Well done."], ["saad", "Have you tested it wet? That is the case that matters in the field."], ["areej", "Next week, after 72 hours of soaking."]] }),
  p("hania", "startup", "Fasal Dost has its first 50 farmers.\n\nWe spent two weekends in Chakwal and changed almost everything: voice before text, photos before menus, and advice a farmer can act on the same day.\n\nThank you to Daniyal, Zoya and Hamza for the long drives, and to the families who let us sit in their fields and ask questions.", { photos: ["farmer-phone", "field-visit"], global: true, heat: 3, replies: [["daniyal", "The sync queue survived a full day with no signal. I am still smiling."], ["arham", "Now let us find out what it costs to serve farmer number 51."], ["eman", "Would you share your interview guide? Our team is starting fieldwork next month."], ["zoya", "Voice before text should be on a poster in the lab."]] }),
  p("abdullah", "hardware", "Precision landing: 9 out of 10 inside the one-metre square, in a 15 km/h wind.\n\nThe tenth is in the tree behind the sports ground. We have photos, and a new respect for barometers.", { photos: ["drone-field"], global: true, heat: 2, replies: [["zain", "We have the same tree. What are you fusing with the barometer?"], ["abdullah", "Optical flow and a small lidar below three metres."]] }),

  // --- Finished work ------------------------------------------------------------------------------------------
  p("daniyal", "build", "Replaced four hours of manual attendance entry with a small service and 212 lines of SQL. The department office tested it for two weeks before trusting it, which is exactly how it should be.", { photos: ["code-laptop"], heat: 1 }),
  p("zoya", "build", "Finished the design system for our venture: 24 components, documented, with a contrast check on every colour. New screens now take an afternoon instead of a week.", { photos: ["ui-design"], heat: 2 }),
  p("shahzaib", "build", "Our library seat finder passed 1,000 bookings. The feature students use most is the one we almost cut: a reminder to release your seat if you leave early.", { photos: ["library"], heat: 2 }),
  p("fizza", "build", "My first open-source pull request was merged today. It fixes one confusing error message. It took three rounds of review, and I learned more from those comments than from a month of tutorials.", { photos: ["pull-request"], heat: 3, replies: [["ibrahim", "Error messages are the most-read documentation in any project. Congratulations."], ["moiz", "The first of many. Which project?"]] }),
  p("minahil", "build", "Ishara now teaches 120 signs, each recorded by a deaf instructor and reviewed by two teachers. The next release adds practice sessions for families.", { photos: ["sign-language", "tablet-learning"], global: true, heat: 2 }),
  p("kinza", "ai", "We released 40 hours of consented Urdu speech from 310 speakers, with transcripts and a clear licence. If you are building voice tools for Urdu, you no longer have to start from zero.", { photos: ["audio-recording"], global: true, heat: 3, replies: [["hania", "This is going straight into our voice advice feature. Thank you!"], ["minahil", "Do you have regional accent labels?"], ["kinza", "Yes, self-reported district for 87% of the speakers."]] }),
  p("saad", "field", "A village school near Layyah ran its fans and lights on our microgrid for a full month without one outage.\n\nTotal faults: one loose connector, fixed by a tenth-grade student we trained in October.", { photos: ["solar-village", "school-classroom"], global: true, heat: 3 }),
  p("hooria", "hardware", "Our FPGA audio filter meets timing at 100 MHz. Six weeks of simulation, one evening on real hardware, and the bug was a reset signal.", { photos: ["fpga-board"], global: true, heat: 1 }),
  p("zain", "research", "Wind tunnel results agree with our simulation to within 6%. The report explains the other 6%, because that is where the engineering is.", { photos: ["wind-tunnel"], global: true, heat: 1 }),
  p("moiz", "build", "Our teaching compiler now explains type errors in plain language with a suggested fix. First-year students solved lab three in half the time.", { photos: ["code-dark"], global: true, heat: 2 }),
  p("eman", "field", "Hunar Bazaar's first 38 artisans have sold online without a middleman. We visited each workshop, photographed the work and agreed prices together.", { photos: ["artisan", "handicraft"], global: true, heat: 2 }),
  p("taimoor", "build", "We reported a serious flaw in a student portal, gave the team 60 days and helped them fix it. It is closed now. Responsible disclosure is slower than posting a screenshot, and it is worth it.", { photos: ["security-screen"], heat: 2 }),
  p("arham", "startup", "Built a one-page cost model for four student ventures this week. In three of them the biggest cost was one nobody had written down: support time.", { photos: ["spreadsheet"], heat: 1 }),
  p("amna", "research", "Data collection for our study on study habits is complete: 420 students, five departments, two semesters. Analysis starts Monday, and the pre-registered plan is public.", { photos: ["research-notes"], global: true, heat: 1 }),

  // --- Looking for people, asking good questions --------------------------------------------------------------
  p("maham", "team", "The Campus Energy Monitor needs one more person who enjoys firmware. You will own the sampling code on 14 live panels. We meet twice a week and review each other's work.", { photos: ["circuit-hands"], heat: 2 }),
  p("sana", "research", "How do you decide a sensor reading is wrong rather than surprising? I am writing our outlier rules this week and would like to see how others have justified theirs.", { heat: 2 }),
  p("daniyal", "build", "Question for people running services on small budgets: what do you actually monitor? We track queue length, failed syncs and one daily end-to-end check. What are we missing?", { heat: 2 }),
  p("areej", "team", "Looking for a mechanical engineer to help us design a folding joint for our flood shelter. Budget is small, the lab access is good and the problem matters.", { photos: ["workshop-tools"], heat: 1 }),
  p("usman", "career", "Our alumni mentor reviewed twelve robotics portfolios today. The strongest ones showed a failure, the measurement that explained it and the redesign. Finished photos came last.", { photos: ["mentor-students"], heat: 2 }),
  p("ibrahim", "build", "Code review night, week nine. Eleven projects, two rules: read before you comment, and ask before you suggest. Next one is Thursday in Lab 2.", { photos: ["students-laptops"], heat: 1 }),
  p("taimoor", "team", "Our capture-the-flag team has one open place for the national round. We want someone stubborn about cryptography. Practice is on Mondays and Wednesdays.", { photos: ["ctf-team"], heat: 1 }),
  p("hamza", "research", "Reading group this Friday: a paper on training with very few labelled images. It is short, honest about its limits and directly useful for final-year projects.", { photos: ["paper-reading"], heat: 1 }),

  // --- Around the campuses ------------------------------------------------------------------------------------
  ...([
    ["", "build", "Milestone two of our final-year project is signed off: the API is stable, documented and covered by tests. Next, the part users actually see.", "team-celebration"],
    ["", "hardware", "Our line follower completed the full track in 19.4 seconds. Last week it could not find the first corner. The difference was a better sensor mount, not better code.", "line-robot"],
    ["", "research", "Spent the day in the materials lab testing twelve concrete samples with recycled glass. Four beat the control. We are repeating all twelve before we believe it.", "materials-lab"],
    ["", "field", "Our team measured water flow at six points in the hostel blocks. Two leaks found, reported and repaired within the week.", "water-pipes"],
    ["", "ai", "Trained our first model that beats the simple baseline. It took five attempts to beat an average, which taught us to always start with the average.", "data-screen"],
    ["", "startup", "We interviewed 25 shopkeepers about credit records before writing any code. Not one asked for an app. All of them asked for fewer notebooks. That changed our whole plan.", "shopkeeper"],
    ["", "team", "Two software students and one electrical student looking for a designer. We are building a quiet-room finder for exam season and want it live before midterms.", "study-group"],
    ["", "career", "Three mock interviews, three kinds of feedback, one pattern: I explain what I built and forget to say why. Working on it this week.", "interview"],
    ["", "build", "Our timetable generator now resolves clashes for 1,900 students in under four seconds. The first version took nine minutes and one restart.", "programming"],
    ["", "hardware", "Soldered our first four-layer board and it powered on. I have never been so happy to see one green light.", "soldering"],
    ["", "research", "Submitted our first conference paper: 14 drafts, two supervisors, one very patient co-author. Whatever the decision, we know how to do this now.", "writing-laptop"],
    ["", "field", "Taught our first digital literacy class to 22 parents at the community school. The most requested lesson was how to recognise a scam message.", "adult-learning"],
    ["", "ai", "Our chatbot answers 60 questions about course registration, and says clearly when it does not know. The second part was harder.", "chat-screen"],
    ["", "build", "Refactored a module I wrote in first year. Kept the tests, deleted 400 lines and apologised to my past teammates.", "coding-desk"],
    ["", "startup", "First paying customer: a dental clinic that wanted appointment reminders in Urdu. Rs 3,000 a month, and a list of eleven improvements we would never have guessed.", "clinic"],
    ["", "hardware", "Our weather station has run for 90 days on one battery and a small panel. The secret is sleeping: awake for four seconds in every ten minutes.", "weather-station"],
    ["", "team", "Our capstone team wrote down how we make decisions before we wrote any code. Two months in, it has saved us at least three arguments.", "team-meeting"],
    ["", "research", "Our literature review covered 63 papers. A shared table with one row per paper and one honest sentence about each made it possible.", "books-desk"],
    ["", "career", "I start my internship in embedded testing on Monday. What helped most was a lab notebook I could open and talk through.", "office-intern"],
    ["", "field", "Tagged 120 trees on the north campus with species, height and coordinates. The map is public, and anyone can add a measurement.", "campus-trees"],
    ["", "build", "Moved our project from one enormous file to four small modules with clear names. The review took ten minutes instead of an hour.", "developer-screen"],
    ["", "ai", "We compared three ways of handling missing values on the same dataset. The simplest won twice. Notebook and results are shared in the comments.", "analytics"],
    ["", "hardware", "Our student-built oscilloscope probe is within 2% of the lab reference up to 10 MHz. Bill of materials: Rs 1,150.", "oscilloscope"],
    ["", "startup", "Changed our pricing after five clinics told us the same thing: they do not want a subscription, they want to pay per patient. We listened.", "business-meeting"],
    ["", "research", "Presented our traffic-count method to the city planning department today. They asked for the data format before they asked for the conclusions.", "city-planning"],
    ["", "team", "A geologist, a programmer and an economist walk into a lab. We are building a groundwater dashboard and need someone who knows maps.", "collaboration"],
    ["", "build", "Shipped offline mode for our notes app. Conflicts are shown side by side, so nobody loses a paragraph in silence.", "phone-app"],
    ["", "career", "Finished a 30-day challenge: one small, documented project every day. Day 17 is the one I will keep working on.", "laptop-evening"],
    ["", "field", "Visited a textile unit in Faisalabad to see how they track faults. Paper, pencil and extraordinary eyesight. We think we can help with the paper.", "textile-factory"],
    ["", "hardware", "Our battery management board balanced twelve cells for the first time without anyone holding their breath.", "battery"],
    ["nust", "research", "Our tremor-measurement glove was reviewed by two neurologists this week. Their first request was a longer strap. Their second was more data.", "wearable"],
    ["nust", "ai", "Reproduced a 2025 paper on low-light image enhancement and found the setting they did not mention. The authors confirmed it and updated their repository.", "ai-research"],
    ["nust", "build", "Our operating-systems lab now has an automatic grader that explains why a test failed. 180 submissions in the first week.", "computer-lab"],
    ["nust", "team", "Biomedical and software students: we need one developer for a clinic queue display that works during power cuts.", "hospital-corridor"],
    ["fast", "build", "Our course-review search indexes nine years of student notes. Finding last year's explanation of pointers now takes one second.", "search-laptop"],
    ["fast", "ai", "Our Urdu spelling checker suggests the right word first 88% of the time, up from 71% in October. The gain came from better data, not a bigger model.", "urdu-books"],
    ["fast", "startup", "We closed our food-delivery project today, after 14 weeks. The report on why it failed is the best thing we wrote this year, and it is public.", "team-discussion-2"],
    ["fast", "career", "Our interview preparation circle has met every Tuesday for a year. Fourteen members, fourteen offers or internships, one very worn whiteboard.", "whiteboard-group"],
    ["comsats", "hardware", "Our greenhouse controller kept the temperature within one degree for 21 days. The tomatoes have not commented, but they look pleased.", "greenhouse"],
    ["comsats", "build", "Our library app now works fully with a screen reader. Our tester, a final-year student who is blind, found nine problems we could not see.", "accessibility"],
    ["comsats", "field", "Installed eleven soil sensors with a farmer near Sahiwal. He now irrigates every fifth day instead of every third.", "irrigation"],
    ["giki", "hardware", "The 2027 car's frame is welded, measured and square to within a millimetre. Suspension is next.", "car-frame"],
    ["giki", "research", "Our rover's path planner handles loose gravel at last. We taught it to expect slip instead of pretending there is none.", "rover"],
    ["giki", "team", "The Autonomous Systems Team is opening two software places. You will write tests before you write flight code. That is a promise.", "drone-team"],
    ["lums", "startup", "Our tutoring marketplace matched its 200th student today. Average time from request to first lesson: 26 hours.", "tutoring"],
    ["lums", "research", "Replicated a well-known field experiment with Pakistani data. The effect is there, and it is about half as large. Working paper next month.", "economics-data"],
    ["lums", "field", "Six days, four villages, 240 household interviews. Our enumerators were first-year students, and they were outstanding.", "village-survey"],
    ["uet", "hardware", "Our inverter reached 96.1% efficiency at half load. The heat sink is now smaller than the logo we planned to print on it.", "power-electronics"],
    ["uet", "field", "Surveyed forty rooftops around campus for solar potential. Seventeen are ready today with no structural work.", "rooftop-solar"],
    ["uet", "research", "Published our dataset of load profiles from 60 homes, anonymised and documented. If you study demand, please use it.", "smart-meter"],
    ["ned", "hardware", "Our student-designed development board is in its second revision. Fewer wires, clearer labels and a reset button people can find.", "dev-board"],
    ["ned", "build", "Wrote a simulator for our logic-design course so students can practise without waiting for lab time. 300 circuits built in the first fortnight.", "logic-circuit"],
    ["air", "hardware", "Our fixed-wing aircraft flew 42 minutes on one battery. We planned for 35.", "uav"],
    ["air", "research", "Photographed Jupiter's four largest moons with a telescope we built from a kit and a lot of sandpaper.", "stars"],
    ["bahria", "research", "Our survey tool for student wellbeing passed ethics review. It is short and anonymous, and it explains exactly what we do with every answer.", "campus-students"],
    ["bahria", "field", "Water samples from six coastal points are labelled and in cold storage. Laboratory work starts tomorrow at eight.", "water-sampling"],
  ] as [string, Topic, string, string][]).map(([by, topic, body, photo], i) => p(by, topic, body, { photos: [photo], global: by !== "" || i % 3 === 0, heat: i % 4 === 0 ? 2 : 1 })),

  // --- Short ones without a photo -----------------------------------------------------------------------------
  ...([
    ["", "build", "If your project needs a paragraph of setup instructions, write a script. If the script needs a paragraph, simplify the project."],
    ["", "research", "A supervisor told me today: a negative result with a clear method is a contribution. Rewriting my abstract with that in mind."],
    ["", "team", "Anyone else working on scheduling or timetabling? I would like to compare approaches before I commit to one."],
    ["", "career", "What is one question an interviewer asked you about a project that you were not ready for? Collecting them for our practice circle."],
    ["", "ai", "Reminder from a week of debugging: check that your training and test images do not come from the same video."],
    ["", "startup", "We cancelled a feature today because nobody could name a user who had asked for it. Best meeting of the month."],
    ["", "hardware", "Label your wires. That is the post."],
    ["", "build", "Our team's definition of done: merged, deployed, and explained to someone outside the team."],
    ["nust", "research", "Looking for examples of student papers with open data and open code. I will compile the list and share it here."],
    ["fast", "build", "Which database course project taught you the most, and why? Planning next semester's with the teaching assistants."],
    ["giki", "hardware", "Has anyone characterised cheap load cells over a full week? Ours drift overnight, and I would like to compare curves."],
    ["uet", "field", "If your project involves a site visit, bring printed forms. Phones die, paper does not."],
    ["lums", "startup", "The most useful sentence in our user interviews has been: tell me about the last time that happened."],
    ["comsats", "career", "I put my failed projects on my profile with a line about what each one taught me. It has started better conversations than the successes."],
    ["", "research", "Our thesis group now begins every meeting with one sentence each: what I tried, what happened, what I will try next. Meetings are half as long."],
    ["", "team", "Offering two hours a week to help first-year teams set up version control. Message me with your project and what you are stuck on."],
  ] as [string, Topic, string][]).map(([by, topic, body], i) => p(by, topic, body, { global: by !== "" || i % 2 === 0, heat: i % 3 === 0 ? 2 : 1 })),

  // --- Polls ----------------------------------------------------------------------------------------------------
  ...([
    ["ibrahim", "What should the next Build Week theme be?", ["Health and clinics", "Farming and water", "Transport", "Education"], [34, 29, 16, 21], 3],
    ["hania", "What stops you most often from finishing a side project?", ["Scope grew too large", "Team lost momentum", "No real users", "Exams"], [38, 24, 17, 21], 3],
    ["zoya", "When do you first show a design to a real user?", ["A paper sketch", "A clickable prototype", "The first working build", "After launch"], [18, 41, 32, 9], 2],
    ["maham", "Which building should the Campus Energy Monitor cover next?", ["Library", "Hostel Block 2", "Main Auditorium", "Workshops"], [36, 31, 12, 21], 2],
    ["sana", "Which dataset should our circle clean and publish next term?", ["Bus timings", "Water quality", "Crop prices", "Course feedback"], [27, 30, 25, 18], 2],
    ["usman", "What should our robotics workshop cover next?", ["Motor control", "Computer vision", "Mechanical design", "ROS basics"], [22, 35, 15, 28], 2],
    ["hamza", "Hardest part of a machine learning project?", ["Getting good data", "Choosing a metric", "Deployment", "Explaining the result"], [52, 11, 23, 14], 2],
    ["rayyan", "How long is your one-way commute to campus?", ["Under 20 minutes", "20 to 45 minutes", "45 to 90 minutes", "Over 90 minutes"], [21, 38, 31, 10], 2],
    ["eman", "How should student ventures share early results?", ["A public report", "A demo day", "A short post each month", "Only when finished"], [23, 33, 39, 5], 1],
    ["taimoor", "Do you use two-factor sign-in on your code hosting account?", ["Yes, an app", "Yes, a security key", "Not yet", "I will set it up today"], [54, 8, 14, 24], 2],
    ["", "Preferred time for project meetings?", ["Before classes", "Between classes", "Evening", "Weekend"], [12, 26, 44, 18], 1],
    ["", "How many people should a semester project team have?", ["Two", "Three", "Four", "Five or more"], [14, 47, 33, 6], 1],
    ["", "What makes a code review useful to you?", ["Finding bugs", "Better naming", "Learning a new approach", "Knowing someone read it"], [28, 13, 42, 17], 1],
    ["", "Which skill would you like a weekend workshop on?", ["Technical writing", "Testing", "PCB design", "Data visualisation"], [19, 24, 27, 30], 1],
    ["", "Where do you document your project?", ["The readme", "A shared document", "A lab notebook", "I should start"], [37, 26, 12, 25], 1],
    ["", "Final-year project: which would you choose?", ["A research question", "A product for real users", "An industry problem", "Continuing a senior's work"], [22, 41, 27, 10], 2],
    ["nust", "What do you check first when an experiment fails?", ["The data", "The setup", "The code", "My assumptions"], [31, 27, 24, 18], 1],
    ["fast", "Which would help first-year students most?", ["A senior mentor", "Smaller assignments", "More lab hours", "Project showcases"], [43, 14, 22, 21], 1],
    ["giki", "Best way to learn control systems?", ["Simulation first", "Hardware first", "Both together", "The mathematics first"], [17, 25, 46, 12], 1],
    ["comsats", "Have you tested your project with a screen reader?", ["Yes, regularly", "Once", "Not yet", "I will this week"], [9, 16, 43, 32], 1],
    ["uet", "Which solar topic should our next talk cover?", ["Storage", "Grid connection", "Maintenance", "Financing"], [39, 22, 18, 21], 1],
    ["lums", "What convinces you that a venture has real demand?", ["Repeat users", "Paying customers", "Interviews", "A waiting list"], [35, 48, 9, 8], 1],
    ["ned", "Which microcontroller family do you reach for first?", ["ESP32", "STM32", "AVR", "RP2040"], [46, 27, 11, 16], 1],
    ["bahria", "How do you plan a heavy week?", ["A written schedule", "A task list", "Deadlines only", "I am working on it"], [26, 37, 19, 18], 1],
  ] as [string, string, string[], number[], number][]).map(([by, body, options, split, heat]) => p(by, "team", body, { poll: { options, split }, global: true, heat })),
];

export const REPLIES: Record<Topic, string[]> = {
  build: ["Clear write-up. Is the repository open?", "What did you use for the tests?", "The part about reviews matches our experience exactly.", "Great milestone. What is next on the list?", "Would you present this at the next build night?", "How long did the migration take in the end?", "This is the kind of finish I want for our project.", "Did you measure before and after? I would love to see the numbers."],
  hardware: ["Which board are you using?", "Excellent work. Could you share the schematic?", "How are you handling heat at full load?", "We hit the same problem last month. A better ground plane fixed it.", "The simplest design usually wins. Congratulations.", "Please bring it to the hardware showcase.", "What did the parts cost in total?"],
  ai: ["What was your baseline?", "Did you check performance on the smaller classes separately?", "Is the dataset available for coursework?", "Really honest reporting. Thank you for including the failures.", "How big is the final model?", "Would you join our reading group to talk about this?"],
  research: ["Is there a preprint we can read?", "Your method section will help our group a lot.", "How did you choose the sample size?", "Sharing this with my supervisor.", "Glad you published the gaps as well as the results.", "Would you be open to a replication on our campus?"],
  startup: ["How did you find your first users?", "Listening before building. Well done.", "What would you do differently from the start?", "Would you share your interview questions?", "Which cost surprised you most?", "Happy to test the next version with our team."],
  team: ["Interested. Sending you a message with my project history.", "What is the weekly time commitment?", "I know someone who would be a great fit.", "Is this open to second-year students?", "Good question. We settled on this after two bad semesters.", "Count me in."],
  career: ["This is really useful advice, thank you.", "Congratulations! How did you prepare?", "The lab notebook idea is excellent.", "Could you share an example?", "Saving this for our practice circle.", "Which project did they ask about most?"],
  field: ["Field work changes everything. Great job.", "How did you get permission for the site?", "Could our team join the next visit?", "Is the data public?", "Meaningful work. Please keep us updated.", "What did the local team think?"],
};
