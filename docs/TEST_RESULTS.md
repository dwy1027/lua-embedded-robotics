# Local verification

Executed using the installed Lua 5.4 shared library, loading the Lua scripts through its C API because the `lua` command-line executable was not installed in the packaging environment.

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

Scope: deterministic standalone logic, not CoppeliaSim or hardware. No claim is made about original coursework completion or real-world performance. GitHub Actions provides automated verification of the standalone implementation.
