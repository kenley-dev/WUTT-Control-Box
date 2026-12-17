Control Box Assembly

FASTEST: File > Open "Control Box Assembly.STEP" in SOLIDWORKS. It opens as an assembly with the case
and all 10 components in place (the case in it is rebuilt from KOAH_base's exact geometry).

NATIVE FILES (uses your original KOAH_base.SLDPRT, which is only opened, never saved):
1. Unzip into a new folder and copy KOAH_base.SLDPRT into it.
2. Tools > Macro > New, save the macro in that folder.
3. VBA editor: File > Import File > "Build Control Box Assembly.bas", run "main".
   If asked to run Import Diagnostics, click No.
4. You get the .SLDPRT parts and "Control Box Assembly.SLDASM" in that folder.

Layout: left wall = I/O side (AC in, tether, cameras, keyboard/mouse, HDMI out).
Suggested vents: intake low on the left wall, exhaust on the right wall near the power supply fan.
