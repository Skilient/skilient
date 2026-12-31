// What to search for, per picture slot of the demo world (src/demo/{campus,posts,ventures}.ts). Unsplash's free key
// answers 50 searches an hour, so slots share a search and take different photos from it. The most visible come first.
export const FACES = {
  f: ["pakistani woman portrait", "hijab woman portrait", "indian woman student portrait", "south asian young woman smiling", "desi girl portrait"],
  m: ["pakistani man portrait", "indian man student portrait", "south asian young man smiling", "desi man portrait", "young man beard portrait india"],
};
export const PAGES = 1;
/** What students without a portrait use as their picture. */
export const OTHERS = ["hunza mountains", "wheat field", "astronomy telescope night", "karachi beach coast", "reading books library", "writing notebook desk", "lahore city street", "bus passengers city", "microphone studio"];
const groups = {
  "students working laptops together": ["coding-team", "hackathon", "students-laptops", "ctf-team", "pair-programming", "computer-lab", "team-celebration"],
  "farmer field pakistan": ["farmer-phone", "field-visit", "smart-farming", "village-survey", "greenhouse", "irrigation", "water-pipes", "weather-station"],
  "students studying together campus": ["study-group", "campus-students", "mentor-students", "tutoring", "library-study"],
  "robotics engineering student": ["robotics-lab", "robot-competition", "line-robot", "rover"],
  "robotic arm": ["robotic-arm", "robotic-arm-lab", "control-lab"],
  "speaker on stage conference": ["public-speaking", "conference-speaker", "pitch-presentation", "presentation"],
  "lecture hall audience": ["lecture-hall", "auditorium", "women-panel"],
  "soldering electronics hands": ["circuit-lab", "electronics", "circuit-hands", "soldering", "laptop-repair", "oscilloscope"],
  "circuit board close up": ["circuit-board", "microchip", "fpga-board", "dev-board", "power-electronics"],
  "arduino wires breadboard": ["microcontroller", "hardware-project", "logic-circuit", "battery"],
  "team meeting whiteboard": ["whiteboard-planning", "whiteboard-group", "startup-meeting", "business-meeting", "business-students", "blackboard", "mathematics"],
  "group discussion table young people": ["research-discussion", "team-discussion", "team-discussion-2", "group-discussion", "team-meeting", "collaboration", "data-workshop"],
  "code on laptop screen": ["code-laptop", "laptop-code", "code-screen", "code-dark", "programming", "coding-desk", "developer-screen", "pull-request", "security-code"],
  "woman engineer working": ["women-engineers", "office-intern", "interview", "user-interview"],
  "planting trees volunteers": ["tree-planting", "planting-trees", "volunteers", "campus-trees"],
  "drone flying field": ["drone", "drone-flying", "drone-field", "drone-team", "uav", "aircraft-model", "aeromodelling", "wind-tunnel"],
  "prosthetic hand": ["prosthetic-hand", "wearable"],
  "wheat field": ["wheat-field"],
  "hand holding plant leaf": ["leaf-phone"],
  "data dashboard laptop": ["data-analysis", "analytics", "finance-charts", "economics-data", "data-screen", "air-quality-chart", "energy-dashboard", "spreadsheet"],
  "solar panels": ["solar-panels", "solar-roof", "rooftop-solar", "solar-village", "power-lines", "rural-energy", "electric-panel", "energy-meter", "smart-meter"],
  "bus passengers city": ["bus-students"],
  "hands using smartphone": ["mobile-app", "phone-testing", "phone-app", "accessibility", "chat-screen", "map-phone"],
  "classroom children pakistan": ["teaching-children", "school-classroom", "adult-learning"],
  "construction site engineers": ["civil-engineering", "construction-site", "construction-engineers", "concrete", "structure-test", "bridge-model"],
  "bamboo structure": ["bamboo-structure"],
  "science laboratory research": ["biomedical-lab", "materials-lab", "water-sampling", "medical-device", "clinic", "hospital-corridor"],
  "designer desk wireframe": ["design-studio", "graphic-design", "ui-design", "photography"],
  "writing notebook desk": ["survey", "research-notes", "study-planning", "writing-laptop", "laptop-evening", "search-laptop"],
  "reading books library": ["library", "reading-research", "books-desk", "paper-reading", "urdu-books"],
  "astronomy telescope night": ["telescope", "night-sky", "stars"],
  "3d printer": ["3d-printer", "3d-printing-lab"],
  "race car workshop": ["car-workshop", "racing-car", "car-frame", "workshop-tools"],
  "cyber security computer": ["cyber-security", "security-screen", "ctf", "server-room", "machine-learning", "neural-network", "ai-research"],
  "lahore city street": ["city-traffic", "city-planning", "shopkeeper"],
  "pottery weaving artisan": ["artisan", "handicraft", "textile-factory"],
  "microphone studio": ["microphone", "audio-recording"],
  "sign language hands": ["sign-language", "tablet-learning"],
  "karachi beach coast": ["ocean-research", "coast"],
};
export const QUERIES = Object.fromEntries(Object.entries(groups).flatMap(([q, slots]) => slots.map((s) => [s, q])));
