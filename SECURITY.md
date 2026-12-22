# Seguridad · Security

🌐 **Español** · [English](#english)

## Qué hay (y qué no) en este repositorio

Las configuraciones de `Configs/` son las de un **laboratorio de Packet Tracer**, no de una red real. Aun así, se publican como se haría en una empresa:

- **Ninguna contraseña ni hash se publica.** Los valores de `enable secret`, `username … secret`, `password 7`, claves RADIUS y comunidades SNMP están sustituidos por `<REDACTED>`.
  - ¿Por qué también los hashes? El **tipo 7** se descifra al instante (es un cifrado reversible, no un hash), y el **tipo 5** (MD5) se puede atacar *offline* con diccionario. Un hash publicado es casi una contraseña publicada.
- **El historial también está limpio.** El 22-12-2026 se reescribió la historia para tapar los valores que habían quedado en commits antiguos. Si alguna vez usaste una de esas contraseñas en otro sitio, cámbiala allí.
- **Comprobación automática:** el flujo [`secretos.yml`](.github/workflows/secretos.yml) hace fallar cualquier `push` o *pull request* que añada una contraseña, un hash o una clave sin tapar, incluidas las contraseñas en claro.
- GitHub tiene activados el *secret scanning* y la *push protection*.

## Cómo informar de un problema

Si ves un dato sensible que se haya escapado, usa **«Report a vulnerability»** en la pestaña [Security](https://github.com/AJulianSec/enterprise-network-lab-cisco/security/advisories/new) en lugar de abrir un issue público.

---

<a id="english"></a>
## English

The configurations in `Configs/` come from a **Packet Tracer lab**, not a real network, but they are published the way a company would: every `enable secret`, `username … secret`, `password 7`, RADIUS key and SNMP community is replaced with `<REDACTED>`. Hashes are hidden too, because Cisco **type 7** is reversible and **type 5** (MD5) can be cracked offline. The history was rewritten on 2026-12-22 so older commits are clean as well. The [`secretos.yml`](.github/workflows/secretos.yml) workflow fails any push or pull request that adds an unredacted password, hash or key, including plaintext ones. Secret scanning and push protection are enabled. To report leaked data, use **"Report a vulnerability"** in the [Security](https://github.com/AJulianSec/enterprise-network-lab-cisco/security/advisories/new) tab.
