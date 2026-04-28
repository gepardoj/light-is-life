if not exist "build" mkdir build
odin build . -subsystem:windows
move /y "light-is-life.exe" "build/light-is-life.exe"
xcopy /y /e /i "assets" "build/assets"