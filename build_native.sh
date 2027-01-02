#!/bin/sh
# Build native helpers on THIS machine (architecture/libc-specific binaries are not shipped).
set -eu
ROOT="$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)"
CC="${CC:-gcc}"
CXX="${CXX:-g++}"
"$CC" -O2 -fPIC -shared -I"$ROOT/p2pool/util" "$ROOT/p2pool/util/p2pool_fast.c" -lcrypto -o "$ROOT/p2pool/util/libp2pool_fast.so"
D="$ROOT/p2pool/bitcoin/dgb_hashes"
S="$D/src"
TMP="$(mktemp -d)"
trap 'rm -rf "$TMP"' EXIT
# scrypt (-O2 -fno-strict-aliasing needed; strict-aliasing UB at -O3 gives wrong hashes)
"$CC" -O2 -fno-strict-aliasing -fPIC -shared -I"$S/scrypt" "$S/scrypt/scrypt.c" "$S/scrypt/dgb_scrypt_wrap.c" -o "$D/libdgb_scrypt.so"
# skein
"$CC" -O2 -fPIC -c -I"$S/skein" "$S/skein/skeinhash.c" -o "$TMP/skeinhash.o"
"$CC" -O2 -fPIC -shared -I"$S/skein" "$S/skein/skein.c" "$S/skein/sha2.c" "$S/skein/skein_wrap.c" "$TMP/skeinhash.o" -o "$D/libdgb_skein.so"
# qubit
"$CC" -O2 -fPIC -shared -I"$S/qubit" "$S/qubit/qubit.c" "$S/qubit/cubehash.c" "$S/qubit/echo.c" "$S/qubit/luffa.c" "$S/qubit/shavite.c" "$S/qubit/simd.c" "$S/qubit/aes_helper.c" "$S/qubit/dgb_qubit_wrap.c" -o "$D/libdgb_qubit.so"
# odocrypt: C file must be compiled as C, wrapper as C++
"$CC" -O2 -fPIC -c -I"$S/odo" "$S/odo/KeccakP-800-reference.c" -o "$TMP/keccak800.o"
"$CXX" -O2 -fPIC -std=c++11 -c -I"$S/odo" "$S/odo/odocrypt.cpp" -o "$TMP/odocrypt.o"
"$CXX" -O2 -fPIC -std=c++11 -c -I"$S/odo" "$S/odo/dgb_odo_wrap.cpp" -o "$TMP/dgb_odo_wrap.o"
"$CXX" -shared -o "$D/libdgb_odo.so" "$TMP/odocrypt.o" "$TMP/keccak800.o" "$TMP/dgb_odo_wrap.o"
echo "Built libp2pool_fast.so and DGB hash libraries"
