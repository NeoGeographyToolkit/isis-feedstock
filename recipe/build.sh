#!/bin/bash

mkdir -p build
cd build
export ISISROOT=$(pwd) # very important for the build
# ASP: do NOT override PREFIX. conda-build sets $PREFIX to the host staging
# dir (_h_env) that gets PACKAGED. The old `export PREFIX=$CONDA_PREFIX`
# redirected `ninja install` to the build env, leaving the packaged host
# prefix EMPTY (a 14 KB isis package). Use conda-build's $PREFIX for install,
# and $PREFIX (host) for include dirs.
echo PREFIX=$PREFIX
cmake                                                 \
    ../isis                                           \
    -GNinja                                           \
    -DJP2KFLAG=OFF                                    \
    -Dpybindings=OFF                                  \
    -DbuildDocs=OFF                                   \
    -DbuildTests=OFF                                  \
    -DbuildCoverage=OFF                               \
    -DBUILD_CORE_TESTS=OFF                            \
    -DSENSOR_UTILITIES_BUILD_TESTS=OFF                \
    -DCMAKE_BUILD_TYPE=Release                        \
    -DNN_INCLUDE_DIR=$PREFIX/include                  \
    -DCMAKE_INSTALL_PREFIX=${PREFIX}                  \
    -DOPENCV_INCLUDE_DIR:PATH=$PREFIX/include/opencv4 \
    -DCMAKE_OSX_DEPLOYMENT_TARGET=11.0                \
    -DCMAKE_CXX_FLAGS="-I$PREFIX/include -Wno-error -Wno-deprecated-builtins"
# Respect conda-build's CPU_COUNT so memory-limited hosts (e.g. the
# linux-aarch64 docker VM) do not OOM with one g++ per core.
ninja -j ${CPU_COUNT:-4} install


# Set ISISROOT on environment activation, as ISIS PR 6180 does in the USGS ISIS
# recipe (recipe/build.sh there). Not in the isis build of the ASP 3.8.0
# release, which is why stereo-pipeline ships the same hook for now.
mkdir -p "$PREFIX/etc/conda/activate.d" "$PREFIX/etc/conda/deactivate.d"
cat > "$PREFIX/etc/conda/activate.d/isisroot.sh" <<'EOS'
#!/usr/bin/env sh
export ISISROOT=$CONDA_PREFIX
EOS
cat > "$PREFIX/etc/conda/deactivate.d/isisroot.sh" <<'EOS'
#!/usr/bin/env sh
unset ISISROOT
EOS
cat > "$PREFIX/etc/conda/activate.d/isisroot.csh" <<'EOS'
#!/usr/bin/env csh
setenv ISISROOT $CONDA_PREFIX
EOS
cat > "$PREFIX/etc/conda/deactivate.d/isisroot.csh" <<'EOS'
#!/usr/bin/env csh
unsetenv ISISROOT
EOS
cat > "$PREFIX/etc/conda/activate.d/isisroot.fish" <<'EOS'
#!/usr/bin/env fish
set -gx ISISROOT $CONDA_PREFIX
EOS
cat > "$PREFIX/etc/conda/deactivate.d/isisroot.fish" <<'EOS'
#!/usr/bin/env fish
set -e ISISROOT
EOS
