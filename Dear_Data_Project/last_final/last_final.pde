ArrayList<Flower> flowers = new ArrayList<Flower>();   //list stores all flowers   //store flower object instances
SkyAndTime sky;    //hold my skyandtime object

float scrollY = 0;               //how far up or down screen is currently scrolled
float minScrollY = 0;          // lowest scroll limit
float gardenHeight = 13500;   //starting height beanstalk
boolean showkey = true;      // key shows info

void setup() {
  size(1200, 900);
  smooth();
  sky = new SkyAndTime(width * 0.5, 160);   // sets castle position inside the sky object
  loadCSV("data.csv");
}

void loadCSV(String filename) {   //checks for all this once filename is mentioned in setup spacing + height
  String[] rows = loadStrings(filename);    //reads csv file into text array

  if (rows == null || rows.length <= 1) {
    println("Could not load " + filename + " from data folder.");
    return;
  }

  int total = rows.length - 1;       //no. data rows
  gardenHeight = total * 125 + 900;    //space for each row taken into account for 100 rows

  float startY = gardenHeight - 520;     //bottom flower start pos
  float endY = 520;                      //top flower end pos
  float stepY = 0;                       //gap between each flower row going up
  if (total > 1) {
    stepY = (startY - endY) / (total - 1);   //divides total height by number of gaps
  }

  for (int i = 1; i < rows.length; i++) {    //starts at row 1 instead of headers and loops thru each item
    if (trim(rows[i]).length() == 0) continue;   //no outer spaces or blank lines
    String[] cols = split(rows[i], ',');    //Splits single CSV line at every comma into an array of columns

    String desc      = cols[1].trim();      //each column headers + trim to remove extra spaces
    String type      = cols[2].trim();      // ensures if statement is nto wrong if theres soace
    String initiator = cols[3].trim();      //reads each column
    float duration   = float(cols[4].trim());
    String location  = cols[5].trim();
    String timeOfDay = cols[6].trim();
    float positivity = float(cols[7].trim());
    String myMood    = cols[8].trim();
    String herMood   = cols[9].trim();

    //space the flowers evenly
    float y = startY - stepY * (i - 1);   //moves up from bottom y as i goes up
    float stemX = getStemX(y);     //Find horizontal x center of the curving beanstalk at that y height.
    float vinePush = 105;    //how far left or right flower placed

    if (initiator.equalsIgnoreCase("both")) {    //if intiation = both then 2 identical flowers r drawn on either side
      // creates each flower from flower class and passes the variables in from CSV and adds to array flowers
      flowers.add(new Flower(stemX - vinePush, y - 24, -vinePush, -24, true, desc, type, initiator, duration, location, timeOfDay, positivity, myMood, herMood));   //2 on opp sides
      flowers.add(new Flower(stemX + vinePush, y + 24,  vinePush,  24, true, desc, type, initiator, duration, location, timeOfDay, positivity, myMood, herMood));
    } else if (initiator.equalsIgnoreCase("me")) {    // my flower on the right
      flowers.add(new Flower(stemX + vinePush, y,  vinePush, 0, false, desc, type, initiator, duration, location, timeOfDay, positivity, myMood, herMood));
    } else {   // sister flower on the left
      flowers.add(new Flower(stemX - vinePush, y, -vinePush, 0, false, desc, type, initiator, duration, location, timeOfDay, positivity, myMood, herMood));
    }
  }

  minScrollY = -(gardenHeight - height);     //stay within screen only scroll down until gardeheight is smaller than height
  scrollY = minScrollY;   //as far down as scrollY can go before showing blank space below the soil.
}

float getStemX(float y) {
  return width * 0.5 + sin(y * 0.004) * 105; //calculation for curve which alternates
}

void draw() {
  float climb = 0;      //how far up climbed the beanstalk
  if (gardenHeight > height && minScrollY != 0) {      //only if garden > screen and can scroll
    climb = 1.0 - (scrollY / minScrollY);   //0 at bottom soil, goes up to 1 near top
    if (climb < 0) climb = 0;   //stop going below 0
    if (climb > 1) climb = 1;   //stop going above 1
  }

  sky.display(climb);     //draw background according to height   //call method from SkyAndTime

  pushMatrix();
  translate(0, scrollY);   //scrollY negative to allow sliding up translate shifts sketch to whereevr scrolled

  drawBeanstalk();  // Calls function that draws the curving green beanstalk, soil at the bottom, and the sky castle at the top.

  Flower hovered = null;     // updates when cursoer close to flower
  float worldMouseY = mouseY - scrollY;   // hover detected even though scrolled reference https://stackoverflow.com/questions/68476226/how-can-i-create-a-tooltip-on-mouse-over-in-p5js

  for (Flower f : flowers) {          //loop thru every flower instance
    float stemX = getStemX(f.baseY);    //find beanstalk current x pos at vertical y
    f.update(stemX);    //movement
    f.display();      //draws each flower on screen
    if (dist(mouseX, worldMouseY, f.x, f.y) < 56 * f.scaleSize) {   //area in which cursor allows pop up  compares distance between my mouse and centre
      hovered = f;
    }
  }

  popMatrix();

  drawTopBar(climb);      //banner at top uses climb to show what time of day it is
  if (showkey) drawKey();     // if key = true and L is toggled on
  if (hovered != null) hovered.drawTooltip(mouseX + 15, mouseY - 15);    //draws detail popup box slightly up and to the right of cursor.
}

void drawBeanstalk() {     //draw beanstalk
  noFill();
  stroke(30, 105, 50);
  strokeWeight(36);
  beginShape();    // to create my own shape references https://processing.org/reference/beginShape_.html
  for (float y = gardenHeight - 320; y >= 200; y -= 20) {
    curveVertex(getStemX(y), y);    //reference Steve's Makerspace ("Custom Shapes - Vertex and curveVertex") ([https://www.youtube.com/watch?v=k49-ETawIMk](https://www.youtube.com/watch?v=k49-ETawIMk)):
  }             //from setup
  endShape();     //finish new shape made as points along path/polygon (my vine) were added

  stroke(85, 185, 92); //inner green colour
  strokeWeight(9);
  beginShape();
  for (float y = gardenHeight - 320; y >= 200; y -= 20) {
    curveVertex(getStemX(y) - 6, y);
  }
  endShape();

  noStroke();
  fill(76, 48, 26);
  rect(0, gardenHeight - 340, width, 400);

  sky.drawCastle();     // draws castle using position stored in sky
}



//extra details from here for interaction and understanding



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

  fill(255, 235, 165);
  textAlign(LEFT, CENTER);
  textSize(13.5);
  text("Sibling Beanstalk Garden  |  " + zone + "  |  Scroll / Arrows  |  [L] Key", 18, 23);
}

void drawKey() {          //Key for assessors
  float lx = width - 290;
  float ly = 196;
  float lw = 280;
  float lh = 355;

  fill(15, 20, 35, 228);
  stroke(255, 220, 130, 185);
  strokeWeight(1.2);
  rect(lx, ly, lw, lh);

  noStroke();
  fill(255, 235, 165);
  textAlign(LEFT, TOP);
  textSize(12);
  text("Assessor Key ([L] to hide)", lx + 12, ly + 9);

  textSize(10.5);
  fill(235);
  text("• Size: Positivity (1-10)  |  Spin: Left= Either, Right=Both x 2 flowers duplicated", lx + 12, ly + 28);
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
    int colX = (i % 2 == 0) ? (int)(lx + 14) : (int)(lx + 142);  //left or right wside
    int rowY = (int)(ly + 82 + (i / 2) * 20);   //starting pos for 2, then shift down and since int 2 are able to be in same row
    fill(moodCols[i]);
    ellipse(colX + 5, rowY + 6, 10, 10);     //each dot with colour
    fill(235);
    text(moodLabels[i], colX + 15, rowY);   //each label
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
    int colX = (i % 2 == 0) ? (int)(lx + 14) : (int)(lx + 142);   //java lesson 2
    int rowY = (int)(ly + 170 + (i / 2) * 22);
    fill(typeCols[i]);
    ellipse(colX + 5, rowY + 6, 10, 10);
    fill(235);
    text(typeLabels[i], colX + 15, rowY);
  }

  fill(240);
  textSize(10.5);
  text("• Glowing sun: Positivity 5 or less", lx + 12, ly + 260);
  text("• Spin speed: Duration (longer = slower)", lx + 12, ly + 278);
   text("• No. petals = location", lx + 12, ly + 294);
  text("• Scroll up to go through day evening and night ", lx + 12, ly + 312);


  fill(200, 215, 235);
  text("Hover flower for details", lx + 12, ly + lh - 22);
}

void updateScroll(float targetY) {    //keeps scroll inside limits
  scrollY = constrain(targetY, minScrollY, 0);    //between minimum at bottom and 0 at top
}

void mouseWheel(MouseEvent e) {    //mouse scroller effect
  float step = 120;  //how many pixels up per scroll step
  updateScroll(scrollY - e.getCount() * step);   //moves scroll up or down from wheel
}

void keyPressed() {
  float step = 120;
  if (keyCode == DOWN) {
    updateScroll(scrollY - step);   //scrolls down with down arrow
  } else if (keyCode == UP) {
    updateScroll(scrollY + step);   //scrolls up with up arrow
  }
  if (key == 'w' || key == 'W') updateScroll(scrollY + 200);   //scrolls up with w
  if (key == 's' || key == 'S') updateScroll(scrollY - 200);   //scrolls down with s
  if (key == 'l' || key == 'L') showkey = !showkey;    //true changes to false vise versa
}
