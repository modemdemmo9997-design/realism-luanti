# Realism relay prototype

This is a small UDP relay for multiplayer experiments. It keeps only room membership, endpoint addresses and timeout/rate counters in memory. It does not persist world data, player names, inventories or packet payloads.

The app or a future Luanti integration must send `JOIN <room-code>\n` first. After the server replies `OK joined`, binary packets are forwarded to the other peers in that room. `LEAVE` removes the endpoint. The prototype allows up to eight peers per room, limits packets to 1,200 bytes, allows 120 packets per second per peer, and expires inactive peers after 30 seconds.

This protocol is not yet wired into the Luanti Android client. It is not an internet-ready production relay: it has no encryption, authentication, NAT traversal handshake, metrics, persistence, or abuse-reporting system. Do not expose it to untrusted users without adding those pieces.

## Test and run

```sh
cargo test --manifest-path relay/Cargo.toml
cargo run --manifest-path relay/Cargo.toml -- 0.0.0.0:39032
```

The current sandbox can run the Rust unit tests. Deploying an internet relay requires a host with a public UDP port, firewall rules, TLS or an authenticated protocol layer where appropriate, and operational monitoring.
