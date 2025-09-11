#!/usr/bin/env bash

set -euo pipefail

cd ~ 

sudo apt-get update
sudo apt-get install -y git build-essential cmake

git clone https://github.com/Livox-SDK/Livox-SDK.git
cd Livox-SDK

#Fix SDK to workt with Ubuntu 24.0
grep -q '^#include <memory>$' sdk_core/src/base/thread_base.h || \
  sed -i '/#include "noncopyable.h"/a #include <memory>' sdk_core/src/base/thread_base.h
grep -q '^#include <memory>$' sdk_core/src/base/thread_base.cpp || \
  sed -i '/#include "thread_base.h"/a #include <memory>' sdk_core/src/base/thread_base.cpp
grep -R --line-number -E 'Werror|Wno-c\+\+11-long-long' sdk_core || true
sed -i 's/-Werror//g' sdk_core/CMakeLists.txt || true
sed -i 's/-Wno-c++11-long-long//g' sdk_core/CMakeLists.txt || true
sed -i 's/add_compile_options(.*-Werror.*)/#/g' sdk_core/CMakeLists.txt || true
sed -i 's/add_definitions( *-Werror *)/ /g' sdk_core/CMakeLists.txt || true
sed -i 's/-Werror//g' CMakeLists.txt || true
sed -i 's/-Wno-c++11-long-long//g' CMakeLists.txt || true
sed -i 's/add_compile_options(.*-Werror.*)/#/g' CMakeLists.txt || true
sed -i 's/add_definitions( *-Werror *)/ /g' CMakeLists.txt || true

mkdir build && cd build
cmake .. \
  -DCMAKE_CXX_STANDARD=14 \
  -DCMAKE_CXX_STANDARD_REQUIRED=ON \
  -DCMAKE_CXX_EXTENSIONS=OFF \
  -DCMAKE_C_FLAGS="-Wno-error" \
  -DCMAKE_CXX_FLAGS="-Wno-error -Wno-c++20-compat"
make -j"$(nproc)"
sudo make install
cd ~
echo "Livox-SDK installed successfully"