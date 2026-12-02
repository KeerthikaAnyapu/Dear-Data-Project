class SkyAndTime {
  void display(float climb) {      //called at top of draw in main so drawn first
    color dayTop      = color(120, 198, 250);      //diff colours for each area as we scroll
    color dayBottom   = color(255, 240, 175);      // range of colours between each category(bottom-top)
    color duskTop     = color(72, 62, 135);
    color duskBottom  = color(245, 148, 105);
    color nightTop    = color(10, 14, 34);
    color nightBottom = color(26, 36, 70);

    color topCol, botCol;
    if (climb < 0.5) {                   //day to dusk, first half 
      float k = climb * 2.0;             // help with the transition mixing so when 0.5*2 = 1 fully complete to diff coclour
      topCol = lerpColor(dayTop, duskTop, k);     //(start colour, end colour, how far along til 1)
      botCol = lerpColor(dayBottom, duskBottom, k);
    } else {
      float k = (climb - 0.5) * 2.0;       //0 = full dusk 1= nigtht
      topCol = lerpColor(duskTop, nightTop, k);    //topcol and botcol to ensure on screen, not just block of colour in background 
      botCol = lerpColor(duskBottom, nightBottom, k);  // reference lerpcolor from https://www.chrisowens.co.uk/post/processing-3-swatch-creator-how-to-use-lerpcolor-and-printwriter
    }

    noStroke();
    for (int y = 0; y < height; y += 4) {
      fill(lerpColor(topCol, botCol, (float)y / height));    // 0.0 - 1.0
      rect(0, y, width, 5);      //background
    }

    float cornerX = width - 110;     //pos of sun & moon
    float cornerY = 135;

    // Daytime sun, birds, and bees
    if (climb < 0.55) {
      float a = map(climb, 0.0, 0.55, 255, 0);  //as climb goes up from 0.0-0.55, those values are converted to 255-0 opacity
      fill(255, 215, 45, a);    //a = opacity = 0 as we scroll up so sun disappears
      ellipse(cornerX, cornerY, 76, 76);    //sun

      stroke(60, 50, 40, a * 0.85);        //birds reference https://discourse.processing.org/t/arcs-and-angles-with-pi-wings/42797
      strokeWeight(2);
      noFill();
      for (int i = 0; i < 5; i++) {
        float bx = (frameCount * 1.2 + i * 240) % (width + 60);
        float by = 175 + i * 75 + sin(frameCount * 0.03 + i) * 10;
        arc(bx - 10, by, 20, 14, PI, TWO_PI);
        arc(bx + 10, by, 20, 14, PI, TWO_PI);
      }

      noStroke();
      for (int i = 0; i < 6; i++) {
        float bx = 150 + i * 170 + sin(frameCount * 0.04 + i) * 35;
        float by = height - 150 - (i % 2) * 90 + cos(frameCount * 0.05 + i) * 15;
        fill(255, 215, 30, a);
        ellipse(bx, by, 12, 8);
        fill(35, 30, 25, a);
        rect(bx - 2, by - 4, 2, 8);
      }
    }

    // Night moon and stars
    if (climb > 0.4) {        //moon and stars fade as it scrolls down to dusk
      float a = map(climb, 0.4, 1.0, 0, 255);
      noStroke();
      fill(250, 245, 200, a);
      ellipse(cornerX, cornerY, 68, 68);        //full pale yellow circle for moon
      fill(red(topCol), green(topCol), blue(topCol), a);
      ellipse(cornerX + 18, cornerY - 10, 56, 56);        //crescent shape

      fill(255, 255, 230, a * 0.85);
      for (int i = 0; i < 55; i++) {      //55 stars 
        float size = 2.0 + 2.0 * sin(frameCount * 0.05 + i);   //reference https://editor.p5js.org/wvnl/sketches/5wnuHAXKd
        ellipse((i * 193) % width, (i * 127) % height, size, size);   //stay within frame
      }
    }
  }

  void drawCastle(float cx, float cy) {     //use cx and cy to draw all these together so castle can be moved to diff pos if needed
    noStroke();

    // Cloud base & soft glow
    fill(255, 220, 110, 45);
    ellipse(cx, cy, 340, 180);
    fill(245, 248, 255, 230);
    ellipse(cx, cy + 58, 280, 75);

    // Side towers and central hall
    fill(242, 226, 186);
    rect(cx - 95, cy - 25, 36, 82, 3);
    rect(cx + 59,  cy - 25, 36, 82, 3);
    rect(cx - 58, cy - 55, 116, 112, 4);

    // Roof spires and gold tip
    fill(165, 35, 60);
    triangle(cx - 102, cy - 25, cx - 77, cy - 75, cx - 52, cy - 25);
    triangle(cx + 52,  cy - 25, cx + 77, cy - 75, cx + 102, cy - 25);
    triangle(cx - 66,  cy - 55, cx,    cy - 125, cx + 66, cy - 55);

    fill(255, 210, 50);
    ellipse(cx, cy - 127, 9, 9);

    // Glowing throne arch and golden throne
    fill(255, 228, 120);
    arc(cx, cy + 12, 42, 52, PI, TWO_PI, PIE);
    rect(cx - 21, cy + 12, 42, 45);

    fill(215, 145, 20);
    rect(cx - 9, cy + 24, 18, 24, 3);
    arc(cx, cy + 24, 18, 16, PI, TWO_PI, PIE);
  }
}
