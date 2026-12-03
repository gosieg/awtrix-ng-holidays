# AWTRIX NG Day-Of Holidays Native App

A native **Berry** app for **AWTRIX NG** (Ulanzi TC002 52×16 & TC001 32×8 / ESP32 LED matrices) driven by Home Assistant via MQTT (`awtrix/celebration`) that celebrates 14 single-day holidays with custom pixel art, animations, and festive scrolling text.

> **[Launch Live Interactive Preview in Browser →](https://gosieg.github.io/awtrix-ng-holidays/)** (preview all 14 holidays, switch phases, toggle 52×16 / 32×8, and test the Select fireworks burst)
>
> **Controls:** **Select** triggers the holiday burst (or Groundhog shadow check); **Left** / **Right** cycle holiday messages (or exit the burst early). The rotary **Knob** stays global.

## Previews

| Valentine's Day | Mardi Gras |
| :---: | :---: |
| ![Valentine's Day](docs/previews/valentines.gif) | ![Mardi Gras](docs/previews/mardi_gras.gif) |

| Independence Day | Thanksgiving |
| :---: | :---: |
| ![Independence Day](docs/previews/july4.gif) | ![Thanksgiving](docs/previews/thanksgiving.gif) |

## Supported Holidays (14)

| Key | Holiday | Pixel Art |
| :--- | :--- | :--- |
| `new_years` | New Year's Eve / Day | Animated fireworks & confetti |
| `mlk` | MLK Jr. Day | Animated white & gold dove |
| `groundhog` | Groundhog Day | Groundhog peeking from its burrow |
| `valentines` | Valentine's Day | Pulsing pixel heart |
| `mardi_gras` | Mardi Gras | Purple/gold/green masquerade mask |
| `st_patricks` | St. Patrick's Day | Animated shamrock |
| `easter` | Easter | Hopping bunny & pastel eggs |
| `mothers_day` | Mother's Day | Blooming purple/pink flower |
| `memorial_day` | Memorial Day | Waving US flag |
| `juneteenth` | Juneteenth | Red/gold/green freedom starburst |
| `fathers_day` | Father's Day | Golden trophy & dad jokes |
| `july4` | Independence Day | Red/white/blue fireworks |
| `veterans_day` | Veterans Day | Waving US flag |
| `thanksgiving` | Thanksgiving | Animated turkey |

## MQTT Payload

Subscribes to retained topic `awtrix/celebration`:

```json
{"type": "holiday", "key": "valentines", "title": "Valentine's Day"}
```

When `type` is not `"holiday"`, the app automatically hides itself via `should_show()`.

## Installation

1. Open your AWTRIX NG **Web UI** (`http://<your-clock-ip>`).
2. Go to **Apps / Scripts** and create a new script named `Holiday`.
3. Paste the contents of [`holidays.be`](holidays.be) and save.
4. Click the **gear icon (⚙)** next to **Holiday** to preview any of the 14 holidays via `test_holiday` (`0=MQTT`, `1..14`).
