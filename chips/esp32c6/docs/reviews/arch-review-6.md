# Architecture review 6: CO5300 QSPI pixel command fix

Fresh Haiku 5.5 review: APPROVE WITH NOTES. Read `co5300.blood` 1-107 and
`drivers/lcd.blood` 1-229. Confirmed color word 0x32003C00, CASET/PASET ->
RAMWR 0x2C -> WRMC pixel burst order, window math, and pixel phase.
Low header doc wording fixed. Tests 11/11, check ok, lint 0.
Hardware solid red/green probe flashed; visual confirmation pending user.
