# Benchmarks

## Summary

### Speed

![](./res/upload-speed.png)
![](./res/download-speed.png)

### CPU usage

![](./res/upload-cpu.png)
![](./res/download-cpu.png)

### Memory usage

![](./res/upload-mem.png)
![](./res/download-mem.png)

## Hardware/Software

CPU: AMD Ryzen 9 7950X 16-Core Processor (Max 5.9GHz)

OS: Ubuntu 26.04.1 LTS (Linux 7.3.7-arch1-1)

Iperf3: 3.20

Date: 2026-12-09

Results: best throughput of 10 runs per test

### Socks5 server

Version: 2.14.0 (7cbd057)

```yaml
main:
  workers: 16
  port: 1080
  listen-address: '192.168.1.1'
```

### Topology

```
Namespace host                         Namespace guest
eth0:  192.168.0.8 (dummy)
veth0: 192.168.1.1                     veth1: 192.168.1.2
socks5 server(listen on: 192.168.1.1)  tun2socks(connect to: 192.168.1.1)
iperf3 server(listen on: 192.168.0.8)  iperf3 client(connect to: 192.168.0.8)
```

### MTU

eth0/veth0/veth1: 1500

tun0: 8500

### Reproduce

```bash
scripts/benchmark.sh all
```

## hev-socks5-tunnel

Version: 2.21.0 (74a76b9)

Command:

```bash
# Multi-queue on, 1 process for single connection,
# 4 processes for multiple connections
hev-socks5-tunnel conf/main.yml
```

```yaml
tunnel:
  name: tun0
  mtu: 8500
  multi-queue: true
  ipv4: 198.18.0.1
  ipv6: 'fc00::1'

socks5:
  port: 1080
  address: 192.168.1.1
  udp: 'udp'
```

### Upload

```
$ iperf3 -c 192.168.0.8
- - - - - - - - - - - - - - - - - - - - - - - - -
[  5]   0.00-10.00  sec  68.3 GBytes  58.7 Gbits/sec    0            sender
[  5]   0.00-10.00  sec  68.3 GBytes  58.7 Gbits/sec                  receiver
CPU usage: 84%
MEM usage: 2.6M
```

```
$ iperf3 -c 192.168.0.8 -P 10
- - - - - - - - - - - - - - - - - - - - - - - - -
[SUM]   0.00-10.00  sec   131 GBytes   113 Gbits/sec    0             sender
[SUM]   0.00-10.00  sec   131 GBytes   113 Gbits/sec                  receiver
CPU usage: 355%
MEM usage: 4.4M
```

### Download

```
$ iperf3 -c 192.168.0.8 -R -Z
- - - - - - - - - - - - - - - - - - - - - - - - -
[  5]   0.00-10.00  sec  72.7 GBytes  62.5 Gbits/sec    0            sender
[  5]   0.00-10.00  sec  72.7 GBytes  62.5 Gbits/sec                  receiver
CPU usage: 85%
MEM usage: 2.5M
```

```
$ iperf3 -c 192.168.0.8 -R -Z -P 10
- - - - - - - - - - - - - - - - - - - - - - - - -
[SUM]   0.00-10.00  sec   216 GBytes   185 Gbits/sec    0             sender
[SUM]   0.00-10.00  sec   216 GBytes   185 Gbits/sec                  receiver
CPU usage: 342%
MEM usage: 3.6M
```

## tun2socks

Version: 2.7.0

Command:

```bash
tun2socks-linux-amd64 --device tun0 --mtu 8500 --proxy socks5://192.168.1.1:1080 --loglevel error
```

### Upload

```
$ iperf3 -c 192.168.0.8
- - - - - - - - - - - - - - - - - - - - - - - - -
[  5]   0.00-10.00  sec  17.0 GBytes  14.6 Gbits/sec    0            sender
[  5]   0.00-10.00  sec  17.0 GBytes  14.6 Gbits/sec                  receiver
CPU usage: 159%
MEM usage: 23.9M
```

```
$ iperf3 -c 192.168.0.8 -P 10
- - - - - - - - - - - - - - - - - - - - - - - - -
[SUM]   0.00-10.00  sec  29.6 GBytes  25.4 Gbits/sec  313             sender
[SUM]   0.00-10.00  sec  29.6 GBytes  25.4 Gbits/sec                  receiver
CPU usage: 308%
MEM usage: 30.3M
```

### Download

```
$ iperf3 -c 192.168.0.8 -R -Z
- - - - - - - - - - - - - - - - - - - - - - - - -
[  5]   0.00-10.00  sec  14.1 GBytes  12.1 Gbits/sec    0            sender
[  5]   0.00-10.00  sec  14.1 GBytes  12.1 Gbits/sec                  receiver
CPU usage: 152%
MEM usage: 29.2M
```

```
$ iperf3 -c 192.168.0.8 -R -Z -P 10
- - - - - - - - - - - - - - - - - - - - - - - - -
[SUM]   0.00-10.00  sec  63.4 GBytes  54.4 Gbits/sec    0             sender
[SUM]   0.00-10.00  sec  63.3 GBytes  54.4 Gbits/sec                  receiver
CPU usage: 1282%
MEM usage: 91.8M
```

## tun2proxy

Version: 0.8.7

Command:

```bash
tun2proxy-bin --tun tun0 --mtu 8500 --tcp-mss 8460 --proxy socks5://192.168.1.1:1080 --verbosity error
```

### Upload

```
$ iperf3 -c 192.168.0.8
- - - - - - - - - - - - - - - - - - - - - - - - -
[  5]   0.00-10.00  sec  19.1 GBytes  16.4 Gbits/sec    0            sender
[  5]   0.00-10.00  sec  19.1 GBytes  16.4 Gbits/sec                  receiver
CPU usage: 186%
MEM usage: 11.4M
```

```
$ iperf3 -c 192.168.0.8 -P 10
- - - - - - - - - - - - - - - - - - - - - - - - -
[SUM]   0.00-10.00  sec  20.4 GBytes  17.5 Gbits/sec    0             sender
[SUM]   0.00-10.00  sec  20.4 GBytes  17.5 Gbits/sec                  receiver
CPU usage: 262%
MEM usage: 11.1M
```

### Download

```
$ iperf3 -c 192.168.0.8 -R -Z
- - - - - - - - - - - - - - - - - - - - - - - - -
[  5]   0.00-10.00  sec  15.7 GBytes  13.5 Gbits/sec    0            sender
[  5]   0.00-10.00  sec  15.7 GBytes  13.5 Gbits/sec                  receiver
CPU usage: 91%
MEM usage: 9.7M
```

```
$ iperf3 -c 192.168.0.8 -R -Z -P 10
- - - - - - - - - - - - - - - - - - - - - - - - -
[SUM]   0.00-10.00  sec  25.4 GBytes  21.8 Gbits/sec    0             sender
[SUM]   0.00-10.00  sec  25.4 GBytes  21.8 Gbits/sec                  receiver
CPU usage: 289%
MEM usage: 11.5M
```
