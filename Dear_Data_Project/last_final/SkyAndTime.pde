//separate class created so in the future, i can create hierarchy of castle objects further up.

class SkyAndTime {
  float castleX;   // x position of the sky castle
  float castleY;   // y position of the sky castle

  // Constructor 
  SkyAndTime(float x, float y) {
    castleX = x;
    castleY = y;
  }

  void display(float climb) {
    noStroke();

    // Change background colour by how far up i scrolled
    if (climb < 0.35) {
      background(145, 210, 250);    // day blue
      fill(255, 215, 45);           // sun
      ellipse(width - 110, 130, 70, 70);
      drawBirds(180);               // birds higher in daytime sky
    } else if (climb < 0.72) {
      background(200, 145, 110);    // evening color
      fill(175, 95, 45);            // sun
      ellipse(width - 110, 200, 70, 70);
      drawBirds(300);               // birds lower in evening sky
    } else {
      background(15, 20, 45);       // night dark blue
      fill(250, 245, 200);          // moon
      ellipse(width - 110, 130, 60, 60);

      fill(255);                    // stars
      for (int i = 0; i < 30; i++) {
        ellipse((i * 193) % width, (i * 127) % height, 3, 3);
      }
    }
  }

  void drawBirds(float startY) {   
    stroke(50);
    strokeWeight(2);
    noFill();
    for (int i = 0; i < 3; i++) {
      float bx = 200 + i * 220;
      float by = startY + i * 40;
      arc(bx - 10, by, 20, 14, PI, TWO_PI);
      arc(bx + 10, by, 20, 14, PI, TWO_PI);
    }
    noStroke();
  }

  void drawCastle() {
    noStroke();

    // Cloud under the castle
    fill(245);
    ellipse(castleX, castleY + 50, 250, 65);

    // Left and right side towers
    fill(220, 202, 168);
    rect(castleX - 80, castleY - 20, 28, 70);
    rect(castleX + 52, castleY - 20, 28, 70);

    // Main middle tower
    fill(238, 222, 190);
    rect(castleX - 52, castleY - 50, 104, 100);

    // Roofs on all three towers
    fill(175, 45, 65);
    triangle(castleX - 88, castleY - 20, castleX - 66, castleY - 55, castleX - 44, castleY - 20);
    triangle(castleX + 44, castleY - 20, castleX + 66, castleY - 55, castleX + 88, castleY - 20);
    triangle(castleX - 60, castleY - 50, castleX,          castleY - 105, castleX + 60, castleY - 50);

    // Door and two small windows
    fill(255, 215, 90);
    rect(castleX - 12, castleY + 12, 24, 38);
    rect(castleX - 32, castleY - 22, 12, 14);
    rect(castleX + 20, castleY - 22, 12, 14);
  }
}
