# Architecture review 7: pin C6 CO5300 display fix

Dependency-only change: C6 board package `esp32c6` rev updated from 26f6a7c
to d466769 (CO5300 RAMWR/WRMC fix), `package.lock` regenerated. No board logic
changed. BSP gates: test 15/15, check ok, lint 0.
