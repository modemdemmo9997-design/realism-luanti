// Realism relay prototype
// Copyright (c) 2026 G_32
// SPDX-License-Identifier: GPL-3.0-only
//
// This relay stores only room membership and endpoint timestamps in memory.
// It does not persist worlds, player names, inventories or packet payloads.

use std::collections::HashMap;
use std::env;
use std::io;
use std::net::{SocketAddr, UdpSocket};
use std::time::{Duration, Instant};

const MAX_PACKET: usize = 1200;
const MAX_ROOM_LEN: usize = 32;
const MAX_PEERS_PER_ROOM: usize = 8;
const PEER_TIMEOUT: Duration = Duration::from_secs(30);
const RATE_WINDOW: Duration = Duration::from_secs(1);
const MAX_PACKETS_PER_WINDOW: u32 = 120;

#[derive(Debug)]
struct Peer {
    last_seen: Instant,
    window_start: Instant,
    packet_count: u32,
}

#[derive(Debug, Default)]
struct Room {
    peers: HashMap<SocketAddr, Peer>,
}

fn valid_room(room: &str) -> bool {
    !room.is_empty()
        && room.len() <= MAX_ROOM_LEN
        && room
            .bytes()
            .all(|b| b.is_ascii_alphanumeric() || b == b'-' || b == b'_')
}

fn join_room(rooms: &mut HashMap<String, Room>, room_name: &str, addr: SocketAddr, now: Instant) -> bool {
    if !valid_room(room_name) {
        return false;
    }
    let room = rooms.entry(room_name.to_owned()).or_default();
    if !room.peers.contains_key(&addr) && room.peers.len() >= MAX_PEERS_PER_ROOM {
        return false;
    }
    room.peers.insert(
        addr,
        Peer {
            last_seen: now,
            window_start: now,
            packet_count: 0,
        },
    );
    true
}

fn find_room_mut(rooms: &mut HashMap<String, Room>, addr: SocketAddr, now: Instant) -> Option<&mut Room> {
    for room in rooms.values_mut() {
        if let Some(peer) = room.peers.get_mut(&addr) {
            peer.last_seen = now;
            return Some(room);
        }
    }
    None
}

fn prune_rooms(rooms: &mut HashMap<String, Room>, now: Instant) {
    rooms.retain(|_, room| {
        room.peers.retain(|_, peer| now.duration_since(peer.last_seen) <= PEER_TIMEOUT);
        !room.peers.is_empty()
    });
}

fn relay(socket: &UdpSocket) -> io::Result<()> {
    let mut rooms: HashMap<String, Room> = HashMap::new();
    let mut buf = [0u8; MAX_PACKET + 1];
    socket.set_read_timeout(Some(Duration::from_secs(1)))?;

    loop {
        let now = Instant::now();
        prune_rooms(&mut rooms, now);
        let (size, addr) = match socket.recv_from(&mut buf) {
            Ok(result) => result,
            Err(error) if error.kind() == io::ErrorKind::WouldBlock || error.kind() == io::ErrorKind::TimedOut => continue,
            Err(error) => return Err(error),
        };
        if size > MAX_PACKET {
            let _ = socket.send_to(b"ERR packet-too-large\n", addr);
            continue;
        }

        let packet = &buf[..size];
        if let Some(room_name) = packet.strip_prefix(b"JOIN ") {
            let room_name = std::str::from_utf8(room_name)
                .unwrap_or("")
                .trim_end_matches(['\n', '\r']);
            let response = if join_room(&mut rooms, room_name, addr, now) {
                b"OK joined\n".as_slice()
            } else {
                b"ERR invalid-or-full-room\n".as_slice()
            };
            let _ = socket.send_to(response, addr);
            continue;
        }
        if packet == b"LEAVE\n" || packet == b"LEAVE" {
            for room in rooms.values_mut() {
                room.peers.remove(&addr);
            }
            continue;
        }

        let Some(room) = find_room_mut(&mut rooms, addr, now) else {
            let _ = socket.send_to(b"ERR join-first\n", addr);
            continue;
        };
        let peer = room.peers.get_mut(&addr).expect("sender was found");
        if now.duration_since(peer.window_start) >= RATE_WINDOW {
            peer.window_start = now;
            peer.packet_count = 0;
        }
        if peer.packet_count >= MAX_PACKETS_PER_WINDOW {
            let _ = socket.send_to(b"ERR rate-limit\n", addr);
            continue;
        }
        peer.packet_count += 1;

        let destinations: Vec<SocketAddr> = room.peers.keys().copied().filter(|peer| *peer != addr).collect();
        for destination in destinations {
            let _ = socket.send_to(packet, destination);
        }
    }
}

fn main() -> io::Result<()> {
    let bind = env::args().nth(1).unwrap_or_else(|| "0.0.0.0:39032".to_owned());
    let socket = UdpSocket::bind(&bind)?;
    eprintln!("realism-relay listening on {bind}; packet_limit={MAX_PACKET} timeout={}s", PEER_TIMEOUT.as_secs());
    relay(&socket)
}

#[cfg(test)]
mod tests {
    use super::*;
    use std::net::{IpAddr, Ipv4Addr};

    fn addr(port: u16) -> SocketAddr {
        SocketAddr::new(IpAddr::V4(Ipv4Addr::LOCALHOST), port)
    }

    #[test]
    fn room_names_are_bounded_and_safe() {
        assert!(valid_room("abc-123_X"));
        assert!(!valid_room(""));
        assert!(!valid_room("room with spaces"));
        assert!(!valid_room(&"a".repeat(MAX_ROOM_LEN + 1)));
    }

    #[test]
    fn rooms_limit_peers() {
        let now = Instant::now();
        let mut rooms = HashMap::new();
        assert!(join_room(&mut rooms, "test", addr(1), now));
        for port in 2..=(MAX_PEERS_PER_ROOM as u16) {
            assert!(join_room(&mut rooms, "test", addr(port), now));
        }
        assert!(!join_room(&mut rooms, "test", addr(99), now));
    }

    #[test]
    fn stale_peers_are_removed() {
        let old = Instant::now() - PEER_TIMEOUT - Duration::from_secs(1);
        let mut rooms = HashMap::new();
        assert!(join_room(&mut rooms, "test", addr(1), old));
        prune_rooms(&mut rooms, Instant::now());
        assert!(rooms.is_empty());
    }
}
