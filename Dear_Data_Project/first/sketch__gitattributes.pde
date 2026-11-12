void setup() {
  size(1200, 900);
  smooth();
}

void draw() {
  background(220, 235, 245);

  float cx = 600;
  float cy = 450;
  int petals = 6;                    // test petal count
  color petalCol = color(255, 138, 30); // test interaction type colour
  color myCol = color(255, 220, 55);    // test left half mood
  color herCol = color(95, 215, 195);   // test right half mood

  pushMatrix();
  translate(cx, cy);

  for (int i = 0; i < petals; i++) {    //petal count
    pushMatrix();
    rotate(i * TWO_PI / petals);        //space the petals evenly
    fill(petalCol);                    // petal colour for each interaction type
    stroke(40);
    strokeWeight(1);
    ellipse(0, -20, 14, 28); //(center,width,height)
    popMatrix();
  }

  // Split center: half = myMood, half = herMood
  noStroke();
  fill(myCol);
  arc(0, 0, 22, 22, HALF_PI, PI + HALF_PI, PIE);   //arc = part of circle halfpi= 6oclock to 12oclock, pie = fill in total
  fill(herCol);
  arc(0, 0, 22, 22, -HALF_PI, HALF_PI, PIE);

  popMatrix();
}
