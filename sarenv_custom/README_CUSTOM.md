# Cómo manejar este repo (datos grandes + personalizaciones)

Este documento explica cómo mantener el repositorio sincronizado con el **upstream original** (namurproject/SAREnv) mientras tienes datos pesados locales y documentación personalizada en tu propio espacio.

---

## ✅ Objetivos

1. **No subir datasets grandes** ni resultados generados a GitHub.
2. **Poder hacer pull de cambios del upstream** (repositorio original).
3. **Tener tu documentación y scripts privados** en una carpeta dedicada (`sarenv_custom/`).
4. **Mantener `main` lo más limpio posible**, y trabajar en ramas para tus cambios.

---

## 🧭 ¿Qué deben hacer tus compañeros cuando clonen este repo?

Esto es lo que deben hacer para no “liarse” con los datos grandes y para poder trabajar con el mismo flujo:

1. Clonar tu fork (o este repositorio directamente):

```bash
git clone https://github.com/davidscientistcom/SAREnv.git
cd SAREnv
```

2. Ejecutar el script de setup (prepara remotos, sparse checkout y evita descargas de LFS):

```bash
./sarenv_custom/setup_repo.sh
```

> ❗ Si ejecutas el script desde fuera de la carpeta del repo (por ejemplo `../SAREnv`), fallará. Asegúrate de estar en la raíz del proyecto (`cd SAREnv`) antes de correrlo.

3. (Opcional) Crear + subir una rama de trabajo:

```bash
./sarenv_custom/setup_repo.sh --branch mi-personalizacion
```

4. Generar los datos locales (no se suben ni se descargan):

```bash
./sarenv_custom/download_datasets.sh
```

> ✅ Con esto el repositorio queda listo para trabajar sin tener que descargar GB de datos desde Git LFS.

---

## 📌 Estructura actual (cómo queda)

- `sarenv_dataset/` → *datos grandes*, ahora ignorados por git.
- `results/` → *archivos generados*, ahora ignorados por git.
- `sarenv_custom/` → *tu documentación y scripts privados*.
- `origin` → repo remoto que usas para `push` (idealmente tu fork).
- `upstream` → repo original (`namurproject/SAREnv`) del que haces `fetch`.

---

## ✅ Qué se ha hecho (pasos ya aplicados)

- Añadida esta regla en `.gitignore`:

```gitignore
# Generated / downloaded artifacts (datasets, results)
sarenv_dataset/
results/
```

- Se eliminó del índice de git (pero no del disco) todo el contenido de:
  - `sarenv_dataset/`
  - `results/`

- Se creó la carpeta `sarenv_custom/` y se movieron dentro:
  - `documentación/`
  - `download_lfs_fixed.sh`
  - `lfs_list.txt`

- Se agregó remoto `upstream` apuntando a:
  - `https://github.com/namurproject/SAREnv.git`

- Se configuró el remoto `origin` para que apunte a tu fork:
  - `https://github.com/davidscientistcom/SAREnv.git`

- Se creó un script de automatización en `sarenv_custom/setup_repo.sh` para configurar remotos y sincronizar con upstream.

---

## 🔄 Flujo recomendado para trabajar

### 0) Automatiza la configuración (solo una vez)

Ejecuta el script que prepara los remotos, configura sparse checkout y evita que Git LFS intente descargar los datos grandes:

```bash
./sarenv_custom/setup_repo.sh
```

> Este script deja `origin` apuntando a tu fork (`https://github.com/davidscientistcom/SAREnv.git`) y `upstream` apuntando al original.

> También activa sparse checkout para que Git no reemplace tus datos locales en `sarenv_dataset/` o `results/`.


### 0.1) Crear y subir tu rama personal automáticamente

Puedes crear tu rama de trabajo basada en `upstream/main` y subirla a tu fork con un solo comando:

```bash
./sarenv_custom/setup_repo.sh --branch mi-personalizacion
```

Esto hará:
- crear/seleccionar la rama `mi-personalizacion` (basada en `upstream/main`)
- pushearla a `origin` con upstream tracked
- usar un stash temporal para no bloquear durante el checkout si hay cambios locales en archivos rastreados


### 1) Mantener `main` igual al upstream (limpio)

```bash
git checkout main
git fetch upstream
git reset --hard upstream/main
```

> ⚠️ Esto borra cambios locales no comprometidos en `main`.


### 2) Crea una rama para tus cambios personalizados

Si no quieres usar el script para crear la rama, puedes hacerlo manualmente:

```bash
git checkout -b mi-personalizacion
```

Guarda aquí cualquier modificación, documentación extra, notebooks, etc.


### 3) Subir tus cambios a tu repo privado

Con el script anterior ya tienes `origin` apuntando a tu fork.

```bash
git push -u origin mi-personalizacion
```

---

## 🧩 Trabajo con datasets locales (no versionados)

### ¿Por qué no tenemos los datos en git?

- Los datasets son muy grandes y no deben subirse a GitHub.
- El repositorio original usa Git LFS y su cuenta ya excedió el presupuesto, por lo que no se pueden descargar automáticamente.
- Por eso decidimos que los datos se generen/localicen **localmente** y no formen parte del historial.

### ¿Qué hace el repositorio para proteger tus datos locales?

1. Se agregó a `.gitignore`:

```gitignore
sarenv_dataset/
results/
```

2. Se usa **sparse checkout** para que Git no intente escribir en `sarenv_dataset/` y `results/` cuando haces checkout de ramas (evita sobrescribir datos locales).
3. Se usa `GIT_LFS_SKIP_SMUDGE=1` para que Git LFS no intente descargar los archivos grandes durante el checkout.

### Cómo generar/actualizar los datasets (automatizado)

Ejecuta el script de generación de datos (esto usa `data/export_all_data.py`):

```bash
./sarenv_custom/download_datasets.sh
```

Esto:
- instala dependencias desde `requirements.txt` (si no están instaladas)
- genera los datos en `sarenv_dataset/`

> 💡 Si quieres generar solo una parte, puedes editar `data/export_all_data.py` para elegir los puntos que te interesen.

---

## 🔍 ¿Qué hacer si quieres resetear todo al original?

```bash
git checkout main
git fetch upstream
git reset --hard upstream/main
```

Luego vuelve a crear tu rama personalizada para no mezclar cambios.

---

## 📌 Nota rápida: si ves algo modificado, usa

```bash
git status
```

Y mira las diferencias con:

```bash
git diff --name-status upstream/main
```

---

## 🧠 Buenas prácticas

- Mantén `main` limpio, solo con cambios aprobados upstream.
- Trabaja en ramas propias para tus experimentos.
- Mantén tu documentación propia dentro de `sarenv_custom/`.

---

¡Listo! Ahora tienes el repositorio listo para trabajar sin subir datos pesados y con un lugar claro para tus archivos privados.
