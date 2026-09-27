<div align="center">

# 🌐 Infraestructura de Red Empresarial

### Cisco · Redes Empresariales · Routing · Switching · Seguridad

**Diseño e implementación de una infraestructura de red empresarial utilizando Cisco IOS y Cisco Packet Tracer.**

<br>

[![Cisco IOS](https://img.shields.io/badge/Cisco-IOS-1BA0D7?style=for-the-badge\&logo=cisco\&logoColor=white)](#)
[![Packet Tracer](https://img.shields.io/badge/Cisco-Packet%20Tracer-1BA0D7?style=for-the-badge\&logo=cisco\&logoColor=white)](#)
[![OSPF](https://img.shields.io/badge/Routing-OSPF-2E8B57?style=for-the-badge)](#)
[![VLAN](https://img.shields.io/badge/Switching-VLANs-6A5ACD?style=for-the-badge)](#)
[![LACP](https://img.shields.io/badge/Redundancia-LACP-FF8C00?style=for-the-badge)](#)
[![SSH](https://img.shields.io/badge/Seguridad-SSH-333333?style=for-the-badge)](#)

</div>

---

## 📌 Sobre el proyecto

Este proyecto consiste en el **diseño, configuración y puesta en funcionamiento de una infraestructura de red empresarial multicapa**, desarrollada con Cisco Packet Tracer.

La infraestructura combina **switching de Capa 2, switching de Capa 3, routing dinámico, segmentación mediante VLAN, redundancia, seguridad y administración de dispositivos**.

El proyecto se ha planteado intentando reproducir una infraestructura similar a la que puede encontrarse en un entorno empresarial real, trabajando no solo la configuración inicial, sino también la **verificación y resolución de problemas de conectividad y protocolos**.

> **Objetivo:** diseñar, configurar, verificar y solucionar una infraestructura de red completa utilizando Cisco IOS.

---

## 🏗️ Arquitectura

La infraestructura sigue una arquitectura jerárquica dividida en **Core, Access y Routing**.

```text
                         ┌─────────────────┐
                         │    INTERNET     │
                         └────────┬────────┘
                                  │
                         ┌────────┴────────┐
                         │  EDGE ROUTERS   │
                         │     R1 / R2     │
                         └────────┬────────┘
                                  │
                    ┌─────────────┴─────────────┐
                    │                           │
             ┌──────┴──────┐             ┌──────┴──────┐
             │    CORE1    │◄───────────►│    CORE2    │
             │  L3 SWITCH  │             │  L3 SWITCH  │
             └──────┬──────┘             └──────┬──────┘
                    │                           │
                    │        ┌───────────┐      │
                    └───────►│   CORE3   │◄─────┘
                             │ L3 SWITCH │
                             └─────┬─────┘
                                   │
                    ┌──────────────┴──────────────┐
                    │                             │
              ┌─────┴─────┐                 ┌─────┴─────┐
              │  ACCESS   │                 │  ACCESS   │
              │ SWITCHES  │                 │ SWITCHES  │
              └─────┬─────┘                 └─────┬─────┘
                    │                             │
                ENDPOINTS                      ENDPOINTS
```

El **Core** proporciona conectividad de Capa 3, OSPF, STP y enlaces redundantes mediante EtherChannel.

Los switches de **Access** proporcionan conectividad a los dispositivos finales y segmentación mediante VLAN.

---

## ⚙️ Tecnologías

|         Área        | Tecnologías                                |
| :-----------------: | ------------------------------------------ |
|    **Switching**    | VLANs · 802.1Q · Access Ports · Trunking   |
|     **Routing**     | Inter-VLAN Routing · Static Routing · OSPF |
|      **Capa 3**     | Layer 3 Switching · SVIs                   |
|   **Redundancia**   | STP · EtherChannel · LACP                  |
|    **Seguridad**    | SSH · DHCP Snooping · RADIUS               |
|  **Administración** | Management VLAN · SSH                      |
|     **Wireless**    | Wireless LAN Controller                    |
| **Troubleshooting** | Capa 2 · Capa 3 · Routing · Switching      |

---

## 🌐 Segmentación de red

La infraestructura utiliza diferentes VLANs para separar los distintos segmentos de la organización.

|  VLAN | Función                    |
| :---: | -------------------------- |
|  `10` | Segmento de red            |
|  `20` | Segmento de red            |
|  `30` | Segmento de red            |
|  `40` | Segmento de red            |
|  `50` | Segmento de red            |
|  `60` | Segmento de red            |
|  `70` | Segmento de red            |
|  `99` | Administración             |
| `999` | VLAN nativa / no utilizada |

La **VLAN 99** está destinada a la administración de la infraestructura.

La segmentación permite separar el tráfico entre los diferentes segmentos y controlar su comunicación mediante routing de Capa 3.

---

# 🔄 Routing

## OSPF

Se ha implementado **OSPF entre los tres switches de Capa 3 del Core**.

Inicialmente se planteó utilizar routing estático, pero se optó por OSPF para permitir el intercambio dinámico de rutas entre los dispositivos Core.

### Principales características

* Aprendizaje automático de redes remotas.
* Intercambio dinámico de información de routing.
* Actualización de rutas ante cambios en la topología.
* Reducción de la configuración manual.
* Mayor facilidad para ampliar la infraestructura.

```text
                 ┌──────────────┐
                 │    CORE1     │
                 │     OSPF     │
                 └──────┬───────┘
                        │
                  ┌─────┴─────┐
                  │           │
           ┌──────▼─────┐ ┌───▼───────┐
           │   CORE2    │ │   CORE3   │
           │    OSPF    │ │    OSPF   │
           └────────────┘ └───────────┘
```

---

# 🔗 Redundancia

La infraestructura Core utiliza diferentes mecanismos para mantener caminos redundantes y evitar puntos únicos de fallo.

## EtherChannel

Los enlaces entre los Core utilizan **EtherChannel mediante LACP**, agrupando varios enlaces físicos en un único enlace lógico.

Esto permite:

* Agregar varios enlaces físicos.
* Aumentar la capacidad disponible.
* Mantener redundancia.
* Mejorar la tolerancia ante fallos.
* Simplificar la administración de los enlaces.

## STP

**Spanning Tree Protocol** se utiliza para evitar bucles de Capa 2 manteniendo caminos redundantes.

Se han configurado prioridades de STP para establecer la jerarquía de los dispositivos Core y determinar los Root Bridge.

---

# 🔐 Seguridad

La seguridad se ha trabajado tanto en la administración de los dispositivos como en la Capa 2.

## Administración

* SSH para acceso remoto.
* Sin administración mediante Telnet.
* VLAN dedicada para administración.
* Autenticación mediante RADIUS.

## Seguridad de Capa 2

* DHCP Snooping.
* Segmentación mediante VLANs.
* VLAN nativa independiente.
* Configuración diferenciada de puertos Access y Trunk.
* Control de los enlaces de infraestructura.

---

# 📡 Wireless

La infraestructura incorpora un **Wireless LAN Controller (WLC)** para la gestión centralizada de la red inalámbrica.

El WLC está integrado con la infraestructura de Capa 3 y es accesible desde la red de administración.

---

# 🧪 Verificación y Troubleshooting

Durante la implementación se han realizado pruebas de conectividad y comprobaciones de los diferentes protocolos.

| Área              | Comprobaciones                      |
| ----------------- | ----------------------------------- |
| **VLANs**         | Creación, asignación y conectividad |
| **Trunking**      | VLANs permitidas y VLAN nativa      |
| **Routing**       | Tabla de routing y conectividad     |
| **OSPF**          | Vecindades y rutas aprendidas       |
| **STP**           | Root Bridge y estado de puertos     |
| **EtherChannel**  | Port-Channel y estado LACP          |
| **DHCP Snooping** | Estado y puertos confiables         |
| **SSH**           | Acceso remoto                       |
| **RADIUS**        | Autenticación                       |
| **WAN**           | Conectividad entre redes            |

Durante el desarrollo también se han identificado y corregido problemas relacionados con **VLANs nativas, routing, conectividad entre VLANs y negociación de EtherChannel**.

---

# 📁 Estructura del repositorio

El repositorio mantiene una estructura sencilla centrada en las configuraciones de los dispositivos.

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

Las configuraciones están separadas según el rol de cada dispositivo:

**Routers → Core → Access Switches**

---

# 🧠 Áreas trabajadas

<div align="center">

<table>
<tr>
<td align="center" width="33%">

### Switching

VLANs
802.1Q
Trunking
Access Ports
STP
EtherChannel
LACP

</td>

<td align="center" width="33%">

### Routing

Inter-VLAN Routing
Layer 3 Switching
Static Routing
OSPF
Default Routes
SVIs

</td>

<td align="center" width="33%">

### Seguridad

SSH
RADIUS
DHCP Snooping
Management VLAN
Native VLAN
Segmentación

</td>
</tr>
</table>

</div>

---

# 🎯 Objetivos del proyecto

* Diseñar una infraestructura de red empresarial multicapa.
* Implementar segmentación mediante VLANs.
* Configurar switches de Capa 2 y Capa 3.
* Implementar routing Inter-VLAN.
* Configurar OSPF entre los dispositivos Core.
* Implementar STP y EtherChannel.
* Configurar LACP para enlaces redundantes.
* Implementar SSH para la administración de dispositivos.
* Integrar autenticación mediante RADIUS.
* Configurar DHCP Snooping.
* Integrar un Wireless LAN Controller.
* Realizar pruebas de conectividad.
* Resolver problemas de Capa 2 y Capa 3.
* Mantener las configuraciones organizadas por dispositivo.

---

## 👤 Autor

<div align="center">

# Adrià Julián

**Estudiante de Redes, Sistemas y Ciberseguridad**

Networking · Administración de Sistemas · Ciberseguridad

[![Web](https://img.shields.io/badge/Web-adriajulian.com-111111?style=for-the-badge\&logo=google-chrome\&logoColor=white)](https://www.adriajulian.com/)
[![LinkedIn](https://img.shields.io/badge/LinkedIn-Adrià%20Julián-0A66C2?style=for-the-badge\&logo=linkedin\&logoColor=white)](https://www.linkedin.com/in/adriajulian/)

</div>

---

<div align="center">

**Proyecto personal de infraestructura de redes**

Cisco IOS · Cisco Packet Tracer · Networking

</div>
