# Enterprise network with Cisco IOS

🌐 **English** · [Español](README.es.md)

Network for a vocational training centre (six classrooms, teachers, administration office, management, marketing and data centre) built in Cisco Packet Tracer. Hierarchical design with redundancy at every layer: two Internet uplinks, two edge routers, three core switches and eleven access switches.

The repository holds the exported configuration of all 16 devices and a [design report in PDF](Infraestructura_Red_Empresarial_Portfolio_Adria_Julian.pdf) (in Spanish) with the analysis, addressing and tests. They do not come from the same version of the network: the differences are listed in [Report and configurations](#report-and-configurations).

Portfolio: [adriajulian.com](https://www.adriajulian.com/)

## Topology

![Packet Tracer topology: two ISPs, two routers, three cores and eleven access switches](docs/img/topologia.png)

Simplified diagram:

```text
         ISP1                    ISP2
           |  \                /  |
           |    \            /    |
          R1 ------------------- R2        one primary ISP per router
           |    \            /    |
           |      \        /      |
        CORE2 ===== Po3 ===== CORE3        layer 3, OSPF area 0
             \\                //
             Po2             Po1           LACP EtherChannel
                \\          //
                   CORE1                   STP root (priority 24576)
                     |
   +-------+-------+-+-----+-------+-- ... --+
 SW-ASIR SW-DAW  SW-SMR  SW-CPD   ...          11 access switches,
                                               each with two trunks to the core
```

| Layer | Devices | Role |
|---|---|---|
| Edge | R1, R2 (ISR4331) | Internet access through two providers |
| Core | CORE1, CORE2, CORE3 | Inter-VLAN routing (SVIs), OSPF and LACP EtherChannel between the three |
| Access | 11 layer-2 switches | One switch per area with a dual 802.1Q uplink |

## VLANs and addressing

Addressing uses VLSM according to the size of each area. Every core has an SVI in every VLAN (.1, .2 and .3). DHCP is centralised at 192.168.200.36 through `ip helper-address`.

ASIR, DAW and SMR are Spanish vocational training programmes: systems and network administration, web development, and computer systems and networks.

| VLAN | Area | Network |
|---:|---|---|
| 10 | ASIR classroom | 192.168.10.0/24 |
| 20 | DAW classroom | 192.168.20.0/25 |
| 30 | Workshop classroom | 192.168.30.0/24 |
| 40 | Cybersecurity master's | 192.168.40.0/24 |
| 50 | Video games / VR classroom | 192.168.20.128/25 |
| 60 | SMR classroom | 192.168.60.0/24 |
| 70 | Administration office | 192.168.100.48/28 |
| 99 | Device management | 192.168.200.0/27 |
| 100 | Teachers | 192.168.100.0/27 |
| 120 | Management | 192.168.100.64/29 |
| 140 | Marketing | 192.168.100.72/29 |
| 170 | VoIP | 192.168.100.32/28 |
| 300 | Private Wi-Fi | 192.168.150.0/24 |
| 350 | Public Wi-Fi | 192.168.160.0/24 |
| 400 | Servers (DHCP, RADIUS) | 192.168.200.32/28 |
| 450 | Data centre | 192.168.201.0/24 |
| 600 | Unused ports | 192.168.240.0/24 |
| 999 | Native VLAN, no hosts | 192.168.250.0/24 |

Unused access ports are assigned to VLAN 600.

## Redundancy

- **HSRPv2** on the core SVIs, with the first address of each VLAN as the virtual gateway: CORE1 active (priority 120), CORE2 standby (110) and CORE3 behind it (100). Management and Marketing are /29 networks, so only CORE1 and CORE2 take part there, to save an address.
- **OSPF** (process 1, area 0) between the three cores, over VLAN 99, and with R1 and R2 over the /30 links. Both routers advertise the default route, with metric 10 on R1 and 20 on R2: if the ISP of R1 fails, traffic leaves through R2.
- **NAT** (PAT) on R1 and R2, each through its own ISP link (`Serial0/1/1`). The second serial link of each router is not used.
- **LACP EtherChannel** in `active` mode between the three cores: Po1 (CORE1–CORE3), Po2 (CORE1–CORE2) and Po3 (CORE2–CORE3).
- **STP**: CORE1 is the root for every VLAN (priority 24576) and CORE2 the secondary (28672).
- Each access switch connects to the core through two trunks (Fa0/23 and Fa0/24).

## Security

Management:

- SSH v2 as the only remote access (`transport input ssh`).
- `SSH-ADMIN` ACL on the VTY lines of every device: login is only possible from VLAN 99. Sessions close after 5 idle minutes.
- Per-department ACLs, identical on the three cores and applied inbound on each SVI. They allow DHCP, DNS, the services of each group and the Internet, and block the rest of the internal network. VLANs 99, 400 and 450 have no ACL.
- RADIUS login (192.168.200.38) on the access switches, with a local user as fallback. The cores and routers do not use RADIUS.
- `service password-encryption`, `enable secret` and a minimum password length of 10 characters on the routers.

Layer 2, on the access switches:

- Per-VLAN DHCP snooping on all 11 switches. The core uplinks are trusted ports; user ports are limited to 30 packets/s.
- Dynamic ARP Inspection on the user VLANs of eight switches. It is not on SW-SECRETARIA, SW-SALON or SW-CPD, where some devices may have a static IP (printer, access points and servers) and DAI would block them.
- PortFast and BPDU Guard on access ports.
- 802.1X against RADIUS on the switches of five classrooms (ASIR, DAW, SMR, Workshop and Video games), only on `Fa0/1` (management) and `Fa0/2` (teacher). Student ports do not use it.
- Port-security with a maximum of 3 MAC addresses per port and `sticky` learning.
- Native VLAN 999 without hosts on the core uplinks, with an explicit list of allowed VLANs.

Passwords, hashes and the RADIUS key in the configurations are replaced with `<REDACTED>`. A GitHub Actions check fails if any file includes an unredacted hash again, or if a VTY line uses an ACL that the same file does not define.

## Verification

| Area | Commands |
|---|---|
| VLANs and trunks | `show vlan brief`, `show interfaces trunk` |
| EtherChannel | `show etherchannel summary` |
| STP | `show spanning-tree root` |
| OSPF | `show ip ospf neighbor`, `show ip route ospf` |
| HSRP | `show standby brief` |
| DHCP snooping | `show ip dhcp snooping` |
| Management | SSH to 192.168.200.x from VLAN 99 |

While building it I fixed native VLAN mismatches between trunks, inter-VLAN routing faults and LACP negotiation problems.

## Report and configurations

The report and the files in `Configs/` were taken at different points of the project. Comparing them, this is what does not match:

| Topic | Report (PDF) | `Configs/` |
|---|---|---|
| OSPF on R1 and R2 | Yes, with the neighbour screenshot (below) | Added by hand after exporting |
| Per-department ACLs | Applied on the SVIs | Rewritten and applied after exporting |
| `enable secret` | Type 9 (scrypt) | Type 5 (MD5) |
| VLANs 400 and 450 | Data centre and Exams | Identical addressing; the files do not store the name. The table above uses Servers and Data centre |
| ASA firewall and DMZ | Described in the design | There is no ASA configuration |
| Dynamic ARP Inspection | Theoretical design | Added on eight switches, not tested |

In December 2026 I corrected these files by hand after exporting them: HSRP, OSPF and NAT on the routers, ACLs, native VLAN, voice ports, a duplicate management IP and the layer 2 protections. I checked them with [Batfish](https://github.com/batfish/batfish), which simulates routes and ACLs from the configurations: there is Internet access and a return path also without CORE1, without R1 or without the ISP of R1. **They still have to be tested in Packet Tracer**; Batfish did not check the HSRP election, DAI, 802.1X or BPDU Guard.

If something does not match, what can be checked in this repository are the files in `Configs/`.

![Output of show ip ospf neighbor on CORE1, CORE2, CORE3, R1 and R2, all in FULL state](docs/img/ospf-vecinos.png)

*OSPF neighbours in the version of the report: all five layer-3 devices in FULL state.*

## Pending

- Test the December 2026 changes in Packet Tracer.
- Exclude on the DHCP server the addresses CORE1 now uses: the last one of each VLAN, except in 120 and 140, where it is the third.
- On SW-SALON, `Fa0/22` and `Gi0/1` use native VLAN 99 to manage the access points.
- There is no centralised syslog: without collected logs it is hard to reconstruct an incident.
- `enable secret` is type 5 (MD5) instead of 8 or 9.

## Structure

```text
Configs/
├── routers/    R1_config.txt, R2_config.txt
├── cores/      CORE1-config.txt, CORE2-config.txt, CORE3-config.txt
└── switches/   SW-<AREA>-config.txt (11 files)
docs/img/       topology and OSPF neighbours
Infraestructura_Red_Empresarial_Portfolio_Adria_Julian.pdf
```

## Responsible use

This lab is study material. Apply these configurations only to labs or to networks you own or have written permission to manage.

Using this project for illegal or harmful activities is not acceptable. Permission to use the code is not permission to access other people's systems. You are responsible for how you use it.

## License

[CC BY-NC-ND 4.0](LICENSE) ([summary](https://creativecommons.org/licenses/by-nc-nd/4.0/)). You may share the original material for free if you credit the author. You may not use it commercially or publish modified versions.

Versions published before 28 December 2026 were released under the MIT License and keep it. Third-party dependencies keep their own licenses.

## Author

Adrià Julián, ASIR student (Spanish higher vocational degree in systems and network administration) with a cybersecurity profile.
[Website](https://www.adriajulian.com/) · [LinkedIn](https://www.linkedin.com/in/adriajulian/)
