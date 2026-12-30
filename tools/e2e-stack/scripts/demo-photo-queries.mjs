// What to search for, per picture slot of the demo world (src/demo/{campus,posts,ventures}.ts).
export const FACES = { f: ["portrait woman", "young woman", "woman smiling"], m: ["portrait man", "young man", "man beard"] };
/** What students without a portrait use as their picture. */
export const OTHERS = ["mountain lake", "northern lights", "desk laptop coffee", "books stack", "motorcycle road", "cat", "sunset sea", "camera lens", "forest path", "guitar", "football field", "starry sky", "tea cup", "bicycle", "mosque", "vintage car", "snow mountain", "desert dunes", "waterfall", "bird", "flowers", "headphones", "city night", "keyboard", "chess", "airplane window", "autumn leaves", "moon", "lighthouse", "basketball", "notebook pen", "road trip"];
export const QUERIES = {
  "coding-team": "team laptops", hackathon: "team laptops", "students-laptops": "team laptops", "ctf-team": "team laptops",
  "robotics-lab": "robot", "robot-competition": "robot", "line-robot": "robot", rover: "robot",
  "robotic-arm": "robotic arm", "robotic-arm-lab": "robotic arm",
  "circuit-lab": "electronics", electronics: "electronics", "circuit-hands": "electronics", soldering: "soldering",
  "circuit-board": "circuit board", microchip: "circuit board", "fpga-board": "circuit board", "dev-board": "circuit board", oscilloscope: "electronics", microcontroller: "arduino", "hardware-project": "arduino", "logic-circuit": "arduino",
  "startup-meeting": "startup office", "business-meeting": "startup office", "business-students": "startup office",
  "public-speaking": "public speaking", "conference-speaker": "public speaking", "pitch-presentation": "public speaking", presentation: "presentation screen", auditorium: "conference audience", "lecture-hall": "lecture hall", "women-panel": "conference audience",
  "tree-planting": "planting tree", "planting-trees": "planting tree", "campus-trees": "trees park",
  "women-engineers": "woman laptop", "pair-programming": "two people laptop", "code-laptop": "code screen", "laptop-code": "code screen", "code-screen": "code screen", "code-dark": "code screen", programming: "programming", "coding-desk": "programming", "developer-screen": "programming", "pull-request": "programming",
  "civil-engineering": "bridge construction", "bridge-model": "bridge", "construction-site": "construction site", "construction-engineers": "construction worker", concrete: "concrete", "structure-test": "construction site", "bamboo-structure": "bamboo",
  "data-analysis": "charts laptop", analytics: "charts laptop", "finance-charts": "charts laptop", "economics-data": "charts laptop", "data-screen": "charts laptop", "air-quality-chart": "charts laptop", spreadsheet: "calculator papers", "energy-dashboard": "charts laptop",
  "design-studio": "design desk", "graphic-design": "design desk", "ui-design": "wireframe sketch", "whiteboard-planning": "whiteboard", "whiteboard-group": "whiteboard", blackboard: "mathematics chalkboard", mathematics: "mathematics chalkboard",
  "cyber-security": "computer security", "security-code": "computer security", "security-screen": "computer security", ctf: "computer security", "server-room": "server room",
  volunteers: "volunteers", "teaching-children": "classroom children", "school-classroom": "classroom children", "adult-learning": "classroom",
  "machine-learning": "computer monitor desk", "neural-network": "computer monitor desk", "ai-research": "computer monitor desk", "computer-lab": "computer lab",
  "biomedical-lab": "laboratory", "materials-lab": "laboratory", "medical-device": "medical equipment", "water-sampling": "laboratory", wearable: "smart watch", "prosthetic-hand": "hand technology", clinic: "doctor", "hospital-corridor": "hospital",
  "library-study": "library", library: "library", "reading-research": "reading book desk", "books-desk": "reading book desk", "paper-reading": "reading book desk", "urdu-books": "old books", "search-laptop": "student laptop", "writing-laptop": "student laptop", "laptop-evening": "student laptop", "office-intern": "office desk",
  "research-discussion": "people meeting table", "team-discussion": "people meeting table", "team-discussion-2": "people meeting table", "group-discussion": "people meeting table", "team-meeting": "people meeting table", collaboration: "people meeting table", "study-group": "students studying", "campus-students": "students studying", "mentor-students": "students studying", tutoring: "students studying", "user-interview": "interview", interview: "interview", "team-celebration": "team celebration",
  drone: "drone", "drone-flying": "drone", "drone-field": "drone", "drone-team": "drone", uav: "airplane model", "aircraft-model": "airplane model", aeromodelling: "airplane model", "wind-tunnel": "turbine engine",
  "car-workshop": "car workshop", "racing-car": "race car", "car-frame": "welding", "workshop-tools": "workshop tools",
  "mobile-app": "smartphone hand", "phone-testing": "smartphone hand", "phone-app": "smartphone hand", accessibility: "smartphone hand", "map-phone": "map phone", "chat-screen": "smartphone hand",
  "solar-panels": "solar panels", "solar-roof": "solar panels", "rooftop-solar": "solar panels", "solar-village": "solar panels", "rural-energy": "power lines", "power-lines": "power lines", "power-electronics": "electrical", "electric-panel": "electrical", "energy-meter": "electrical", "smart-meter": "electrical", battery: "battery",
  telescope: "telescope", "night-sky": "milky way", stars: "milky way", "ocean-research": "ocean coast", coast: "ocean coast",
  "3d-printer": "3d printer", "3d-printing-lab": "3d printer", photography: "photographer camera", microphone: "microphone", "audio-recording": "microphone", "sign-language": "hands gesture", "tablet-learning": "tablet",
  "data-workshop": "workshop people", survey: "writing notebook", "research-notes": "writing notebook", "study-planning": "planner notebook", "laptop-repair": "computer repair", "control-lab": "control panel",
  "smart-farming": "agriculture field", "field-visit": "farmer", "farmer-phone": "farmer", "wheat-field": "wheat field", "leaf-phone": "green leaf", greenhouse: "greenhouse", irrigation: "irrigation", "village-survey": "village",
  "city-traffic": "city traffic", "city-planning": "city aerial", "bus-students": "bus", artisan: "pottery hands", handicraft: "weaving", shopkeeper: "market shop", "textile-factory": "sewing", "water-pipes": "water pipes", "weather-station": "weather station",
};
