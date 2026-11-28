# Object Detection Using Ultrasonic Radar System

An Arduino-based ultrasonic radar that sweeps an **HC-SR04** sensor mounted on an **SG90 servo** across a 180° field of view and displays detected obstacles (up to **200 cm**) on a live green-phosphor radar screen built in **Processing**.

## Features

- 180° planar scanning using an SG90 micro servo
- Distance measurement with HC-SR04 (40 kHz ultrasonic time-of-flight)
- Angle and distance streamed over USB serial (9600 baud) as `angle,distance`
- Real-time polar radar display with range rings (50 / 100 / 150 / 200 cm)
- Red markers for detected objects, live telemetry panel (angle, distance, status)

## Hardware Required

| Component | Qty |
|---|---|
| Arduino Uno R3 | 1 |
| HC-SR04 ultrasonic sensor | 1 |
| SG90 micro servo (9g) | 1 |
| Breadboard + jumper wires | 1 set |
| USB cable (Type A to B) | 1 |

## Pin Connections

| Module | Pin | Arduino |
|---|---|---|
| HC-SR04 | VCC | 5V |
| HC-SR04 | Trig | D10 |
| HC-SR04 | Echo | D11 |
| HC-SR04 | GND | GND |
| SG90 | Signal (orange) | D9 (PWM) |
| SG90 | Power (red) | 5V |
| SG90 | Ground (brown) | GND |

> Tip: if the sensor readings glitch when the servo moves, power the servo from a separate 5V supply and connect its ground to the Arduino GND.

## Project Structure

```
Ultrasonic-Radar-Object-Detection/
├── arduino/
│   └── radar_sensor/
│       └── radar_sensor.ino      # Arduino firmware (servo + sensor + serial output)
├── processing/
│   └── radar_display/
│       └── radar_display.pde     # Processing radar visualization
├── README.md
└── .gitignore
```

## How It Works

1. Arduino sends a 10 µs pulse on `Trig`; the HC-SR04 emits an ultrasonic burst.
2. `Echo` stays HIGH for the round-trip time of the sound.
3. Distance is calculated as:

   `Distance (cm) = (Time in µs × 0.0343) / 2`

4. Arduino prints `angle,distance` over serial (`-1` means no echo).
5. Processing reads the serial data and draws the radar sweep and detected objects.

## Setup & Usage

### 1. Upload the Arduino code
1. Install the [Arduino IDE](https://www.arduino.cc/en/software).
2. Open `arduino/radar_sensor/radar_sensor.ino`.
3. Select **Board: Arduino Uno** and the correct port, then click **Upload**.
4. **Close the Serial Monitor** afterwards, otherwise Processing cannot open the port.

### 2. Run the Processing radar display
1. Install [Processing](https://processing.org/download).
2. Open `processing/radar_display/radar_display.pde`.
3. Change `portName` to your Arduino port (e.g. `COM7` on Windows, `/dev/ttyUSB0` on Linux, `/dev/cu.usbmodem...` on macOS).
4. Click **Run**. The radar window (1100 × 800) will open.

## Configuration

| Setting | File | Default | Description |
|---|---|---|---|
| `servoDelay` | `radar_sensor.ino` | 40 ms | Wait for the servo to settle |
| `scanDelay` | `radar_sensor.ino` | 620 ms | Delay between readings |
| `pulseIn` timeout | `radar_sensor.ino` | 25000 µs | Max wait for echo |
| `angle += 180` | `radar_sensor.ino` | 180 | Sweep step size (see note) |
| `maxDistance` | `radar_display.pde` | 200 cm | Display range limit |
| `portName` | `radar_display.pde` | `COM7` | Serial port |

> **Note on sweep step:** with `angle += 180` the servo visits only 0° and 180°. For a smooth full sweep, change both loops to a smaller step, e.g. `angle += 5` and `angle -= 5`, and reduce `scanDelay` (e.g. 30-60 ms) so a sweep does not take minutes.

## Applications

- Autonomous robot obstacle avoidance
- Perimeter / intrusion monitoring
- Automated parking assistance
- Educational instrumentation labs

## Future Improvements

- Multi-sensor fusion
- Dual-axis pan-tilt scanning for 3D mapping
- Fading old detections over time
- Wireless (Bluetooth / Wi-Fi) data link

## Author

Your Name - add your name, college and contact here.

## License

This project is open source. Add a license of your choice (e.g. MIT).
