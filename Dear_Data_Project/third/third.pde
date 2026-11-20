ArrayList<Flower> flowers = new ArrayList<Flower>();   //list stores all flowers
float gardenHeight = 13500;   //starting height beanstalk

void setup() {
  size(1200, 900);
  smooth();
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
    float stemX = width * 0.5;     //straight centre line before adding curve math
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
}

void draw() {
  background(220, 235, 245);
  float stemX = width * 0.5;

  for (Flower f : flowers) {
    f.update(stemX);
    f.display();      //draws each flower on screen
  }
}
