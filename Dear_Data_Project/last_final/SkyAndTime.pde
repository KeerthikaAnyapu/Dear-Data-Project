class SkyAndTime {
  void display(float climb) {
    noStroke();

    // Change background colour by how far up i scrolled
    if (climb < 0.35) {
      background(145, 210, 250);    // day blue
      fill(255, 215, 45);           // sun
      ellipse(width - 110, 130, 70, 70);
      
      // Simple birds 
      stroke(50);
      strokeWeight(2);
      noFill();
      for (int i = 0; i < 3; i++) {
        float bx = 200 + i * 220;
        float by = 180 + i * 40;
        arc(bx - 10, by, 20, 14, PI, TWO_PI);
        arc(bx + 10, by, 20, 14, PI, TWO_PI);
      }
      noStroke();
    } else if (climb < 0.72) {
      background(200, 145, 110);    // evening color
      fill(175, 95, 45);           // sun
      ellipse(width - 110, 200, 70, 70);
      
      // Simple birds 
      stroke(50);
      strokeWeight(2);
      noFill();
      for (int i = 0; i < 3; i++) {
        float bx = 200 + i * 220;
        float by = 300 + i * 40;
        arc(bx - 10, by, 20, 14, PI, TWO_PI);
        arc(bx + 10, by, 20, 14, PI, TWO_PI);
      }
    
      
      
    } else {
      background(15, 20, 45);       // night dark blue
      fill(250, 245, 200);          // moon
      ellipse(width - 110, 130, 60, 60);

      fill(255);                    //  stars
      for (int i = 0; i < 30; i++) {
        ellipse((i * 193) % width, (i * 127) % height, 3, 3);
      }
    }
  }

void drawCastle(float cx, float cy) {
    noStroke();

    // Cloud under the castle
    fill(245);
    ellipse(cx, cy + 50, 250, 65);

    // Left and right side towers
    fill(220, 202, 168);
    rect(cx - 80, cy - 20, 28, 70);
    rect(cx + 52, cy - 20, 28, 70);

    // Main middle tower
    fill(238, 222, 190);
    rect(cx - 52, cy - 50, 104, 100);

    // Roofs on all three towers
    fill(175, 45, 65);
    triangle(cx - 88, cy - 20, cx - 66, cy - 55, cx - 44, cy - 20);
    triangle(cx + 44, cy - 20, cx + 66, cy - 55, cx + 88, cy - 20);
    triangle(cx - 60, cy - 50, cx,     cy - 105, cx + 60, cy - 50);

    // Door and two small windows
    fill(255, 215, 90);
    rect(cx - 12, cy + 12, 24, 38);
    rect(cx - 32, cy - 22, 12, 14);
    rect(cx + 20, cy - 22, 12, 14);
  }
}
