# DigiByte native hash libraries

`p2pool/bitcoin/dgb_pow.py` loads the shared libraries in this directory with
ctypes:

| Network | `--net` | PoW | Library |
|---|---|---|---|
| DigiByte SHA256d | `digibyte_sha` | SHA-256d | none (Python `data.hash256`) |
| DigiByte Qubit | `digibyte_qub` | Qubit | `libdgb_qubit.so` |
| DigiByte Skein | `digibyte_sk` | Skein | `libdgb_skein.so` |
| DigiByte Odocrypt | `digibyte_odo` | Odocrypt | `libdgb_odo.so` |
| DigiByte scrypt (shared helper) | — | scrypt | `libdgb_scrypt.so` |

All C/C++ sources are **bundled** under `src/` in this directory; no external
DigiByte Core source tree is required. `build_native.sh` builds these four
libraries plus the optional `p2pool/util/libp2pool_fast.so` helper.

## Build on your machine

From the repository root:

```bash
./build_native.sh
```

Outputs:

```text
p2pool/bitcoin/dgb_hashes/libdgb_scrypt.so
p2pool/bitcoin/dgb_hashes/libdgb_qubit.so
p2pool/bitcoin/dgb_hashes/libdgb_skein.so
p2pool/bitcoin/dgb_hashes/libdgb_odo.so
p2pool/util/libp2pool_fast.so
```

Requirements: `gcc`, `g++`, `make`, OpenSSL headers (`libssl-dev`).
`*.so` files are architecture/libc-specific and are not committed.

### Manual commands

```bash
# scrypt (MUST use -O2 -fno-strict-aliasing; -O3 breaks the hash)
gcc -O2 -fno-strict-aliasing -fPIC -shared -Isrc/scrypt \
    src/scrypt/scrypt.c src/scrypt/dgb_scrypt_wrap.c \
    -o libdgb_scrypt.so

# skein
gcc -O2 -fPIC -c -Isrc/skein src/skein/skeinhash.c -o /tmp/skeinhash.o
gcc -O2 -fPIC -shared -Isrc/skein src/skein/skein.c src/skein/sha2.c \
    src/skein/skein_wrap.c /tmp/skeinhash.o -o libdgb_skein.so

# qubit
gcc -O2 -fPIC -shared -Isrc/qubit \
    src/qubit/qubit.c src/qubit/cubehash.c src/qubit/echo.c \
    src/qubit/luffa.c src/qubit/shavite.c src/qubit/simd.c \
    src/qubit/aes_helper.c src/qubit/dgb_qubit_wrap.c \
    -o libdgb_qubit.so

# odocrypt: C source must be compiled as C, wrapper as C++
gcc -O2 -fPIC -c -Isrc/odo src/odo/KeccakP-800-reference.c -o /tmp/keccak800.o
g++ -O2 -fPIC -std=c++11 -c -Isrc/odo src/odo/odocrypt.cpp -o /tmp/odocrypt.o
g++ -O2 -fPIC -std=c++11 -c -Isrc/odo src/odo/dgb_odo_wrap.cpp -o /tmp/dgb_odo_wrap.o
g++ -shared -o libdgb_odo.so /tmp/odocrypt.o /tmp/keccak800.o /tmp/dgb_odo_wrap.o
```

The scrypt helper is kept for the shared `dgb_pow.py` module; the four
non-scrypt networks above do not call it. The DGB scrypt pool lives in the
`p2pool_ltc_dgb_doge_pypy3` repository.
