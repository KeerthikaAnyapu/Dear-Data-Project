ArrayList<Flower> flowers = new ArrayList<Flower>();   //list stores all flowers
SkyAndTime sky;    //hold my skyandtime object

float scrollY = 0;               //how far up or down screen is currently scrolled
float targetScrollY = 0;        //stores target pos of scroll
float minScrollY = 0;          // lowest scroll limit
float gardenHeight = 13500;   //starting height beanstalk
boolean showkey = true;      // key shows info

float zoomScale = 1.0;
float targetZoom = 1.0;    //Keypressed = Z zooms in

void setup() {
  size(1200, 900);
  smooth();
  sky = new SkyAndTime();
  loadCSV("data.csv");
}

void loadCSV(String filename) {   //checks for all this once filename is mentioned in setup
  flowers.clear();    //no dupliactes if loadcsv runs again
  String[] rows = loadStrings(filename);    //reads csv file into text array

  if (rows == null || rows.length <= 1) {
    println("Could not load " + filename + " from data folder.");
    return;
  }

  int total = rows.length - 1;       //no. data rows
  gardenHeight = max(12000, total * 125 + 900);    //atleast 12000, max = space for each row taken into account

  for (int i = 1; i < rows.length; i++) {    //starts at row 1 instead of headers and loops thru each item
    if (trim(rows[i]).length() == 0) continue;   //no outer spaces or blank lines
    String[] cols = split(rows[i], ',');    //Splits single CSV line at every comma into an array of columns
    if (cols.length < 10) continue;

    String desc      = cols[1].trim();      //each column headers + trim to remove extra spaces
    String type      = cols[2].trim();
    String initiator = cols[3].trim();
    float duration   = float(cols[4].trim());
    String location  = cols[5].trim();
    String timeOfDay = cols[6].trim();
    float positivity = float(cols[7].trim());
    String myMood    = cols[8].trim();
    String herMood   = cols[9].trim();

    if (Float.isNaN(duration)) duration = 15;       //NaN = not a number then defualt = this
    if (Float.isNaN(positivity)) positivity = 5;

    float progress = (float)(i - 1) / max(1, total - 1);     // each row becomes % show how afar along thru the dataset it is
    float y = lerp(gardenHeight - 520, 520, progress);      //start, end , progress for each flower where up the beanstalk it is
    float stemX = getStemX(y, 0);     //curving beanstalk X pos at height y
    float vinePush = 105;    //how far left or right flower placed

    if (initiator.equalsIgnoreCase("both")) {    //if intiation = both then 2 identical flowers r drawn on either side
      flowers.add(new Flower(stemX - vinePush, y - 24, -vinePush, -24, true, desc, type, initiator, duration, location, timeOfDay, positivity, myMood, herMood));
      flowers.add(new Flower(stemX + vinePush, y + 24,  vinePush,  24, true, desc, type, initiator, duration, location, timeOfDay, positivity, myMood, herMood));
    } else if (initiator.equalsIgnoreCase("me")) {    // my flower on the right
      flowers.add(new Flower(stemX + vinePush, y,  vinePush, 0, false, desc, type, initiator, duration, location, timeOfDay, positivity, myMood, herMood));
    } else {   // sister flower on the left
      flowers.add(new Flower(stemX - vinePush, y, -vinePush, 0, false, desc, type, initiator, duration, location, timeOfDay, positivity, myMood, herMood));
    }
  }

  minScrollY = min(0, -(gardenHeight - height));     //stay within screen only scroll down until gardeheight is smaller than height
  targetScrollY = minScrollY;
  scrollY = targetScrollY;
}

float getStemX(float y, float phase) {    //where is center of vine
  float t = 1.0 - ((y - 220) / (gardenHeight - 560));    //scale along bottom to top
  float mainCurve = sin(t * TWO_PI * 5) * 105;
  float jiggle = sin(t * 18.0 + phase * 2.2) * 34;
  return width * 0.5 + mainCurve + jiggle;
}

void draw() {
  scrollY = lerp(scrollY, targetScrollY, 0.14);     //increade scroll + zoom by 14% each frame
  zoomScale = lerp(zoomScale, targetZoom, 0.14);

  float climb = 0;      //how far up climbed the beanstalk
  if (gardenHeight > height) {      //only if garden > screen
    climb = constrain(1.0 - ((height - scrollY) / gardenHeight), 0, 1); //0.0-1.0
  }

  sky.display(climb);     //draw background according to height 

  pushMatrix();
  translate(mouseX, height * 0.5);   // reference https://forum.processing.org/two/discussion/25735/zooming-into-where-mouse-pointer-is.html
  scale(zoomScale);                 //zoom focuses around mouse pointer
  translate(-mouseX, -height * 0.5);
  translate(0, scrollY);

  drawBeanstalk();  // Calls function that draws the curving green beanstalk, soil at the bottom, and the sky castle at the top.

  float phase = frameCount * 0.055;    //sway smoothly
  Flower hovered = null;     // updates when cursoer close to flower
  float worldMouseY = ((mouseY - height * 0.5) / zoomScale + height * 0.5) - scrollY;   // hover detected even though zooomed

  for (Flower f : flowers) {
    float stemX = getStemX(f.baseY, phase);    //find beanstalk current x pos at vertical y
    f.update(stemX);
    f.display();      //draws each flower on screen
    if (dist(mouseX, worldMouseY, f.x, f.y) < 56 * f.scaleSize) {   //area in which cursor allows pop up
      hovered = f;
    }
  }
 
  popMatrix();

  drawTopBar(climb);      //banner at top uses climb to show what time of day it is
  if (showkey) drawKey();     // if key = true and L is toggled on
  if (hovered != null) hovered.drawTooltip(mouseX + 15, mouseY - 15);    //draws detail popup box slightly up and to the right of cursor.
}

void drawTopBar(float climb) {      //banner
  fill(15, 20, 35, 220);
  noStroke();
  rect(0, 0, width, 46);

  String zone;        // in banner updates time of day while scrolling
  if (climb < 0.35) {
    zone = "Morning / Afternoon (Day)";
  } else if (climb < 0.72) {
    zone = "Evening (Dusk)";
  } else {
    zone = "Night (reach Sky Castle)";
  }
 
  String zoomLabel = "1.0x";             // zoomed or not
  if (targetZoom > 1.1) zoomLabel = "1.75x"; 

  fill(255, 235, 165);
  textAlign(LEFT, CENTER);
  textSize(13.5);
  text("Sibling Beanstalk Garden  |  " + zone + "  |  [Z] Zoom: " + zoomLabel + "  |  Scroll / Arrows  |  [L] Key", 18, 23);
}

void drawKey() {          //Key for assessors
  float lx = width - 290;
  float ly = 56;
  float lw = 294;
  float lh = 390;

  fill(15, 20, 35, 228);
  stroke(255, 220, 130, 185);
  strokeWeight(1.2);
  rect(lx, ly, lw, lh, 10);

  noStroke();
  fill(255, 235, 165);
  textAlign(LEFT, TOP);
  textSize(12);
  text("Assessor Key ([L] to hide)", lx + 12, ly + 9);

  textSize(10.5);
  fill(235);
  text("• Size: Positivity (1–10)  |  Spin: Left= Either, Right=Both x 2 flowers duplicated", lx + 12, ly + 28);
  text("• Center: half = My Mood  |  other half = Sister Mood", lx + 12, ly + 44);

  fill(255, 220, 130);
  text("Mood Colors (Left=Me, Right=Her):", lx + 12, ly + 64);

  String[] moodLabels = {"Happy / Satisfied", "Excited / Energised", "Calm / Relaxed", "Tired / Sleepy", "Angry / Annoyed", "Neutral"};
  color[] moodCols = {
    color(255, 220, 55),
    color(255, 130, 45),
    color(95, 215, 195),
    color(155, 145, 225),
    color(225, 50, 50),
    color(185, 190, 200)
  };

  textSize(10);       
  for (int i = 0; i < moodLabels.length; i++) {   //draws 2-column mood colour key
    int colX = (i % 2 == 0) ? (int)(lx + 14) : (int)(lx + 142);
    int rowY = (int)(ly + 82 + (i / 2) * 20);
    fill(moodCols[i]);
    ellipse(colX + 5, rowY + 6, 10, 10);
    fill(235);
    text(moodLabels[i], colX + 15, rowY);
  }

  fill(255, 220, 130);
  textSize(10.5);
  text("Interaction Type Colors:", lx + 12, ly + 152);

  String[] typeLabels = {"Food", "Help/Favour", "Fun/Entertain", "Bond/Shared", "Sport", "Conflict/Vent/gossip", "Mixed (/)"};
  color[] typeCols = {
    color(255, 138, 30),
    color(45, 165, 255),
    color(255, 212, 28),
    color(255, 85, 165),
    color(45, 215, 110),
    color(235, 45, 65),
    color(20, 205, 195)
  };

  textSize(10);
  for (int i = 0; i < typeLabels.length; i++) {     //draws 2-column type colour key
    int colX = (i % 2 == 0) ? (int)(lx + 14) : (int)(lx + 142);
    int rowY = (int)(ly + 170 + (i / 2) * 22);
    fill(typeCols[i]);
    ellipse(colX + 5, rowY + 6, 10, 10);
    fill(235);
    text(typeLabels[i], colX + 15, rowY);
  }

  fill(240);
  textSize(10.5);
  text("• Glowing sun: Positivity <= 5", lx + 12, ly + 265);
  text("• Spin speed: Duration (longer = slower)", lx + 12, ly + 283);
  text("• Scroll up to go through day evening and night", lx + 12, ly + 301);
  text("• Flowers align with time of day, interaction in day = day", lx + 12, ly + 319);

  fill(200, 215, 235);
  text("[Z] Zoom close-up  |  Hover flower for details", lx + 12, ly + lh - 22);
}

void drawBeanstalk() {     //draw beanstalk
  float phase = frameCount * 0.055;     //sway smoothly

  noFill();
  stroke(30, 105, 50);
  strokeWeight(36);
  beginShape();
  for (float y = gardenHeight - 320; y >= 200; y -= 20) {
    curveVertex(getStemX(y, phase), y);    //reference Steve's Makerspace ("Custom Shapes - Vertex and curveVertex") ([https://www.youtube.com/watch?v=k49-ETawIMk](https://www.youtube.com/watch?v=k49-ETawIMk)):
  }
  endShape();     //finish new shape made as points along path/polygon (my vine) were added 

  stroke(85, 185, 92);
  strokeWeight(9);
  beginShape();
  for (float y = gardenHeight - 320; y >= 200; y -= 20) {
    curveVertex(getStemX(y, phase) - 6, y);
  }
  endShape();

  noStroke();
  fill(76, 48, 26);
  rect(0, gardenHeight - 340, width, 400);

  sky.drawCastle(width * 0.5, 160);     //draw my castle
}

void mouseWheel(MouseEvent e) {    //mouse scroller effect
  float step = 120;
  if (targetZoom > 1.1) step = 85;  //how many pixels up with zoom
  targetScrollY = constrain(targetScrollY - e.getCount() * step, minScrollY, 0);
}

void keyPressed() {
  if (key == CODED) {   //special non-character key
    if (keyCode == UP)   targetScrollY = constrain(targetScrollY + 200, minScrollY, 0);    //constrain limit scroll
    if (keyCode == DOWN) targetScrollY = constrain(targetScrollY - 200, minScrollY, 0);
  }
  if (key == 'w' || key == 'W') targetScrollY = constrain(targetScrollY + 200, minScrollY, 0);
  if (key == 's' || key == 'S') targetScrollY = constrain(targetScrollY - 200, minScrollY, 0);
  if (key == 'l' || key == 'L') showkey = !showkey;    //true changes to false vise versa
  if (key == 'z' || key == 'Z') {
    if (targetZoom > 1.1) {    //zoom
      targetZoom = 1.0;
    } else {
      targetZoom = 1.75;
    }
  }
}
