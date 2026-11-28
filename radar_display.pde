import processing.serial.*;

Serial radarPort;

int angle = 90;
float distance = -1;

int maxDistance = 200;

int cx = 550;
int cy = 650;
int radius = 400;

float[] detected = new float[181];

// Change this to your Arduino port (e.g. "COM7" on Windows, "/dev/ttyUSB0" on Linux)
String portName = "COM7";

void setup() {

  size(1100, 800);
  smooth(8);

  for (int i = 0; i <= 180; i++) {
    detected[i] = -1;
  }

  // Prints available serial ports in the console
  println(Serial.list());

  radarPort = new Serial(this, portName, 9600);
  radarPort.bufferUntil('\n');
}

void draw() {

  background(0);

  drawBackground();
  drawRadar();
  drawObjects();
  drawScanner();
  drawPanel();

}

// SEMICIRCULAR RADAR BACKGROUND
void drawBackground() {

  noStroke();

  // Dark green semicircle
  fill(0, 35, 12);

  arc(cx, cy,
      radius*2, radius*2,
      PI, TWO_PI);

  // Radar glow
  for (int i = 0; i < 4; i++) {

    fill(0, 50 + i*10, 15, 35);

    arc(cx, cy,
        radius*2-i*35, radius*2-i*35,
        PI, TWO_PI);
  }

}

// RADAR GRID
void drawRadar() {

  stroke(0, 255, 80);
  strokeWeight(2);
  noFill();

  // Distance semicircles
  for (int i = 1; i <= 4; i++) {

    float r = radius * i / 4.0;

    arc(cx, cy, r*2, r*2, PI, TWO_PI);

    fill(0, 255, 100);
    textSize(14);

    text((i*50) + " cm", cx+8, cy-r-5);

    noFill();
  }

  // Angle lines
  for (int a = 0; a <= 180; a += 30) {

    float x = cx + radius*cos(radians(a));
    float y = cy - radius*sin(radians(a));

    line(cx, cy, x, y);

    fill(0, 255, 100);
    textSize(15);

    text(a + "°",
         cx+(radius+25)*cos(radians(a)),
         cy-(radius+25)*sin(radians(a)));
  }

  line(cx-radius, cy, cx+radius, cy);

}

// DETECTED OBJECTS
void drawObjects() {

  for (int a = 0; a <= 180; a++) {

    float d = detected[a];

    if (d > 0 && d <= maxDistance) {

      float r = map(d, 0, maxDistance, 0, radius);

      float x = cx + r*cos(radians(a));
      float y = cy - r*sin(radians(a));

      noStroke();

      // Red detection point
      fill(255, 0, 0);
      ellipse(x, y, 14, 14);

      // Red glow
      fill(255, 0, 0, 70);
      ellipse(x, y, 25, 25);
    }
  }
}

// ROTATING SCANNER
void drawScanner() {

  float x = cx + radius*cos(radians(angle));
  float y = cy - radius*sin(radians(angle));

  // Scanner beam
  stroke(0, 255, 70);
  strokeWeight(4);

  line(cx, cy, x, y);

  // Scanner center
  noStroke();
  fill(0, 255, 100);

  ellipse(cx, cy, 15, 15);

}

// INFORMATION PANEL
void drawPanel() {

  fill(0, 255, 100);
  textSize(23);

  text("RADAR OBJECT DETECTION SYSTEM", 300, 40);

  stroke(0, 255, 100);
  line(30, 60, 1070, 60);

  fill(0, 255, 100);
  textSize(18);

  text("ANGLE: " + angle + "°", 35, 110);

  if (distance > 0 && distance <= maxDistance) {

    text("DISTANCE: " + nf(distance, 0, 1) + " cm",
         35, 145);

    fill(255, 40, 40);
    text("OBJECT DETECTED", 35, 180);

  } else {

    text("DISTANCE: -- cm", 35, 145);

    fill(255, 180, 0);
    text("NO OBJECT DETECTED", 35, 180);
  }

  fill(0, 255, 100);

  text("MAX RANGE: " + maxDistance + " cm", 35, 215);

  textSize(15);

  text("GREEN LINE = SCANNING", 35, 250);

  text("RED DOT = OBJECT DETECTED", 35, 275);

}

// RECEIVE ARDUINO DATA
void serialEvent(Serial p) {

  String data = p.readStringUntil('\n');

  if (data == null) return;

  data = trim(data);

  String[] values = split(data, ',');

  if (values.length == 2) {

    try {

      int a = int(values[0]);
      float d = float(values[1]);

      if (a >= 0 && a <= 180) {

        angle = a;
        distance = d;

        if (d > 0 && d <= maxDistance) {
          detected[a] = d;
        } else {
          detected[a] = -1;
        }
      }

    } catch(Exception e) {

      println("Reading error: " + data);

    }
  }
}
