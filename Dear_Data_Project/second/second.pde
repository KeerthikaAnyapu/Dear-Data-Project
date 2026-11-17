ArrayList<Flower> flowers = new ArrayList<Flower>();   //list stores all flowers
float gardenHeight = 2000;   //starting height beanstalk

void setup() {
  size(1200, 900);
  smooth();

  // Spawn a few test flowers along a straight centre line
  for (int i = 0; i < 6; i++) {
    float y = 200 + i * 120;
    float stemX = width * 0.5;
    float vinePush = 105;    //how far left or right flower placed
    flowers.add(new Flower(stemX + vinePush, y, vinePush, 0, false,
                           "Test event " + i, "Food", "me", 30,
                           "kitchen", "morning", 7, "happy", "calm"));
  }
}

void draw() {
  background(220, 235, 245);
  float stemX = width * 0.5;

  for (Flower f : flowers) {
    f.update(stemX);
    f.display();      //draws each flower on screen
  }
}
