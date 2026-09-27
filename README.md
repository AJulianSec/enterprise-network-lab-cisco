<div align="center">

# 🌐 Enterprise Network Infrastructure

### Cisco · Enterprise Networking · Routing · Switching · Network Security

**Diseño e implementación de una infraestructura de red empresarial utilizando Cisco IOS y Cisco Packet Tracer.**

<br>

[![Cisco](https://img.shields.io/badge/Cisco-IOS-1BA0D7?style=for-the-badge\&logo=cisco\&logoColor=white)](#)
[![Packet Tracer](https://img.shields.io/badge/Cisco-Packet%20Tracer-1BA0D7?style=for-the-badge\&logo=cisco\&logoColor=white)](#)
[![OSPF](https://img.shields.io/badge/Routing-OSPF-2E8B57?style=for-the-badge)](#)
[![VLAN](https://img.shields.io/badge/Switching-VLANs-6A5ACD?style=for-the-badge)](#)
[![LACP](https://img.shields.io/badge/Redundancy-LACP-FF8C00?style=for-the-badge)](#)
[![SSH](https://img.shields.io/badge/Security-SSH-333333?style=for-the-badge)](#)

</div>

---

## 📌 Project

This project consists of the design and implementation of a **multi-layer enterprise network infrastructure**, developed to reproduce a realistic corporate networking environment.

The infrastructure combines **Layer 2 switching, Layer 3 routing, network segmentation, redundancy, dynamic routing and network security**.

The project was designed and configured from scratch using **Cisco IOS** within **Cisco Packet Tracer**.

> **Focus:** building, configuring, testing and troubleshooting an enterprise network rather than simply creating a topology.

---

## 🏗️ Architecture

The network follows a hierarchical architecture based on **Core, Access and Routing layers**.

```text
                         ┌─────────────────┐
                         │    INTERNET     │
                         └────────┬────────┘
                                  │
                         ┌────────┴────────┐
                         │   EDGE ROUTERS  │
                         │    R1 / R2      │
                         └────────┬────────┘
                                  │
                    ┌─────────────┴─────────────┐
                    │                           │
             ┌──────┴──────┐             ┌──────┴──────┐
             │    CORE 1   │◄───────────►│    CORE 2   │
             │  L3 SWITCH  │             │  L3 SWITCH  │
             └──────┬──────┘             └──────┬──────┘
                    │                           │
                    │       ┌───────────┐       │
                    └──────►│  CORE 3   │◄──────┘
                            │ L3 SWITCH │
                            └─────┬─────┘
                                  │
                    ┌─────────────┴─────────────┐
                    │                           │
              ┌─────┴─────┐               ┌─────┴─────┐
              │  ACCESS   │               │  ACCESS   │
              │  SWITCHES │               │  SWITCHES │
              └─────┬─────┘               └─────┬─────┘
                    │                           │
                 ENDPOINTS                   ENDPOINTS
```

The Core layer provides **Layer 3 connectivity, OSPF, STP and redundant EtherChannel links**, while the Access layer provides endpoint connectivity and VLAN segmentation.

---

# ⚙️ Technologies

<div align="center">

| 🌐 Networking |     🔄 Routing     |   🔐 Security   |  🛡️ Redundancy |
| :-----------: | :----------------: | :-------------: | :-------------: |
|     VLANs     |        OSPF        |       SSH       |       STP       |
|     802.1Q    | Inter-VLAN Routing |      RADIUS     |   EtherChannel  |
|    Trunking   |   Static Routing   |  DHCP Snooping  |       LACP      |
|  Access Ports |  Layer 3 Switching | Management VLAN | Redundant Links |

</div>

---

## 🌐 Network Segmentation

Multiple VLANs are implemented to separate the different network segments.

|  VLAN | Purpose              |
| :---: | -------------------- |
|  `10` | Network Segment      |
|  `20` | Network Segment      |
|  `30` | Network Segment      |
|  `40` | Network Segment      |
|  `50` | Network Segment      |
|  `60` | Network Segment      |
|  `70` | Network Segment      |
|  `99` | Management           |
| `999` | Native / Unused VLAN |

Additional VLANs are used according to the requirements of the different infrastructure segments.

The segmentation allows the network to isolate traffic and establish dedicated management and service areas.

---

# 🔄 Routing

## OSPF

OSPF is implemented between the three Layer 3 Core switches.

The project initially considered static routing, but dynamic routing was implemented to allow the Core infrastructure to **automatically exchange routing information**.

### Benefits demonstrated

* Automatic route learning
* Dynamic route updates
* Reduced manual configuration
* Better adaptation to topology changes
* Scalable Layer 3 architecture

```text
             ┌──────────────┐
             │    CORE 1    │
             │    OSPF      │
             └──────┬───────┘
                    │
              ┌─────┴─────┐
              │           │
        ┌─────▼─────┐ ┌───▼──────┐
        │   CORE 2  │ │  CORE 3  │
        │   OSPF    │ │   OSPF   │
        └───────────┘ └──────────┘
```

---

# 🔗 Redundancy

The Core infrastructure uses redundant connections between Layer 3 switches.

### EtherChannel

The Core links use **LACP EtherChannel** to combine multiple physical interfaces into logical links.

This provides:

* Increased link capacity
* Link redundancy
* Simplified management
* Better resilience against individual link failures

### STP

Spanning Tree Protocol is implemented to prevent Layer 2 loops while maintaining redundant paths.

STP root priorities are configured according to the intended Core hierarchy.

---

# 🔐 Network Security

Security has been incorporated into both the management and Layer 2 infrastructure.

### Administrative Access

* SSH
* Dedicated Management VLAN
* RADIUS authentication
* No Telnet management

### Layer 2 Security

* DHCP Snooping
* VLAN segmentation
* Native VLAN configuration
* Controlled trunking
* Dedicated management network

The objective is to provide controlled access to the network infrastructure and reduce common Layer 2 attack surfaces.

---

# 📡 Wireless

A **Wireless LAN Controller (WLC)** is integrated into the infrastructure to provide centralized wireless network management.

The WLC is connected to the Layer 3 infrastructure and is reachable from the management network.

---

# 🧪 Troubleshooting & Validation

The project includes configuration validation and troubleshooting of real-world networking scenarios.

Examples include:

```text
✓ VLAN connectivity
✓ Inter-VLAN routing
✓ OSPF neighbor relationships
✓ Routing table verification
✓ EtherChannel / LACP
✓ STP root configuration
✓ Trunk configuration
✓ Native VLAN mismatches
✓ DHCP Snooping
✓ SSH connectivity
✓ RADIUS authentication
✓ WAN connectivity
✓ Layer 2 / Layer 3 troubleshooting
```

The infrastructure was not only configured but also **tested and debugged when connectivity or protocol issues appeared**.

---

# 📁 Repository Structure

The repository intentionally keeps a simple structure focused on the actual device configurations.

```text
enterprise-network-infrastructure/
│
├── README.md
│
└── configs/
    │
    ├── routers/
    │   ├── R1.txt
    │   └── R2.txt
    │
    ├── cores/
    │   ├── CORE1.txt
    │   ├── CORE2.txt
    │   └── CORE3.txt
    │
    └── switches/
        ├── SW01.txt
        ├── SW02.txt
        ├── SW03.txt
        └── ...
```

Each configuration is separated according to the role of the device:

**Routers → Core → Access Switches**

---

# 🧠 Skills Demonstrated

<div align="center">

**Cisco IOS** · **Enterprise Networking** · **VLANs** · **Routing** · **OSPF**
**STP** · **EtherChannel** · **LACP** · **SSH** · **RADIUS**
**DHCP Snooping** · **Network Segmentation** · **Troubleshooting**

</div>

---

# 🎯 Project Objectives

The project was developed with the following objectives:

* Design a scalable enterprise network architecture.
* Implement VLAN-based network segmentation.
* Configure Layer 3 switching.
* Implement dynamic routing using OSPF.
* Configure redundant Core connectivity.
* Implement EtherChannel using LACP.
* Configure STP and root bridge priorities.
* Secure administrative access using SSH.
* Implement centralized authentication using RADIUS.
* Implement DHCP Snooping.
* Integrate a Wireless LAN Controller.
* Troubleshoot Layer 2 and Layer 3 connectivity issues.
* Document the final Cisco IOS configurations.

---

## 👤 Author

<div align="center">

### Adrià Julián

**Network & Cybersecurity Student**

Networking · Systems Administration · Cybersecurity

[![Website](https://img.shields.io/badge/Website-adriajulian.com-111111?style=for-the-badge\&logo=google-chrome\&logoColor=white)](https://www.adriajulian.com/)
[![LinkedIn](https://img.shields.io/badge/LinkedIn-Adrià%20Julián-0A66C2?style=for-the-badge\&logo=linkedin\&logoColor=white)](https://www.linkedin.com/in/adriajulian/)

</div>

---

<div align="center">

### 🚀 Enterprise Networking Project

**Designed · Configured · Tested · Troubleshot**

</div>
