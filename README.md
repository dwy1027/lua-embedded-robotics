# Lua Embedded Robotics

Layered Lua control for the UABotet mobile robot from the UAB Embedded Systems (*Sistemes Encastats*) course. The repository contains:

1. A portable standalone demonstration of L0 motion control, L1 path following, and L2 navigation with recovery.
2. Reconstructed CoppeliaSim lab scripts for sessions Q02–Q06.

This is a reconstructed implementation inspired by the course materials, not a recovered historical student submission.

## What it does

The standalone model uses a virtual distance sensor and a simulated clock. It can:

- execute GO commands with obstacle timeout, HALT, LiDAR scan, and RESUME
- follow a sequence of GO commands and report partial progress
- reverse a blocked route and try a predefined alternative path

The CoppeliaSim labs keep each `.ttt` scene next to its Lua modules so a lab folder can be opened as a unit.

Bluetooth serial communication with a physical Teensy robot is part of the original course. This repository does not implement or test that transport.

## Technologies

- Lua 5.4
- CoppeliaSim scenes (`.ttt`) for the lab scripts
- Finite state machines
- Hierarchical L0 / L1 / L2 control
- LiDAR-style distance scanning in the standalone model and lab controllers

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

## CoppeliaSim labs

Open the `.ttt` scene in the corresponding `completed-labs/` folder with a compatible CoppeliaSim version. Keep each scene and its Lua module directory together.

| Lab | Folder | Scope |
| --- | --- | --- |
| Q02 | `completed-labs/Q02/` | GO / HALT and obstacle stop |
| Q03 | `completed-labs/Q03/` | LiDAR scan, RESUME, and HALT |
| Q04 | `completed-labs/Q04/` | Path following variants |
| Q05 | `completed-labs/Q05/` | L1 status reports and elementary L2 navigation |
| Q06 | `completed-labs/Q06/` | Reverse path and alternative route |

Q05 and Q06 currently ship the same L2 scene file. Q01 modelling material is not included. Q06 part IV remains unfinished: leftover course comments in `completed-labs/Q06/Q06_P3/UABotet_L2/L2_Navigator.lua` still ask for extra handling of variable `I` and related navigator fields.

These lab scripts have not been fully re-validated in CoppeliaSim or on hardware in this repository. Automated tests cover only the standalone `src/` implementation.

## Project layout

```text
src/                 # portable Lua protocol and L0/L1/L2 modules
examples/demo.lua    # deterministic recovery example
tests/test.lua       # 11 automated behavioural tests
.github/workflows/   # Lua 5.4 CI configuration
docs/                # course map, test evidence, attribution
completed-labs/      # reconstructed CoppeliaSim lab scripts and scenes
```

Original instructor PDFs and starter archives are not stored in this repository. If a local `course-materials/` directory is present, `.gitignore` keeps it untracked.

## Status

- Standalone Lua tests and the demo run with Lua 5.4. GitHub Actions runs the same commands.
- CoppeliaSim scenes, ZeroBrane, Bluetooth, and real robot behaviour are unfinished validation work for this repository.
- Safety thresholds, scan order, and motion speed in the standalone model are illustrative settings, not physical robot calibration.
- The reverse algorithm restores planar pose and heading in an idealized model. Real motion would incur error.
- Q06 part IV is unfinished.

See [course map](docs/COURSE_MAP.md), [test evidence](docs/TEST_RESULTS.md), and [attribution](docs/ATTRIBUTION.md).

## Attribution

Original course materials were developed by the UAB Embedded Systems teaching team. Many supplied Lua files credit Lluís Ribas-Xirgo and identify the Creative Commons Attribution-ShareAlike 4.0 International License (CC BY-SA 4.0).

No ownership of instructor-provided materials is claimed. Materials without an explicit redistribution license remain subject to their respective copyright terms. No blanket repository license is applied, because the lab scripts include third-party course material.
