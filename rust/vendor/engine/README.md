# rustium-engine

The download engine behind Rustium Downloader: one download split across every internet connection the PC
has at once (home Wi-Fi plus a USB-tethered phone, for example).

## How it works

- **Networks** (`src/net`): adapters come from `GetAdaptersAddresses`. A network is an adapter
  that is up, has an IPv4 address and an IPv4 default gateway, and is not virtual (Hyper-V/WSL,
  VM host adapters, Wi-Fi Direct). VPN/tunnel adapters are used only when nothing else is.
  Tethered phones (Remote NDIS, Apple Mobile Device Ethernet, Bluetooth PAN, Android) are
  classified as `Phone`. The list is rescanned every 5 seconds; ids are adapter GUIDs.
- **Pinning** (`src/net/connector.rs`): every TCP socket gets `IP_UNICAST_IF` (or
  `IPV6_UNICAST_IF`) with the adapter's interface index before it binds and connects, so
  Windows sends it out that adapter even when another one has the better route metric. DNS is
  resolved by the engine and the addresses are raced (RFC 8305), over IPv6 too when the adapter
  has it. Connections go to hyper (HTTP/1.1 only, so connections are never multiplexed) with
  rustls on top.
- **Scheduling** (`src/download/sched.rs`): the file starts as one segment per connection
  (IDM-style; servers rate-limit request counts, so few large range requests beat many small
  ones). An idle connection splits the slowest remaining segment so both parts finish together
  given their speeds, or re-issues the tail of a connection that has gone quiet. Written bytes
  are tracked as a set of ranges, so a byte fetched twice by a race counts once.
- **Servers that push back**: a 429/503 while other connections are being served closes that
  connection and holds the network at the count the server accepts, trying one more each
  minute. `Retry-After` is honoured.
- **Resume**: data goes into `<name>.part` (sparse, preallocated) at its offsets; the written
  ranges are saved to `<name>.part.rustium` every 2 seconds and on pause or shutdown, so pause,
  restart and crash all resume. The list itself is `downloads.json` in the data folder, written
  atomically.

## Trying it

    cargo run -p rustium-engine --example get -- <url> [--dir <folder>]

prints the detected networks, then live progress with bytes and speed per network. Run it
again with the same URL after Ctrl+C and it resumes. Set `RUSTIUM_DEBUG=1` to log every
connection and error to stderr.

    cargo test -p rustium-engine -- --ignored --nocapture print_adapters

shows how this machine's adapters are classified.

## Credits

The design follows [Plexo](https://github.com/anmolkapil/plexo) (MIT licence), an Electron
download manager that also downloads over several networks at once. Plexo's
`deviceBinding.ts` and `routes.ts` showed the Windows `IP_UNICAST_IF` socket pinning and
per-network address racing, and its scheduler, probe, concurrency and saved-progress modules
informed the block scheduling, tail racing, range probing, refusal handling and resume rules.
This crate is an independent Rust implementation; no Plexo code is included.
