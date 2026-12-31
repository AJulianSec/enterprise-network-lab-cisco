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

- **HSRPv2** está configurado en R1 y R2, pero no llega a dar redundancia: cada router lo tiene en un enlace /30 distinto. Ver [Pendiente](#pendiente).
- **OSPF** (proceso 1, área 0) entre los tres cores, que forman la adyacencia por la VLAN 99. Las rutas por defecto estáticas hacia los routers tienen distancia administrativa 200 y quedan como respaldo.
- **EtherChannel LACP** en modo `active` entre los tres cores: Po1 (CORE1–CORE3), Po2 (CORE1–CORE2) y Po3 (CORE2–CORE3).
- **STP**: CORE1 es la raíz de todas las VLAN (prioridad 24576).
- Cada switch de acceso sube al núcleo por dos trunks (Fa0/23 y Fa0/24).

## Seguridad

Gestión:

- SSH v2 como único acceso remoto (`transport input ssh`).
- ACL `SSH-ADMIN` en las líneas VTY de los cores y los switches de acceso: solo se puede entrar desde la VLAN 99. En R1 y R2 está [pendiente](#pendiente).
- Login contra RADIUS (192.168.200.38) en los switches de acceso, con usuario local de respaldo. Los cores y los routers no usan RADIUS.
- `service password-encryption`, `enable secret` y longitud mínima de contraseña de 10 caracteres en los routers.

Capa 2, en los switches de acceso:

- DHCP snooping por VLAN, activo en 9 de los 11 switches ([faltan dos](#pendiente)). Los uplinks al núcleo son puertos de confianza; los puertos de usuario tienen un límite de 30 paquetes/s.
- 802.1X contra RADIUS en los switches de cinco aulas (ASIR, DAW, SMR, Taller y Videojuegos).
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
| OSPF en R1 y R2 | Sí, con la captura de los vecinos (abajo) | No: R1 y R2 usan rutas estáticas hacia los ISP |
| ACL por departamento | Aplicadas en las SVI | Creadas en CORE1, sin aplicar |
| `enable secret` | Tipo 9 (scrypt) | Tipo 5 (MD5) |
| VLAN 400 y 450 | CPD y Exámenes | Direccionamiento idéntico; los archivos no guardan el nombre. La tabla de arriba usa Servidores y CPD |
| Firewall ASA y DMZ | Descritos en el diseño | No hay configuración de ASA |
| Dynamic ARP Inspection | Diseño teórico | No configurado |

Hay dos arreglos hechos a mano en los archivos de los cores después de exportarlos (diciembre de 2026) que aún falta probar en Packet Tracer: la ACL `SSH-ADMIN` estaba aplicada en las líneas VTY pero no definida, así que no filtraba nada, y CORE1 usaba `login` en vez de `login local`, que es lo que SSH necesita sin AAA.

Si algo no coincide, lo que se puede comprobar en este repositorio son los archivos de `Configs/`.

![Salida de show ip ospf neighbor en CORE1, CORE2, CORE3, R1 y R2, todos en estado FULL](docs/img/ospf-vecinos.png)

*Vecinos OSPF en la versión de la memoria: los cinco equipos de capa 3 en estado FULL.*

## Pendiente

- **HSRP en los cores.** Los equipos usan como puerta de enlace la SVI de CORE1 (.1), así que si CORE1 cae se quedan sin salida. El HSRP de R1 y R2 no lo evita: están en redes /30 distintas y la IP virtual 192.168.1.254 no pertenece a ninguna. La solución es configurarlo en las SVI de los cores, con la .1 como IP virtual.
- `Fa0/3` de SW-MARKETING está en la VLAN 70 (Secretaría) en vez de en la 140.
- `ip dhcp snooping` (el comando global) falta en SW-ASIR y SW-TALLER. Tienen la lista de VLAN, pero sin ese comando la protección no actúa.
- R1 y R2 aceptan SSH desde cualquier red: falta crear la ACL `SSH-ADMIN` y aplicarla en las líneas VTY.
- Dos puertos con teléfono y PC son trunk en vez de acceso con VLAN de voz: `Fa0/3` de SW-PROFESORES (nativa 100) y de SW-SECRETARIA (nativa 70). En SW-SALON, `Fa0/22` y `Gi0/1` usan la nativa 99 para la gestión de los puntos de acceso. Los EtherChannel entre cores no definen VLAN nativa, así que usan la 1.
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
