# Cómo manejar este repo (datos grandes + personalizaciones)

Este repo es una copia mía del upstream `namurproject/SAREnv`, con dos cosas clave:

- **NO** versiono datasets pesados ni outputs generados.
- **Sí** mantengo documentación y scripts propios en `sarenv_custom/`.

---

## ✅ Qué se ha hecho (ya está listo)

### 1) Evitar que Git toque los datos grandes
- `sarenv_dataset/` y `results/` están en `.gitignore`.
- Se sacaron del índice de git (quedan intactos en disco, pero no se versionan).

### 2) Tener mi espacio privado dentro del repo
- Creé `sarenv_custom/` y ahí van:
  - `download_datasets.sh` (genera datos locales)
  - `setup_repo.sh` (configura remotos + sparse checkout)
  - `documentación/` y otros recursos privados.

### 3) Tener upstream + mi fork bien configurados
- `upstream` apunta a `https://github.com/namurproject/SAREnv.git`.
- `origin` apunta a mi fork: `https://github.com/davidscientistcom/SAREnv.git`.

---

## 🧠 Qué tienen que hacer desde ahora (pasos claros)

### 1) Clonar y preparar el repositorio (una sola vez)

```bash
git clone https://github.com/davidscientistcom/SAREnv.git
cd SAREnv
./sarenv_custom/setup_repo.sh
```

✅ Esto hace:
- agrega `upstream` (repositorio original)
- deja `origin` apuntando a mi fork
- activa **sparse checkout** para que git no toque `sarenv_dataset/` ni `results/`
- evita que Git LFS intente descargar archivos grandes

---

### 2) Crear tu rama de trabajo (recomendado)

Opción A (automático):
```bash
./sarenv_custom/setup_repo.sh --branch mi-personalizacion
```

Opción B (manual):
```bash
git fetch upstream
git checkout -b mi-personalizacion upstream/main
```

✅ En cualquiera de los dos casos:
- trabajas en una rama distinta de `main`
- `main` queda libre para sincronizar con upstream

---

### 3) Sincronizar `main` con upstream (siempre antes de empezar)

```bash
git checkout main
git fetch upstream
git reset --hard upstream/main
```

> ⚠️ Esto borra cambios locales no comprometidos en `main`.

---

### 4) Subir tus cambios (push) al fork

```bash
git push -u origin mi-personalizacion
```

---

## 📦 Generar / actualizar datasets locales (no van a Git)

```bash
./sarenv_custom/download_datasets.sh
```

✅ Esto:
- instala deps de `requirements.txt` si falta algo
- ejecuta `data/export_all_data.py`
- guarda datos en `sarenv_dataset/` (local)

---

## 🧪 Si quieres resetear todo y volver al upstream limpio

```bash
git checkout main
git fetch upstream
git reset --hard upstream/main
```

Luego vuelve a crear tu rama de trabajo (paso 2).

---

## 📝 Nota final (para evitar dolores de cabeza)

- **No comites ni intentes subir `sarenv_dataset/` o `results/`**.
- Si ves cambios en `main`, respeta el paso de sincronizar con upstream y vuelve a crear tu rama.
- Para cualquier duda, copia y pega el comando (todo está aquí para no tener que recordar nada).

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
