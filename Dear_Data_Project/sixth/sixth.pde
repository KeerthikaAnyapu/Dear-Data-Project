ArrayList<Flower> flowers = new ArrayList<Flower>();   //list stores all flowers
SkyAndTime sky;    //hold my skyandtime object

float scrollY = 0;               //how far up or down screen is currently scrolled
float targetScrollY = 0;        //stores target pos of scroll
float minScrollY = 0;          // lowest scroll limit
float gardenHeight = 13500;   //starting height beanstalk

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
  for (Flower f : flowers) {
    float stemX = getStemX(f.baseY, phase);    //find beanstalk current x pos at vertical y
    f.update(stemX);
    f.display();      //draws each flower on screen
  }

  popMatrix();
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
  if (key == 'z' || key == 'Z') {
    if (targetZoom > 1.1) {    //zoom
      targetZoom = 1.0;
    } else {
      targetZoom = 1.75;
    }
  }
}
