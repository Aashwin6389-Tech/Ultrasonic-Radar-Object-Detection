#include <Servo.h>

Servo radarServo;

const int trigPin = 10;
const int echoPin = 11;
const int servoPin = 9;

long duration;
float distance;

// Delay settings
const int servoDelay = 40;
const int scanDelay = 620;

// Distance measurement
float getDistance() {

  digitalWrite(trigPin, LOW);
  delayMicroseconds(2);

  digitalWrite(trigPin, HIGH);
  delayMicroseconds(10);

  digitalWrite(trigPin, LOW);

  duration = pulseIn(echoPin, HIGH, 25000UL);

  if (duration == 0) {
    return -1;
  }

  distance = duration * 0.0343 / 2.0;

  return distance;
}

// Radar scanning function
void scanRadar(int angle) {

  radarServo.write(angle);

  delay(servoDelay);

  float dist = getDistance();

  Serial.print(angle);
  Serial.print(",");
  Serial.println(dist);

  delay(scanDelay);
}

void setup() {

  Serial.begin(9600);

  pinMode(trigPin, OUTPUT);
  pinMode(echoPin, INPUT);

  radarServo.attach(servoPin);

  radarServo.write(0);

  delay(1000);

  Serial.println("RADAR SYSTEM STARTED");
  Serial.println("Angle,Distance");
}

void loop() {

  // FORWARD SCANNING: 0 TO 180
  // NOTE: step = 180 means only 0 and 180 are scanned.
  // Change "angle += 180" to "angle += 1" (or 5, 10) for a full sweep.
  for (int angle = 0; angle <= 180; angle += 180) {

    scanRadar(angle);

  }

  // BACKWARD SCANNING: 180 TO 0
  for (int angle = 180; angle >= 0; angle -= 180) {

    scanRadar(angle);

  }

  // Automatically repeat continuously
}
