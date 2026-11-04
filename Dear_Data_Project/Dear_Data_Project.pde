


void setup()
{
  size(1100, 700);
  background(#DBB8B8);
}


void draw()
{

  background(15, 25, 45); // Dark sky
  
  // 1. STEM (A simple wavy line)
  stroke(46, 139, 87);
  strokeWeight(6);
  noFill();
  bezier(300, 600, 250, 400, 350, 200, 300, 100);
  
  // 2. LEAVES (Simple green circles)
  noStroke();
  fill(50, 205, 50);
  ellipse(265, 430, 30, 15); // Left leaf
  ellipse(335, 270, 30, 15); // Right leaf
  
  // 3. FLOWERS (Small pink circles around a yellow center)
  
  // --- Bottom Flower ---
  fill(255, 105, 180); // Pink petals
  ellipse(250, 430, 12, 12);
  ellipse(280, 430, 12, 12);
  ellipse(265, 415, 12, 12);
  ellipse(265, 445, 12, 12);
  fill(255, 223, 0);   // Yellow center
  ellipse(265, 430, 10, 10);
  
  // --- Top Flower ---
  fill(255, 105, 180); // Pink petals
  ellipse(285, 100, 12, 12);
  ellipse(315, 100, 12, 12);
  ellipse(300, 85,  12, 12);
  ellipse(300, 115, 12, 12);
  fill(255, 223, 0);   // Yellow center
  ellipse(300, 100, 10, 10);
}
