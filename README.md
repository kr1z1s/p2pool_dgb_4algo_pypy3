# p2pool DigiByte 4-algorithm (Python 3 / PyPy 3)

Python 3 port of the P2Pool share-chain mining pool engine for **DigiByte (DGB)** algorithms:

- SHA256d (`digibyte_sha`)
- Qubit (`digibyte_qub`)
- Skein (`digibyte_sk`)
- Odocrypt (`digibyte_odo`)

Each algorithm has its own DigiByte share chain (separate identifiers, genesis share version and ports), so they run as four independent pool processes against one synced `digibyted` daemon. The DigiByte **scrypt** V36 pool lives in the separate `p2pool_ltc_dgb_doge_pypy3` repository.

This repository is the cleaned initial revision of our DigiByte 4-algorithm pool code base. Runtime data (`data/`), node wallets and private deployment configuration are not included.

## Network profiles and ports

| Algorithm | `--net` | Sharechain P2P | Stratum / web | Share chain |
|---|---|---:|---:|---|
| SHA256d | `digibyte_sha` | 5026 | 5027 | V35 genesis |
| Qubit | `digibyte_qub` | 5022 | 5023 | V35 genesis |
| Skein | `digibyte_sk` | 5028 | 5029 | V34 genesis (legacy Skein chain) |
| Odocrypt | `digibyte_odo` | 5030 | 5031 | V35 genesis |

All profiles use the DigiByte parent network and require a DigiByte Core daemon supporting the relevant algorithms/softforks (tested with DigiByte Core v9.26.x).

## Requirements

- Linux with `gcc`/`g++`/`make` (native DGB hash libraries are built locally from bundled sources).
- **Python 3.10+**, with **PyPy 3.10** recommended (tested runtime: PyPy 3.10.16, Twisted 26.10.0).
- A fully synced `digibyted` node for mainnet.
- RPC credentials in `digibyte.conf` or passed as the final positional arguments.

### Install dependencies

```bash
sudo apt-get update
sudo apt-get install -y gcc make git libssl-dev pkg-config
# Install PyPy 3.10 (or use pypy3 >= Python 3.10)
pypy3 -m ensurepip
pypy3 -m pip install --upgrade pip
pypy3 -m pip install -r requirements.txt
pypy3 -m compileall -q p2pool
```

The vendored `SOAPpy`, `wstools` and `nattraverso` directories are used from the source tree.

## Native PoW libraries (build on your machine)

No precompiled `.so` libraries are shipped. All C/C++ sources for the DigiByte
hash libraries are **bundled** under `p2pool/bitcoin/dgb_hashes/src/`; no
external DigiByte Core source tree is required.

| Network | `--net` | PoW hash | Library |
|---|---|---|---|
| DigiByte SHA256d | `digibyte_sha` | SHA-256d (pure Python `data.hash256`) | none |
| DigiByte Qubit | `digibyte_qub` | Qubit | `p2pool/bitcoin/dgb_hashes/libdgb_qubit.so` |
| DigiByte Skein | `digibyte_sk` | Skein | `p2pool/bitcoin/dgb_hashes/libdgb_skein.so` |
| DigiByte Odocrypt | `digibyte_odo` | Odocrypt | `p2pool/bitcoin/dgb_hashes/libdgb_odo.so` |
| DigiByte scrypt (shared helper) | — | scrypt | `p2pool/bitcoin/dgb_hashes/libdgb_scrypt.so` |

Build on your machine from the repository root:

```bash
./build_native.sh
```

This compiles `p2pool/util/libp2pool_fast.so` and the four DGB libraries
(`libdgb_scrypt.so`, `libdgb_qubit.so`, `libdgb_skein.so`, `libdgb_odo.so`).
`scrypt` is compiled with `-O2 -fno-strict-aliasing` (strict-aliasing UB at
`-O3` produces wrong hashes). Requirements: `gcc`, `g++`, `make`,
`libssl-dev`. Outputs are git-ignored and must be rebuilt per
architecture/libc. Details and manual commands:
[`p2pool/bitcoin/dgb_hashes/README.md`](p2pool/bitcoin/dgb_hashes/README.md).

## Daemon configuration

`~/.digibyte/digibyte.conf` (or a config path passed with `--bitcoind-config-path`):

```ini
server=1
rpcuser=poolrpc
rpcpassword=change-this-to-a-long-random-password
rpcbind=127.0.0.1
rpcallowip=127.0.0.1
# DigiByte Core mainnet defaults: RPC 14022, P2P 12024
```

Start the daemon and verify sync:

```bash
digibyted -daemon
digibyte-cli getblockchaininfo
```

> Do not expose the daemon RPC port to the internet.

## Running the four pools

Use one `--datadir` per algorithm and do not reuse ports. All four process files can run on the same host.

### SHA256d

```bash
pypy3 run_p2pool.py \
  --net digibyte_sha \
  -a DYourDigiBytePayoutAddress \
  --give-author 0 --fee 1 --no-bugreport --disable-upnp \
  --datadir /var/lib/p2pool-dgb-sha \
  --bitcoind-config-path /home/pool/.digibyte/digibyte.conf \
  --p2pool-port 5026 --worker-port 0.0.0.0:5027
```

### Qubit

```bash
pypy3 run_p2pool.py \
  --net digibyte_qub \
  -a DYourDigiBytePayoutAddress \
  --give-author 0 --fee 1 --no-bugreport --disable-upnp \
  --datadir /var/lib/p2pool-dgb-qub \
  --bitcoind-config-path /home/pool/.digibyte/digibyte.conf \
  --p2pool-port 5022 --worker-port 0.0.0.0:5023
```

### Skein

```bash
pypy3 run_p2pool.py \
  --net digibyte_sk \
  -a DYourDigiBytePayoutAddress \
  --give-author 0 --fee 1 --no-bugreport --disable-upnp \
  --datadir /var/lib/p2pool-dgb-sk \
  --bitcoind-config-path /home/pool/.digibyte/digibyte.conf \
  --p2pool-port 5028 --worker-port 0.0.0.0:5029
```

The Skein pool uses the legacy v34 share chain (`GENESIS_SHARE_VERSION = 34` in `p2pool/networks/digibyte_sk.py`); keep its `data/` share-chain history and peers compatible with that chain.

### Odocrypt

```bash
pypy3 run_p2pool.py \
  --net digibyte_odo \
  -a DYourDigiBytePayoutAddress \
  --give-author 0 --fee 1 --no-bugreport --disable-upnp \
  --datadir /var/lib/p2pool-dgb-odo \
  --bitcoind-config-path /home/pool/.digibyte/digibyte.conf \
  --p2pool-port 5030 --worker-port 0.0.0.0:5031
```

## Mining

Point the miner for the matching algorithm at the corresponding Stratum port:

- SHA256d: `stratum+tcp://YOUR_HOST:5027`
- Qubit: `stratum+tcp://YOUR_HOST:5023`
- Skein: `stratum+tcp://YOUR_HOST:5029`
- Odocrypt: `stratum+tcp://YOUR_HOST:5031`

Use your DigiByte payout address (`D...`) as the Stratum username, optionally with a `.worker` suffix (for example `DYourAddress.rig1`). Password can be any value (`x`).

The c2pool web dashboard/API is served on the same worker port (`http://YOUR_HOST:5027/static/dashboard.html`, `:5023/`, `:5029/`, `:5031/`); JSON endpoints include `/local_stats`, `/global_stats`, `/stratum_stats`, `/merged_stats`.

To connect a private share-chain peer, add `-n OTHER_HOST:PORT` using the algorithm's P2P port (5026, 5022, 5028 or 5030).

## Running as a service

Create one `systemd` unit per algorithm (or use `screen`/`tmux`). Example for SHA256d:

```ini
[Unit]
Description=P2Pool DigiByte SHA256d
After=network-online.target
Wants=network-online.target

[Service]
User=p2pool
Group=p2pool
WorkingDirectory=/opt/p2pool-dgb-sha
ExecStart=/usr/local/bin/pypy3 run_p2pool.py --net digibyte_sha -a DYourDigiBytePayoutAddress --give-author 0 --fee 1 --no-bugreport --disable-upnp --datadir /var/lib/p2pool-dgb-sha --bitcoind-config-path /home/pool/.digibyte/digibyte.conf --p2pool-port 5026 --worker-port 0.0.0.0:5027
Restart=on-failure
RestartSec=10
LimitNOFILE=65536

[Install]
WantedBy=multi-user.target
```

Repeat with the corresponding `--net`, datadir, ports and unit name for `dgb-qub`, `dgb-sk` and `dgb-odo`.

## Command-line options

Run `pypy3 run_p2pool.py --help` for the full list. Common options:

- `--net NET` — `digibyte_sha`, `digibyte_qub`, `digibyte_sk` or `digibyte_odo`.
- `-a, --address ADDRESS` — DigiByte payout address.
- `--datadir DIR` — share-chain and log directory.
- `--bitcoind-config-path FILE`, `--bitcoind-address HOST`, `--bitcoind-rpc-port PORT`, `--bitcoind-p2p-port PORT` — daemon connection settings.
- `--p2pool-port PORT`, `-n/--p2pool-node ADDR[:PORT]` — share-chain P2P.
- `--worker-port [ADDR:]PORT` — Stratum/web listener.
- `--fee PERCENT`, `--give-author PERCENT` — operator fee / upstream donation.
- `--coinbtext TEXT` — optional coinbase tag.
- `--merged URL` — optional standard P2Pool merged-mining RPC URL (`getauxblock`-compatible).
- `--disable-upnp`, `--no-bugreport`, `--debug`, `--logfile FILE`.

## Layout

- `run_p2pool.py` — entry point.
- `p2pool/networks/digibyte_{sha,qub,sk,odo}.py` — share-chain profiles for the four algorithms.
- `p2pool/bitcoin/networks/digibyte_*.py` — DigiByte parent network parameters.
- `p2pool/bitcoin/stratum.py` — Stratum server (including `clean_jobs` work-change handling).
- `p2pool/bitcoin/dgb_pow.py` — DigiByte algorithm dispatch helpers.
- `p2pool/data.py`, `work.py`, `node.py`, `web.py`, `web_ext.py`, `p2pool/bitcoin/` — shared engine.
- `p2pool/test/` — compatibility/unit tests.
- `web-static/` — c2pool dashboard interface (the only bundled web interface).
- `conf/`, `dev/`, `SOAPpy/`, `wstools/`, `nattraverso/` — upstream P2Pool support files.

## Notes

- The four pools have separate share chains; a miner must use the pool and port matching its algorithm.
- Do not run two algorithms with the same `--datadir`.
- The DigiByte scrypt pool uses a different V36 engine and DOGE merged-mining adapter; see the `p2pool_ltc_dgb_doge_pypy3` repository.

## Security notes

- Bind daemon RPC to localhost and protect `digibyte.conf` (`chmod 600`).
- Run p2pool as a dedicated non-root user.
- Firewall only the Stratum/P2P ports you actually need; never expose the daemon RPC port.

## License

The original P2Pool code is distributed under the GNU General Public License v3 (see `COPYING`). Python 3/PyPy port and DigiByte algorithm additions follow the same license.
## Credits

Original P2Pool was created by **forrestv**. Significant contributions and maintenance were made by **veqtrus**, **Robert LeBlanc** and **jtoomim**. Thanks to **frstrtr** for the P2Pool work and for **c2pool**; the c2pool dashboard/API interface and V36-compatible share formats are used in this repository. Thanks also to all upstream P2Pool, c2pool and miner-software contributors.


## What is different from the original P2Pool pools

Python 3 / PyPy 3 port of the P2Pool engine for four DigiByte algorithms (SHA256d, Qubit, Skein, Odocrypt), with one source tree and separate share-chain profiles. Main differences from the upstream Python 2 P2Pool trees:

- **Fast block-template parsing and low-latency work generation**: modern `getblocktemplate` responses with transaction dictionaries are consumed directly as raw dicts (no Python transaction unpack/re-serialization on the hot path); transaction-id hashes are cached in `txidcache` (rolling 30-minute cache), and parsed template/transaction maps are cached per work template (`_template_cache` in `work.py`) so repeated miner requests and new work do not rebuild the full transaction map each time (with optional native `fastcrypto` merkle acceleration in the Bitcoin-family trees). Together with low-latency stratum socket handling and fresh-work keepalive, this reduces work-generation latency, stale/DOA shares and orphan blocks.
- **Python 3 / PyPy 3**: full engine port with Python 3.10/PyPy compatibility and algorithm-specific PoW support (`dgb_pow.py`) for SHA256d, Qubit, Skein and Odocrypt.
- **Four DigiByte share chains in one tree**: `digibyte_sha`, `digibyte_qub`, `digibyte_sk` (legacy v34 share chain) and `digibyte_odo` profiles, each with its own ports, genesis share version and share type. DigiByte scrypt V36 is maintained in the separate LTC/DGB/DOGE repository.
- **Stratum/ASIC improvements**: `clean_jobs` is sent only when parent work changes (fixes hashrate drops with Avalon and other ASICs on frequent share updates), accepted-only vardiff, idle downshift with floor, lower-only `suggest_difficulty`, keepalive refresh and integer difficulty formatting.
- **Share-validation and protocol fixes**: network-aware minimum protocol version for the legacy v34 Skein chain, V35 share support for the other algorithms, SegWit/softfork checks, and GBT/dict transaction compatibility.
- **c2pool-compatible web/API**: c2pool dashboard in `web-static`; c2pool-compatible API endpoints (`/api/pools`, `/api/node_topology`, `/sharechain/*`, `/merged_stats`, `/pplns`, `/v36_status`, `/best_share`, `/node_info`) and low-height stats fallback; `/recent_blocks` includes the miner address.
- **Standard merged-mining interface**: optional `--merged` public `getauxblock` support is retained as in upstream P2Pool; no operator-specific extensions are included.
- **Bootstrap list**: includes our four public nodes (`p2p-spb.xyz`, `ekb.p2p-spb.xyz`, `usa.p2p-spb.xyz`, `rov.p2p-spb.xyz`) in every DGB algorithm profile. c2pool does not run share chains for these four algorithms, so only relevant public seeds are listed.
