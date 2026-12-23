# Course map

This repository is a university classroom project for the UAB Embedded Systems course. The course consists of six laboratory sessions covering robot simulation, embedded control, sensor processing, and layered navigation.

| Session | Course-provided folder | Lab folder | Scope | Status |
| --- | --- | --- | --- | --- |
| 1 | `course-materials/S1_Material_adicional/` and `course-materials/guides/Sesión1_SE.pdf` | not included | bubbleRob model, proximity sensing, vision, UABotet drivers | Course-provided session files |
| 2 | `course-materials/Q02/` | `completed-labs/Q02/` | GO, HALT, obstacle stop and timeout; Lua state machines | Course starters plus reconstructed lab scripts |
| 3 | `course-materials/Q03/` | `completed-labs/Q03/` | Three-angle scan and LIDAR / RESUME / HALT | Course starters plus reconstructed lab scripts |
| 4 | `course-materials/Q04/` | `completed-labs/Q04/` | Manual commands, basic following, and continuous following | Course starters plus three reconstructed variants |
| 5 | `course-materials/Q05/` | `completed-labs/Q05/` | L1 reports OK/KO, elementary L2 navigator | Course starters plus reconstructed `Q05_P2` scripts |
| 6 | `course-materials/Q06/` | `completed-labs/Q06/` | Reverse path and optional alternative route | Course starters plus reconstructed `Q06_P3` scripts; part IV unfinished |

Instructor guides are in `course-materials/guides/`. Those PDFs and the starter files are the course's provided material, credited to the UAB Embedded Systems teaching team.

## Running the CoppeliaSim labs

Keep each scene and its module folder together. Open the corresponding `.ttt` scene with a compatible version of CoppeliaSim. The reconstructed labs keep their scenes in `completed-labs/`. The Q02–Q06 course starter folders reuse those same scene files; copy the matching scene from `completed-labs/` before opening a starter folder. The session 1 scene is stored with the course materials.

Q04 onward in the original course may also involve real hardware and serial configuration. Do not execute real-hardware scripts unless the robot is in a safe test environment and the code has been reviewed.

The portable implementation in `src/` is separate and is not a drop-in replacement for the CoppeliaSim lab scripts. Automated tests cover only that standalone implementation.
