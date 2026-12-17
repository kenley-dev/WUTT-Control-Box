# WUTT Control Box

Hardware layout for the **ROV topside control box**. This is the portable case that powers the robot and connects it to the pilot station. It holds the power electronics, the networking, five computers and the video hubs, all arranged for short cable runs and a clear cooling path.

![Control box layout: wiring and airflow](Documents/Layout%20plan%20-%20wiring%20and%20airflow.png)

*Top view of the case floor (16.75 × 11.18 in). Coloured lines show each circuit, blue arrows show the airflow, and hatched areas are kept clear for connectors and cable bends.*

---

## How it works

1. **Power:** mains AC enters through the left wall and feeds the **power supply** (48 V DC) and the **Ethernet switch**. The **voltage converter** steps 48 V down to a 5 V bus for the computers and the fans.
2. **Network:** the Ethernet switch connects all the computers and runs the **tether** to the robot.
3. **Video:** three cameras plug into the **camera port hub**, which feeds **MC #4 (Display)**. MC #4 sends the processed video to the **display port hub**, which drives the **pilot** and **analytics** monitors over HDMI.
4. **Control:** the keyboard and mouse connect to the computers over USB.

---

## Components

All dimensions are in inches.

| Component | Qty | L | W | H | Role |
|---|:-:|--:|--:|--:|---|
| Power Supply | 1 | 8.75 | 4.50 | 1.20 | Mains AC → 48 V DC. Mounted upside down so its fan exhausts through a floor vent |
| Ethernet Switch | 1 | 4.00 | 3.65 | 1.00 | Robot tether and Ethernet to every computer |
| Voltage Converter | 1 | 3.40 | 2.40 | 0.50 | 48 V → 5 V for the computers and fans |
| Mini Computer (MC #1 – #3) | 3 | 2.75 | 1.75 | 0.10 | Other robot processes |
| Mini Computer (MC #4, Display) | 1 | 2.75 | 1.75 | 0.10 | Processes the three camera feeds and sends them to the display port hub |
| Special Mini Computer | 1 | 3.25 | 2.30 | 0.70 | High-performance computer |
| Camera Port Hub | 1 | 2.40 | 2.00 | 0.40 | USB hub, cameras 1–3 → MC #4 |
| Display Port Hub | 1 | 5.00 | 2.00 | 0.50 | HDMI out to the pilot and analytics monitors |
| Mini Fan (JZK 5010, 5 V) | 2 | 2.00 | 2.00 | 0.40 | Exhaust fans on the right wall |
| **KOAH_base (case)** | 1 | 18.00 | 13.53 | 5.12 | Enclosure. Inner floor 16.75 × 11.18, about 4.67 deep |

The full measurement sheet is in [`Documents/Componet Measurements.pdf`](Documents/Componet%20Measurements.pdf).

---

## Layout

| Zone | Components | Why it's there |
|---|---|---|
| **Back row** | Ethernet switch, voltage converter, power supply | Power and network sit together. The converter is right beside the PSU terminals, so the 48 V run is about 2 in long |
| **Left wall (I/O panel)** | Camera port hub, display port hub | Every external cable (AC, tether, cameras, keyboard/mouse, HDMI) leaves through one wall. The hub ports face that wall with about 1.5 in of plug clearance |
| **Centre** | MC #4 (Display) | Sits between the camera hub (USB in) and the display port hub (HDMI out), so both leads stay short |
| **Front / right** | MC #1 – #3, Special MC | Low-profile boards sit in the airflow path. The Special MC has its heatsink fins in line with the airflow |

Every component has at least 0.2 in of clearance to its neighbours and to the walls.

### Wiring

| Circuit | Route |
|---|---|
| Mains AC | Left wall → along the back wall → power supply terminals and the switch's power adapter |
| 48 V DC | Power supply → voltage converter (about 2 in) |
| 5 V DC bus | Converter → channel in front of the back row → MC #1 – #4, Special MC, both fans |
| Ethernet | Switch → each computer; tether out through the left wall |
| USB | Cameras 1 – 3 → camera port hub → MC #4; keyboard and mouse → MC #4 |
| HDMI | MC #4 → display port hub → pilot and analytics monitors |

### Cooling

- **Air in:** cool air enters through the cutouts in the left wall.
- **Across the boards:** the air splits into two streams. One runs under the power supply and one crosses the computer rows.
- **Air out:** two 50 mm **exhaust fans** on the right wall push it out. One is beside the power supply and one is behind the Special MC.
- **Power supply:** it is mounted **upside down**, so its own fan blows straight down through a Ø2.0 in floor vent.

### Case modifications

| Cut-out | Details |
|---|---|
| PSU floor vent | Ø2.0 in, 2.4 in from the right outer wall and 3.76 in from the back outer wall |
| I/O and air intake | Slots in the left wall |
| Exhaust fan openings | Ø1.9 in (48 mm) each, with 4 screw holes on a 1.575 in (40 mm) square |
| Feet | About 0.5 in under the case, so the floor vent isn't blocked |

---

## Repository contents

| Folder | File | What it is |
|---|---|---|
| `Assembly File/` | `Control Box Assembly.SLDASM` | SolidWorks assembly of the full control box |
| `Documents/` | `Componet Measurements.pdf` | Measured dimensions of every component |
| | `Layout plan - wiring and airflow.png` | The layout, wiring and airflow diagram above |
| `Part Files/` | `KOAH_base.SLDPRT` | The case (enclosure) |
| | `Mini Fan 50mm.SLDPRT` | JZK 5010 exhaust fan |
| | `Power Supply.STEP`, `Ethernet Switch.STEP`, `Voltage Converter.STEP`, `Camera Port Hub.STEP`, `Display Port Hub.STEP`, `Special Mini Computer.STEP` | Detailed component models, each kept within its measured size |
| | `Power Supply - fan down (case coordinates).STEP` | Power supply already flipped and placed in the case |
| | `Control Box Assembly.STEP` | Full assembly, case included, as neutral STEP. Opens in any CAD program |
| | `Build Control Box Assembly.bas` | SolidWorks macro that turns the STEP parts into `.SLDPRT` files and builds the assembly |
| | `README.txt` | Short instructions for the macro |

## Opening the design

- **SolidWorks:** open `Assembly File/Control Box Assembly.SLDASM`.
- **Any other CAD program** (Fusion 360, Onshape, FreeCAD and others): open `Part Files/Control Box Assembly.STEP`.
- **Rebuilding the native parts:** put the macro, the STEP files and `KOAH_base.SLDPRT` in one folder. In SolidWorks, go to Tools > Macro > New, import `Build Control Box Assembly.bas` in the VBA editor, and run `main`.
