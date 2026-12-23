# Course map

The UAB Embedded Systems course consists of six laboratory sessions covering robot simulation, embedded control, sensor processing, and layered navigation.

| Session | Folder in this repository | Scope | Status |
| --- | --- | --- | --- |
| 1 | not included | bubbleRob model, proximity sensing, vision, UABotet drivers | Original session files are not stored here |
| 2 | `completed-labs/Q02/` | GO, HALT, obstacle stop and timeout; Lua state machines | Reconstructed lab scripts and scenes |
| 3 | `completed-labs/Q03/` | Three-angle scan and LIDAR / RESUME / HALT | Reconstructed lab scripts and scene |
| 4 | `completed-labs/Q04/` | Manual commands, basic following, and continuous following | Three reconstructed variants |
| 5 | `completed-labs/Q05/` | L1 reports OK/KO, elementary L2 navigator | Reconstructed `Q05_P2` scripts and scene |
| 6 | `completed-labs/Q06/` | Reverse path and optional alternative route | Reconstructed `Q06_P3` scripts; part IV unfinished |

## Running the CoppeliaSim labs

Keep each scene and its module folder together. Open the corresponding `.ttt` scene with a compatible version of CoppeliaSim. Q04 onward in the original course may also involve real hardware and serial configuration. Do not execute real-hardware scripts unless the robot is in a safe test environment and the code has been reviewed.

The portable implementation in `src/` is separate and is not a drop-in replacement for the CoppeliaSim lab scripts. Automated tests cover only that standalone implementation.

Original instructor PDFs, starter templates, and the session 1 archive are not included in the current tree.
