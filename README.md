# Lua Embedded Robotics | UABotet coursework portfolio

A portfolio companion to the **Sistemes Encastats (Embedded Systems)** course at Universitat Autònoma de Barcelona (UAB). The course uses Lua, CoppeliaSim, ZeroBrane and a Teensy-based mobile robot to explore sensor/actuator control and layered navigation.

This repository contains a **new, AI-assisted standalone demonstration** inspired by the UAB course materials, not a recovered historical student submission. It demonstrates the same general control concepts using a deterministic virtual sensor. Original instructor materials, when included in the full local archive, remain separate and unmodified.

## Architecture

```mermaid
flowchart TD
  A[L2 Navigator: select route, reverse, retry] --> B[L1 Path follower: sequential GO commands]
  B --> C[L0 Controller: movement, scan, timeout]
  C --> D[Virtual distance sensor and clock]
  C -. status .-> B
  B -. OK / KO index movement .-> A
```

| Layer | Demonstration | Course topics |
| --- | --- | --- |
| L0 | Motion state machine, obstacle timeout, HALT, scan and RESUME | Q02–Q03 |
| L1 | Sequential command processing and partial-progress reporting | Q04–Q05 |
| L2 | Reverse traversal and alternative route selection | Q05–Q06 |

Q01 introduces CoppeliaSim modelling and robot sensors/actuators. The original course also covers Bluetooth serial communication with a real Teensy robot; this portable demonstration does **not** implement or test that transport.

## Quick start

Install Lua 5.4 and run from the repository root:

```sh
lua tests/test.lua
lua examples/demo.lua
```

On systems where the executable is named `lua5.4`, substitute that name. No external Lua dependencies are required.

Expected demo output:

```text
main: KO 3 10
reverse: OK
alternative: OK
Navigation: OK
```

The main route is blocked after travelling 10 cm of its third command. The navigator returns along the traversed segments and attempts a predefined alternative. This is a control-flow demo, not a geometric planner that proves both predefined routes reach the same destination. No real sensor or physical motor is driven.

## Project layout

```text
src/                 # portable Lua protocol and L0/L1/L2 modules
examples/demo.lua    # deterministic recovery example
tests/test.lua       # 11 automated behavioural tests
.github/workflows/   # Lua 5.4 CI configuration
docs/                # course map, test evidence, attribution
course-materials/    # original academic course resources (subject to licensing)
```

## Verification

All 11 standalone tests and the example ran successfully with the Lua 5.4 shared-library interpreter during packaging. Automated testing is configured through GitHub Actions. CoppeliaSim scenes, ZeroBrane configurations, Bluetooth and real robot behaviour have not been tested here. Safety thresholds, scan order and motion speed in the standalone model are illustrative settings, not physical robot calibration. The reverse algorithm restores planar pose and heading in an idealized model; real motion would incur error.

See [course map](docs/COURSE_MAP.md), [test evidence](docs/TEST_RESULTS.md), [attribution](docs/ATTRIBUTION.md) and.

## Attribution and publication

This repository is an academic archive and supplementary implementation of the Embedded Systems (Sistemes Encastats) course from the Bachelor's Degree in Computer Engineering at Universitat Autònoma de Barcelona (UAB).

Original course materials were developed by the UAB Embedded Systems teaching team. Many supplied Lua files credit Lluís Ribas-Xirgo and identify the Creative Commons Attribution-ShareAlike 4.0 International License (CC BY-SA 4.0).

This repository is maintained for educational purposes, technical reference and academic portfolio documentation.

Original teaching materials and supplementary implementations are distinguished accordingly. No ownership of instructor-provided materials is claimed.

Materials without an explicit redistribution license remain subject to their respective copyright terms. No blanket license is applied to third-party materials.


## Completed Simulation Labs

Reconstructed implementations based on the original UAB Embedded Systems course materials, with AI-assisted development.

| Lab | Features |
|-----|----------|
| Q02 | Motor control, FSM, obstacle detection |
| Q03 | LiDAR scanning and motion recovery |
| Q04 | Path following |
| Q05 | Hierarchical robot control |
| Q06 | Advanced navigation and alternative paths |

### Technologies

- Lua
- CoppeliaSim
- Finite State Machines (FSM)
- LiDAR and sensor data processing
- Modular software architecture
- Hierarchical navigation

### Validation

- Q03 robot movement verified in CoppeliaSim.
- Q06 navigation communication and completion feedback verified.
- Full simulation validation remains ongoing.

Original course materials and author attributions are preserved.
The completed labs are reconstructed implementations, not original historical submissions.

