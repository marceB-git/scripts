# Instalación de obsidian-rag + Ollama

Opcional. Agrega a `Vector.sh` la busqueda de notas relacionadas.
Todo corre en local, sin enviar las notas a ningun lado.

## Versiones probadas
|      Programa        |       Version       |  
|----------------------|---------------------|
| obsidian-notes-rag   |        1.4.3        |
| chonkie              |        1.7.0        |  *(con la 2.0 no arranca) |
| Ollama               |        0.40.26      |
| Modelo               |   nomic-embed-text  |

## 1. Ollama y el modelo
```bash
sudo apt install curl zstd pipx
curl -fsSL https://ollama.com/install.sh | sh
ollama pull nomic-embed-text
```

## 2. obsidian-rag
```bash
pipx install uv
uv tool install "obsidian-notes-rag==1.4.3" --with "chonkie<2"
```

## 3. Configuracion
```bash
obsidian-rag setup
```
- Proveedor: Ollama
- URL: `http://127.0.0.1:11434` (con `localhost` puede fallar)
- Modelo: `nomic-embed-text`
- Vault: la ruta de tu vault

## 4. Indexar y probar
```bash
obsidian-rag index --clear
obsidian-rag search "smb enum" -n 5
```
Repetir el `index --clear` cada vez que se editan notas.

## 5. Preparar el vault
- Carpetas: `Servicios/`, `Herramientas/` y `Pentest/`
- Cada nota con su linea de tags: `**Tags:** #smb #445/tcp #enum`
- Cambiar la variable `vault=` en `Vector.sh`
