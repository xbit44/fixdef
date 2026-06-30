@ECHO OFF
REM Generic FIXDEF v1.0 example.
REM Change paths and commands for the local BBS.

CD C:\BBS\NODE2\DROP

REM Create DORINFOx.DEF first.
FLASHDEF

REM Repair a missing or blank caller last name.
FIXDEF
IF ERRORLEVEL 1 GOTO FIXERR

REM Replace this line with the actual door command.
C:\BBS\DOORS\YT\YT.EXE C:\BBS\NODE2\DROP\DORINFO2.DEF
GOTO END

:FIXERR
ECHO FIXDEF failed. The door was not started.

:END
