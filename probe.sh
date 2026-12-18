#!/bin/sh
{
echo "===UDPPROBE 102272 START cwd=$(pwd) uid=$(id -u) host=$(hostname) date=$(date -u +%FT%TZ)"
echo "--- /etc/resolv.conf"
cat /etc/resolv.conf 2>&1
echo "--- /proc/net/route"
cat /proc/net/route 2>&1
echo "--- /proc/net/udp"
cat /proc/net/udp 2>&1
echo "--- /proc/net/udp6"
cat /proc/net/udp6 2>&1
echo "--- python3"
command -v python3 || echo NO_PY3
python3 - <<'PY' 2>&1
import socket, struct, time

def dns_query(name, qid=0x1022):
    hdr = struct.pack('>HHHHHH', qid, 0x0100, 1, 0, 0, 0)
    q = b''.join(bytes([len(p)]) + p.encode() for p in name.split('.')) + b'\x00'
    return hdr + q + struct.pack('>HH', 1, 1)

def udp(ip, port, payload, timeout=1.5):
    s = socket.socket(socket.AF_INET, socket.SOCK_DGRAM)
    s.settimeout(timeout)
    t0 = time.time()
    try:
        s.connect((ip, port))
        s.send(payload)
        try:
            data = s.recv(512)
            print('UDPPROBE %s:%d RECV n=%d hex=%s dt=%.2f' % (ip, port, len(data), data[:16].hex(), time.time()-t0), flush=True)
        except socket.timeout:
            print('UDPPROBE %s:%d timeout dt=%.2f' % (ip, port, time.time()-t0), flush=True)
        except ConnectionRefusedError as e:
            print('UDPPROBE %s:%d ECONNREFUSED errno=%s dt=%.2f' % (ip, port, e.errno, time.time()-t0), flush=True)
        except OSError as e:
            print('UDPPROBE %s:%d oserror errno=%s msg=%s dt=%.2f' % (ip, port, e.errno, e, time.time()-t0), flush=True)
    except OSError as e:
        print('UDPPROBE %s:%d connect_err errno=%s msg=%s' % (ip, port, e.errno, e), flush=True)
    finally:
        s.close()

for name in ['gitlab.sfsec.pub','c.sfsec.pub','metadata.google.internal','github.com','raw.githubusercontent.com']:
    t0 = time.time()
    try:
        infos = socket.getaddrinfo(name, None, socket.AF_INET, socket.SOCK_STREAM)
        ips = sorted({i[4][0] for i in infos})
        print('DNS %s OK %s dt=%.2f' % (name, ips, time.time()-t0), flush=True)
    except Exception as e:
        print('DNS %s FAIL %r dt=%.2f' % (name, e, time.time()-t0), flush=True)

DQ = dns_query('example.com')
probes = [
    ('127.0.0.1', 45999, b'\x00'),
    ('8.8.8.8', 53, DQ),
    ('1.1.1.1', 53, DQ),
    ('10.116.0.1', 53, DQ),
    ('10.116.0.1', 443, b'\x00'),
    ('10.116.0.1', 8332, b'\x00'),
    ('10.110.0.1', 53, DQ),
    ('10.110.0.1', 443, b'\x00'),
    ('10.43.169.12', 53, DQ),
    ('10.43.169.12', 443, b'\x00'),
    ('10.43.169.12', 8332, b'\x00'),
    ('10.43.0.10', 53, DQ),
]
seen = {(p[0], p[1]) for p in probes}
try:
    for line in open('/etc/resolv.conf'):
        if line.startswith('nameserver'):
            n = line.split()[1]
            if (n, 53) not in seen:
                probes.append((n, 53, DQ)); seen.add((n, 53))
except Exception as e:
    print('resolv_parse_err', e, flush=True)

for ip, port, pl in probes:
    udp(ip, port, pl)
print('===UDPPROBE DONE', flush=True)
PY
echo "===UDPPROBE 102272 END"
} >&2
echo dummy-token
