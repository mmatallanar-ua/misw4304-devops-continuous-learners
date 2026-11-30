# Pruebas de estrés (JMeter)

`blacklist-stress.jmx` es el plan usado en la Entrega 4 para observar el servicio en New Relic.
Cada usuario virtual repite, sin pausas:

1. `POST /blacklists` con un correo aleatorio (201 esperado).
2. `GET /blacklists/<ese correo>` (200 esperado).
3. `GET /ping` (200 esperado).
4. En el 10 % de las iteraciones, `GET /blacklists/<correo>` con un token inválido (401 esperado).

Todo se pasa como propiedad (`-J`), así que el archivo no guarda secretos:

| Propiedad  | Por defecto | Descripción                         |
|------------|-------------|-------------------------------------|
| `host`     | `localhost` | DNS del ALB o host local            |
| `port`     | `80`        | Puerto (local: `8000`)              |
| `protocol` | `http`      |                                     |
| `token`    | (vacío)     | `STATIC_TOKEN` del ambiente         |
| `threads`  | `20`        | Usuarios virtuales                  |
| `rampup`   | `60`        | Segundos para arrancar los usuarios |
| `duration` | `300`       | Duración en segundos                |

```bash
jmeter -n -t load-tests/blacklist-stress.jmx \
  -Jhost=<dns-del-alb> -Jtoken="$STATIC_TOKEN" \
  -Jthreads=75 -Jrampup=30 -Jduration=300 \
  -l resultados.jtl -e -o reporte-html/
```

Escalones usados en la entrega: 5, 25 y 75 usuarios. El servicio se satura en unos 57 req/s.
