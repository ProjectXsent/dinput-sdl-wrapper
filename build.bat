cmake -S . -B build -A Win32 -DPOP_FETCH_SDL3=OFF -DSDL3_DIR=./ThirdParty/SDL3-VC/cmake
cmake --build build --config Release
pause