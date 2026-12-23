# Red empresarial con Cisco IOS

Red de un centro de formación profesional (seis aulas, profesores, secretaría, dirección, marketing y CPD) montada en Cisco Packet Tracer. Diseño jerárquico con redundancia en cada capa: dos salidas a Internet, dos routers de borde, tres switches de núcleo y once switches de acceso.

El repositorio contiene la configuración exportada de los 16 equipos y una memoria en PDF con el análisis, el direccionamiento y las pruebas.

Portfolio: [adriajulian.com](https://www.adriajulian.com/)

## Topología

```text
         ISP1                    ISP2
           |  \                /  |
           |    \            /    |
          R1 ------ HSRP ------- R2        VIP 192.168.1.254 (R1 activo, prioridad 150)
           |    \            /    |
           |      \        /      |
        CORE2 ===== Po3 ===== CORE3        capa 3, OSPF área 0
             \\                //
             Po2             Po1           EtherChannel LACP
                \\          //
                   CORE1                   raíz STP (prioridad 24576)
                     |
   +-------+-------+-+-----+-------+-- ... --+
 SW-ASIR SW-DAW  SW-SMR  SW-CPD   ...          11 switches de acceso,
                                               cada uno con dos trunks al núcleo
```

| Capa | Equipos | Función |
|---|---|---|
| Borde | R1, R2 (ISR4331) | Un ISP por router y puerta de enlace redundante con HSRPv2 |
| Núcleo | CORE1, CORE2, CORE3 | Routing entre VLAN (SVI), OSPF y EtherChannel LACP entre los tres |
| Acceso | 11 switches de capa 2 | Un switch por zona con doble uplink 802.1Q |

## VLAN y direccionamiento

El direccionamiento usa VLSM según el tamaño de cada zona. Cada core tiene una SVI en cada VLAN (.1, .2 y .3). El DHCP está centralizado en 192.168.200.36 mediante `ip helper-address`.

| VLAN | Zona | Red |
|---:|---|---|
| 10 | Aula ASIR | 192.168.10.0/24 |
| 20 | Aula DAW | 192.168.20.0/25 |
| 30 | Aula Taller | 192.168.30.0/24 |
| 40 | Máster de ciberseguridad | 192.168.40.0/24 |
| 50 | Aula Videojuegos / VR | 192.168.20.128/25 |
| 60 | Aula SMR | 192.168.60.0/24 |
| 70 | Secretaría | 192.168.100.48/28 |
| 99 | Gestión de equipos | 192.168.200.0/27 |
| 100 | Profesores | 192.168.100.0/27 |
| 120 | Dirección | 192.168.100.64/29 |
| 140 | Marketing | 192.168.100.72/29 |
| 170 | VoIP | 192.168.100.32/28 |
| 300 | Wi-Fi privada | 192.168.150.0/24 |
| 350 | Wi-Fi pública | 192.168.160.0/24 |
| 400 | Servidores (DHCP, RADIUS) | 192.168.200.32/28 |
| 450 | CPD | 192.168.201.0/24 |
| 600 | Puertos sin uso | 192.168.240.0/24 |
| 999 | VLAN nativa, sin hosts | 192.168.250.0/24 |

Los puertos de acceso que no se usan están asignados a la VLAN 600.

## Redundancia

- **HSRPv2** entre R1 y R2 con la IP virtual 192.168.1.254. R1 es el router activo (prioridad 150, preempt).
- **OSPF** (proceso 1, área 0) entre los tres cores. Las rutas por defecto estáticas hacia los routers tienen distancia administrativa 200 y quedan como respaldo.
- **EtherChannel LACP** en modo `active` entre los tres cores: Po1 (CORE1–CORE3), Po2 (CORE1–CORE2) y Po3 (CORE2–CORE3).
- **STP**: CORE1 es la raíz de todas las VLAN (prioridad 24576).
- Cada switch de acceso sube al núcleo por dos trunks (Fa0/23 y Fa0/24).

## Seguridad

Gestión:

- SSH v2 como único acceso remoto (`transport input ssh`).
- ACL `SSH-ADMIN` en las líneas VTY: solo se puede entrar desde la VLAN 99.
- Login contra RADIUS (192.168.200.38), con usuario local de respaldo.
- `service password-encryption`, `enable secret` y longitud mínima de contraseña de 10 caracteres en los routers.

Capa 2, en los switches de acceso:

- DHCP snooping por VLAN. Los trunks son puertos de confianza; el resto tiene un límite de 30 paquetes/s.
- Port-security con un máximo de 3 MAC por puerto y aprendizaje `sticky`.
- VLAN nativa 999 sin hosts y lista explícita de VLAN permitidas en cada trunk.

Las contraseñas, los hashes y la clave RADIUS de las configuraciones están sustituidos por `<REDACTED>`. Una comprobación en GitHub Actions falla si algún archivo vuelve a incluir un hash sin tapar.

## Verificación

| Área | Comandos |
|---|---|
| VLAN y trunks | `show vlan brief`, `show interfaces trunk` |
| EtherChannel | `show etherchannel summary` |
| STP | `show spanning-tree root` |
| OSPF | `show ip ospf neighbor`, `show ip route ospf` |
| HSRP | `show standby brief` |
| DHCP snooping | `show ip dhcp snooping` |
| Gestión | SSH a 192.168.200.x desde la VLAN 99 |

Durante el montaje corregí fallos de VLAN nativa entre trunks, de routing entre VLAN y de negociación LACP.

## Pendiente

- CORE1 tiene definidas las ACL por departamento (`ACL-SECRETARIA`, `ACL-DIRECCION`, `ACL-WIFI-PUBLICA`…), pero todavía no están aplicadas a las SVI con `ip access-group` ni replicadas en CORE2 y CORE3.
- R1 y R2 no tienen NAT configurado.

Revisión de hardening (diciembre de 2026), cosas que una auditoría marcaría:

| Falta | Por qué importa |
|---|---|
| BPDU Guard y PortFast en los puertos de acceso | Un switch conectado en un aula podría participar en STP y mover la raíz. |
| Dynamic ARP Inspection | DHCP snooping ya está activo, que es lo que DAI necesita para frenar el ARP spoofing. |
| `exec-timeout` en consola y VTY | Una sesión de administración abierta queda disponible para quien llegue después. |
| Syslog centralizado y NTP en todos los equipos | Sin logs con hora fiable no se puede reconstruir un incidente. |
| `enable secret` tipo 8/9 en vez de tipo 5 | El tipo 5 es MD5; el tipo 7 de `service password-encryption` solo oculta a la vista y se revierte al momento. |

## Estructura

```text
Configs/
├── routers/    R1_config.txt, R2_config.txt
├── cores/      CORE1-config.txt, CORE2-config.txt, CORE3-config.txt
└── switches/   SW-<ZONA>-config.txt (11 archivos)
Infraestructura_Red_Empresarial_Portfolio_Adria_Julian.pdf
```

## Licencia

[MIT](LICENSE): puedes reutilizar las configuraciones y la memoria citando al autor.

## Autor

Adrià Julián, estudiante de CFGS ASIR con perfil de ciberseguridad.
[Web](https://www.adriajulian.com/) · [LinkedIn](https://www.linkedin.com/in/adriajulian/)
