# Red empresarial con Cisco IOS

🌐 [English](README.md) · **Español**

Red de un centro de formación profesional (seis aulas, profesores, secretaría, dirección, marketing y CPD) montada en Cisco Packet Tracer. Diseño jerárquico con redundancia en cada capa: dos salidas a Internet, dos routers de borde, tres switches de núcleo y once switches de acceso.

El repositorio contiene la configuración exportada de los 16 equipos y una [memoria en PDF](Infraestructura_Red_Empresarial_Portfolio_Adria_Julian.pdf) con el análisis, el direccionamiento y las pruebas. No son de la misma versión de la red: las diferencias están en [Memoria y configuraciones](#memoria-y-configuraciones).

Portfolio: [adriajulian.com](https://www.adriajulian.com/)

## Topología

![Topología en Packet Tracer: dos ISP, dos routers, tres cores y once switches de acceso](docs/img/topologia.png)

Esquema simplificado:

```text
         ISP1                    ISP2
           |  \                /  |
           |    \            /    |
          R1 ------------------- R2        un ISP principal por router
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
| Borde | R1, R2 (ISR4331) | Salida a Internet por dos proveedores |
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

- **HSRPv2** en las SVI de los cores, con la primera dirección de cada VLAN como puerta de enlace virtual: CORE1 activo (prioridad 120), CORE2 de respaldo (110) y CORE3 detrás (100). En Dirección y Marketing, que son /29, solo participan CORE1 y CORE2 para no gastar otra dirección.
- **OSPF** (proceso 1, área 0) entre los tres cores, por la VLAN 99, y con R1 y R2 por los enlaces /30. Los dos routers anuncian la ruta por defecto, con métrica 10 en R1 y 20 en R2: si cae el ISP de R1, el tráfico sale por R2.
- **NAT** (PAT) en R1 y R2, cada uno por su enlace con el ISP (`Serial0/1/1`). El segundo enlace serie de cada router no se usa.
- **EtherChannel LACP** en modo `active` entre los tres cores: Po1 (CORE1–CORE3), Po2 (CORE1–CORE2) y Po3 (CORE2–CORE3).
- **STP**: CORE1 es la raíz de todas las VLAN (prioridad 24576) y CORE2 la secundaria (28672).
- Cada switch de acceso sube al núcleo por dos trunks (Fa0/23 y Fa0/24).

## Seguridad

Gestión:

- SSH v2 como único acceso remoto (`transport input ssh`).
- ACL `SSH-ADMIN` en las líneas VTY de todos los equipos: solo se puede entrar desde la VLAN 99. Las sesiones se cierran a los 5 minutos de inactividad.
- ACL por departamento, iguales en los tres cores y aplicadas en la entrada de cada SVI. Permiten DHCP, DNS, los servicios de cada grupo e Internet, y cortan el resto de la red interna. Las VLAN 99, 400 y 450 no tienen ACL.
- Login contra RADIUS (192.168.200.38) en los switches de acceso, con usuario local de respaldo. Los cores y los routers no usan RADIUS.
- `service password-encryption`, `enable secret` y longitud mínima de contraseña de 10 caracteres en los routers.

Capa 2, en los switches de acceso:

- DHCP snooping por VLAN en los 11 switches. Los uplinks al núcleo son puertos de confianza; los puertos de usuario tienen un límite de 30 paquetes/s.
- Dynamic ARP Inspection en las VLAN de usuario de ocho switches. No está en Secretaría, Salón ni CPD, donde hay equipos que pueden tener IP fija (impresora, puntos de acceso y servidores) y DAI los bloquearía.
- PortFast y BPDU Guard en los puertos de acceso.
- 802.1X contra RADIUS en los switches de cinco aulas (ASIR, DAW, SMR, Taller y Videojuegos), solo en `Fa0/1` (gestión) y `Fa0/2` (profesor). Los puertos de alumnos no lo usan.
- Port-security con un máximo de 3 MAC por puerto y aprendizaje `sticky`.
- VLAN nativa 999 sin hosts en los uplinks al núcleo, con lista explícita de VLAN permitidas.

Las contraseñas, los hashes y la clave RADIUS de las configuraciones están sustituidos por `<REDACTED>`. Una comprobación en GitHub Actions falla si algún archivo vuelve a incluir un hash sin tapar, o si una línea VTY usa una ACL que ese mismo archivo no define.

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

## Memoria y configuraciones

La memoria y los archivos de `Configs/` se sacaron en momentos distintos del proyecto. Al compararlos, esto es lo que no coincide:

| Tema | Memoria (PDF) | `Configs/` |
|---|---|---|
| OSPF en R1 y R2 | Sí, con la captura de los vecinos (abajo) | Añadido a mano después de exportar |
| ACL por departamento | Aplicadas en las SVI | Reescritas y aplicadas después de exportar |
| `enable secret` | Tipo 9 (scrypt) | Tipo 5 (MD5) |
| VLAN 400 y 450 | CPD y Exámenes | Direccionamiento idéntico; los archivos no guardan el nombre. La tabla de arriba usa Servidores y CPD |
| Firewall ASA y DMZ | Descritos en el diseño | No hay configuración de ASA |
| Dynamic ARP Inspection | Diseño teórico | Añadido en ocho switches, sin probar |

En diciembre de 2026 corregí a mano estos archivos después de exportarlos: HSRP, OSPF y NAT en los routers, ACL, VLAN nativa, puertos de voz, una IP de gestión duplicada y las protecciones de capa 2. Los comprobé con [Batfish](https://github.com/batfish/batfish), que simula rutas y ACL a partir de las configuraciones: hay salida a Internet y vuelta también sin CORE1, sin R1 o sin el ISP de R1. **Falta probarlos en Packet Tracer**; Batfish no comprobó la elección de HSRP, DAI, 802.1X ni BPDU Guard.

Si algo no coincide, lo que se puede comprobar en este repositorio son los archivos de `Configs/`.

![Salida de show ip ospf neighbor en CORE1, CORE2, CORE3, R1 y R2, todos en estado FULL](docs/img/ospf-vecinos.png)

*Vecinos OSPF en la versión de la memoria: los cinco equipos de capa 3 en estado FULL.*

## Pendiente

- Probar en Packet Tracer los cambios de diciembre de 2026.
- Excluir en el servidor DHCP las direcciones que ahora usa CORE1: la última de cada VLAN, salvo en las 120 y 140, donde es la tercera.
- En SW-SALON, `Fa0/22` y `Gi0/1` usan la nativa 99 para la gestión de los puntos de acceso.
- No hay syslog centralizado: sin logs reunidos es difícil reconstruir un incidente.
- `enable secret` es de tipo 5 (MD5) en vez de 8 o 9.

## Estructura

```text
Configs/
├── routers/    R1_config.txt, R2_config.txt
├── cores/      CORE1-config.txt, CORE2-config.txt, CORE3-config.txt
└── switches/   SW-<ZONA>-config.txt (11 archivos)
docs/img/       topología y vecinos OSPF
Infraestructura_Red_Empresarial_Portfolio_Adria_Julian.pdf
```

## Uso responsable

Este laboratorio es material de estudio. Aplica estas configuraciones solo en laboratorios o en redes tuyas o que tengas permiso por escrito para administrar.

No es aceptable usar este proyecto para actividades ilegales o dañinas. El permiso para usar el código no es permiso para acceder a sistemas ajenos. Eres responsable del uso que hagas.

## Licencia

[CC BY-NC-ND 4.0](LICENSE) ([resumen](https://creativecommons.org/licenses/by-nc-nd/4.0/deed.es)). Puedes compartir el material original gratis si citas al autor. No puedes usarlo con fines comerciales ni publicar versiones modificadas.

Las versiones publicadas antes del 28 de diciembre de 2026 salieron con la licencia MIT y la conservan. Las dependencias de terceros mantienen sus propias licencias.

## Autor

Adrià Julián, estudiante de CFGS ASIR con perfil de ciberseguridad.
[Web](https://www.adriajulian.com/) · [LinkedIn](https://www.linkedin.com/in/adriajulian/)
