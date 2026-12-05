//my inspiration of doing this stems from the data garden project that was made to represent data using flowers
//https://nightingaledvs.com/introducing-girls-to-code-one-flower-at-a-time/#:~:text=Our%20six%20modules%20combine%20the%20basics%20of,thought%2C%20Whoa.%20The%20Data%20Garden%20Project%20works!

//class for flower so i can create 100 flower objects in main 


class Flower {
  float x, y, baseY;               // x,y store current position of flower on screen baseY is starting pos along vine
  float stemGapX, stemGapY;        // how far l/r up/down from vine
  float duration, positivity, scaleSize;   //CSV rows, scalSize = + moments = bigger flowers
  float angle = 0;      //rotation of flower
  float spinSpeed;     
  float spinDirection;       
  boolean isBoth;       // CSV value
  String desc, type, initiator, location, timeOfDay, myMood, herMood;   //CSV rows

  Flower(float x, float y, float stemGapX, float stemGapY, boolean isBoth,    //reference Happy Coding Processing tutorials: https://happycoding.io/tutorials/processing/
         String desc, String type, String initiator, float duration,
         String location, String timeOfDay, float positivity,
         String myMood, String herMood) {
    this.x = x;          // this. saves each incoming value into that specific Flower's own variable so display() can read it later 
    this.y = y;          // so each flower stores its unqiue elements without being overwritten
    this.baseY = y;
    this.stemGapX = stemGapX;      // REFERENCE: Shiffman, D. (2012 / 2024). The Nature of Code: Simulating Natural Systems with Processing (2nd ed.). Chapter 2 ("Forces") — Mover / Particle class implementations.
    this.stemGapY = stemGapY;
    this.isBoth = isBoth;
    this.desc = desc;
    this.type = type;
    this.initiator = initiator;
    this.duration = duration;
    this.location = location;
    this.timeOfDay = timeOfDay;
    this.positivity = positivity;
    this.myMood = myMood;
    this.herMood = herMood;

    if (isBoth) {
      spinDirection = 1;     //if value = both then spin clockwise 
    } else {
      spinDirection = -1;    // if its either me or my sister then anticlockwise
    }

    spinSpeed = map(constrain(duration, 3, 195), 3, 195, 0.09, 0.004);   //constrain(value, low, high) locks a number so it never goes below low or above high  // reference https://processing.org/reference/constrain_.html
    scaleSize = map(constrain(positivity, 1, 10), 1, 10, 0.6, 1.6);     // map(value, inMin, inMax, outMin, outMax) takes a number from an input range (3 to 195 minutes) and rescales it proportionally onto an output range (0.04 to 0.003 radians per frame).
  }

  void update(float stemX) {     //updates 1 time per frame stemX is num representing how much left or right x-coo is fromcenter of beanstalk
    x = stemX + stemGapX;        // main passes in current stemX and then this changes the X, Y, and angle
    y = baseY + stemGapY;        //assisted
    angle = angle + spinSpeed * spinDirection;    //angle grows so rotates
  }

  void display() {
    float stemX = x - stemGapX;    //stemX = center of beanstalk

    // Stem connecting the main beanstalk to this flower
    if (isBoth) {                // if both then stem colour = gold
      stroke(255, 205, 80);
      strokeWeight(4);
    } else {
      stroke(45, 130, 58);      // if either then stem colour = green
      strokeWeight(3);
    }
    line(stemX, baseY, x, y);  // stem

    pushMatrix();
    translate(x, y);
    rotate(angle);    // reference https://www.andrew.cmu.edu/course/60-257/reference/rotate_.html
    fill(255, 240, 140);
    noStroke();
    ellipse(0, -34, 6, 6);
    scale(scaleSize);

    // Petals: count comes from location, color comes from interaction type
    int petals = getpetalCount();      //no. petals = location
    color petalCol = getTypeColor();  //interaction type = diff colour

    for (int i = 0; i < petals; i++) {    //petal count
      pushMatrix();
      rotate(i * TWO_PI / petals);        //space the petals evenly as it calc angle gap between each
      fill(petalCol);                    // petal colour for each interaction type
      stroke(40);
      strokeWeight(1);
      ellipse(0, -20, 14, 28); //(center,width,height)
      popMatrix();
    }

    // Split center: half = myMood, half = herMood
    noStroke();
    fill(getMoodColor(myMood));
    arc(0, 0, 22, 22, HALF_PI, PI + HALF_PI, PIE);   //arc = part of circle halfpi= 6oclock to 12oclock, pie = fill in total
    fill(getMoodColor(herMood));
    arc(0, 0, 22, 22, -HALF_PI, HALF_PI, PIE);  // reference https://processing.org/reference/arc_.html

    popMatrix();
  }

  int getpetalCount() {
    String l = "";
    if (location != null) {
      l = location.toLowerCase().trim();   //prevents from crashing if loc is null and ignoresuppercase and any spaces
    } 
    if (l.contains("online"))  return 2;   //for each num returned, goes in display and goes thru for loop
    if (l.contains("house"))   return 3;
    if (l.contains("outdoor")) return 4;
    if (l.contains("kitchen")) return 5;
    if (l.contains("living"))  return 6;
    if (l.contains("bedroom")) return 7;
    return 4;
  }

  color getTypeColor() {
    String t = "";
    if (type != null) {
      t = type.toLowerCase().trim();   //safe lowercase string for checking type
    }
    if (t.contains("/"))                                    
    return color(20, 205, 195);     //mixed
    if (t.contains("food"))         
    return color(255, 138, 30);
    if (t.contains("help") || t.contains("favor")) 
    return color(45, 165, 255);
    if (t.contains("fun") || t.contains("entertain"))   
    return color(255, 212, 28);
    if (t.contains("bond") || t.contains("shared"))   
    return color(255, 85, 165);
    if (t.contains("sport"))           
    return color(45, 215, 110);
    if (t.contains("conflict") || t.contains("vent") || t.contains("gossip")) {
      return color(235, 45, 65);
    }
    if (t.contains("appointment"))      
    return color(130, 105, 245);
    return color(185, 120, 240);
  }


  color getMoodColor(String m) {
    String mood = "";
    if (m != null) {
      mood = m.toLowerCase().trim();   //avoids null error and normalises text
    }
    if (mood.contains("happy") || mood.contains("satisfied") || mood.contains("entertained")) {
      return color(255, 220, 55);   // bright yellow
    }
    if (mood.contains("excited") || mood.contains("energ") || mood.contains("enerdised") || mood.contains("enthusiastic")) {
      return color(255, 130, 45);   // orange
    }
    if (mood.contains("calm") || mood.contains("relaxed")) {
      return color(95, 215, 195);   // teal
    }
    if (mood.contains("tired") || mood.contains("sleepy") || mood.contains("exhausted") || mood.contains("bored")) {
      return color(155, 145, 225);  // soft violet/lavender
    }
    if (mood.contains("angry") || mood.contains("upset") || mood.contains("annoyed") || mood.contains("stressed")) {
      return color(225, 50, 50);    // red
    }
    if (mood.contains("neutral")) {
      return color(185, 190, 200);  // light grey
    }
    return color(160, 165, 180);    // fallback = grey
  }

  void drawTooltip(float tx, float ty) {      //info card, tx and ty are coo of box pos
        stroke(255, 215, 110);
    strokeWeight(1);
    rect(tx, ty, 300, 120, 8);
    noStroke();
    fill(1);
    textSize(13);
    text("Event: " + desc + "\nType: " + type + " | Initiated: " + initiator +
         "\nLocation: " + location + " | Time: " + timeOfDay +
         "\nDuration: " + int(duration) + "m | Positivity: " + positivity +
         "\nMy Mood: " + myMood + " | Her Mood: " + herMood, tx + 10, ty + 18);
         // each column is shown using tis and each row for each floer is displayed using the for loop in the main 
  }
}
