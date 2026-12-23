# Local verification

Executed with the Lua 5.4 command-line interpreter:

```text
lua5.4 tests/test.lua
lua5.4 examples/demo.lua
```

```text
PASS protocol parse and validation
PASS GO completes and zero-distance turn
PASS temporary obstacle clears
PASS obstacle timeout reports remaining distance
PASS HALT stops motion and scan
PASS LIDAR scan RESUME and return to zero
PASS path follower success and partial movement
PASS reverse path restores planar pose and heading
PASS alternate route after successful reversal
PASS failed recovery does not attempt alternate route
PASS main success avoids alternate route
11 tests passed
main: KO 3 10
reverse: OK
alternative: OK
Navigation: OK
```

Scope: deterministic standalone logic, not CoppeliaSim or hardware. No claim is made about original coursework completion or real-world performance. GitHub Actions is configured to run the same standalone tests and demo.
