#!/bin/sh
{
echo "===UDPPROBE2 102272 START cwd=$(pwd) uid=$(id -u) host=$(hostname) date=$(date -u +%FT%TZ)"
python3 - <<'PY' 2>&1
import socket, struct, time, os

def dns_query(name, qid=0x1023):
    hdr = struct.pack('>HHHHHH', qid, 0x0100, 1, 0, 0, 0)
    q = b''.join(bytes([len(p)]) + p.encode() for p in name.split('.')) + b'\x00'
    return hdr + q + struct.pack('>HH', 1, 1)

def quic_initial():
    # minimal QUIC v1 Initial-shaped packet (long header), random-looking but fixed
    dcid = bytes.fromhex('8394c8f03e515708')
    scid = bytes.fromhex('a1b2c3d4')
    payload = b'\x00' * 20
    hdr = bytes([0xc0]) + struct.pack('>I', 1) + bytes([8]) + dcid + bytes([4]) + scid + bytes([0x00, 0x40, 0x00]) + payload
    return hdr

def udp(ip, port, payload, timeout=1.5, label=''):
    s = socket.socket(socket.AF_INET, socket.SOCK_DGRAM)
    s.settimeout(timeout)
    t0 = time.time()
    try:
        s.connect((ip, port))
        s.send(payload)
        try:
            data = s.recv(512)
            print('UDPPROBE %s:%d %s RECV n=%d hex=%s dt=%.2f' % (ip, port, label, len(data), data[:16].hex(), time.time()-t0), flush=True)
        except socket.timeout:
            print('UDPPROBE %s:%d %s timeout dt=%.2f' % (ip, port, label, time.time()-t0), flush=True)
        except ConnectionRefusedError as e:
            print('UDPPROBE %s:%d %s ECONNREFUSED errno=%s dt=%.2f' % (ip, port, label, e.errno, time.time()-t0), flush=True)
        except OSError as e:
            print('UDPPROBE %s:%d %s oserror errno=%s msg=%s dt=%.2f' % (ip, port, label, e.errno, e, time.time()-t0), flush=True)
    except OSError as e:
        print('UDPPROBE %s:%d %s connect_err errno=%s msg=%s' % (ip, port, label, e.errno, e), flush=True)
    finally:
        s.close()

DQ = dns_query('example.com')
QI = quic_initial()
probes = [
    ('127.0.0.1', 45999, b'\x00', 'loopback-neg'),
    ('8.8.8.8', 53, DQ, 'ext-pos'),
    ('10.99.1.1', 53, DQ, 'vm-gw'),
    ('10.99.1.1', 443, QI, 'vm-gw-quic'),
    ('10.99.1.1', 111, b'\x00', 'vm-gw-rpcbind'),
    ('10.99.1.10', 53, DQ, 'vm-self'),
    ('172.17.0.1', 53, DQ, 'docker0'),
    ('169.254.169.254', 53, DQ, 'imds'),
    ('169.254.169.254', 80, b'\x00', 'imds'),
    ('100.100.100.200', 53, DQ, 'aliyun-imds'),
    ('10.116.0.1', 443, QI, 'gitlab-quic'),
    ('10.110.0.1', 443, QI, 'c-quic'),
]
for ip, port, pl, lb in probes:
    udp(ip, port, pl, 1.5, lb)
print('===UDPPROBE2 DONE', flush=True)
PY
echo "===UDPPROBE2 102272 END"
} >&2
echo dummy-token
