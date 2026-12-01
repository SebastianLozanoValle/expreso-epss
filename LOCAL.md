# expreso-epss: levantarlo en local

Solo necesitas **Git y Docker Desktop**. En Windows, corre los comandos dentro de WSL2.

```bash
git switch dev
dev/local.sh arriba
```

Abre **http://localhost:4119**. Después de cambiar código, vuelve a correr `dev/local.sh arriba`.

- Registros: `dev/local.sh dc logs -f app` · Apagar: `dev/local.sh dc down` · Borrar los datos **locales**: `dev/local.sh borrar`
- `dev/local.env` no tiene secretos: lo que dependa de un servicio externo no funciona hasta que uses una clave **de prueba**.
- **No arranques el proyecto directo** con un `.env` personal: puede apuntar a datos reales.
- Algunas direcciones externas pueden estar escritas en el código. Revísalas antes de probar formularios, pagos o envíos.

## Flujo de trabajo

1. `git switch dev && git pull`, haz el cambio, corre las pruebas y `git push origin dev`.
2. En GitHub → **Actions → CI** corren las pruebas. Si pasan, el resumen trae el enlace **Abrir el pull request de dev a main**.
3. El PR vuelve a correr las pruebas. El responsable del proyecto lo revisa y lo fusiona con **Create a merge commit** (con squash, `dev` y `main` se separan).
4. Al fusionar en `main`, **se publica solo en producción**.

**Nunca hagas push directo a `main`.** Tampoco subas `.env`, claves, copias de bases ni datos de personas.
