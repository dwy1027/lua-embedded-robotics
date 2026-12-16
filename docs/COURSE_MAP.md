# Course map and original materials

The course consists of six laboratory sessions covering robot simulation, embedded control, sensor processing and layered navigation.

| Session | Original folder | Scope documented in the guide | Archive status |
| --- | --- | --- | --- |
| 1 | `S1_Material_adicional` | bubbleRob model, proximity sensing, vision, UABotet drivers | Supplied scripts and scene |
| 2 | `Q02` | GO, HALT, obstacle stop and timeout; Lua state machines | Two starter scenes and code directories; unfinished functions |
| 3 | `Q03` | Three-angle scan and full LIDAR/RESUME/HALT | Starter scene and Lua files; incomplete states |
| 4 | `Q04` | Bluetooth/COM link, manual commands, basic and continuous following | Three variants; incomplete path-follower sections |
| 5 | `Q05` | L1 reports OK/KO, elementary L2 navigator | Q05_P2 only; Q05_P1 separate submission not supplied |
| 6 | `Q06` | ASM reverse path; optional alternative route | Q06_P3 only; navigator explicitly contains unfinished sections; Q06_P4 not supplied |

## Reproduction with the original course environment

The course archive includes the original CoppeliaSim `.ttt` scenes and the adjacent Lua module directories. Keep each scene and its module folder together. Open the corresponding scene using a compatible version of CoppeliaSim. For Q02, the guide also describes testing in ZeroBrane. Q04 onward may require real hardware and course-specific serial configuration. Do not execute real-hardware scripts unless the robot is in a safe test environment and the code has been completed and reviewed.

The original course archives are not proof of completed assignments: multiple files contain explicit placeholders. The new portable implementation in `src/` is separate and is not a drop-in replacement for the course scripts. No recordings or completed optional variants were provided.
