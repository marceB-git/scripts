# Scripts

Scripts orientados a la optimización de tiempo en el pentest asi como para CTFs y para la CPTS de Hack The Box

## Requisitos
- Pensado inicialmente sobre Kali Linux
- updog, nmap, searchsploit, kdialog

## Scripts

### Labs.sh
  - Abre una VPN de HTB en una terminal nueva y la guarda en background
  - Comprueba si levanto y si tenemos ip de htb
  - Hace ping al Target y responde en consecuencia
  - Activa las creaciones de Logs de cada terminal para un posterior reporte o writeup
  - Crea carpetas de trabajo con el nombre del Target
  - Realiza un NMAP rapido y guarda las respuestas para un proximo examen
  - Comprueba la db de searchsploit este al dia
  - Busca los servicios activos en busca de una vulnerabilidad registrada
  - Activa un timer de una hora para cerrar la vpn y apagar los logs de las terminales.

**Uso:**
​```bash
./Labs.sh <ip> <nombre>
​```

### Servidor.sh
  - Crea un Servidor http para transferir archivos desde linux hacia el target 
  - Lo hace desde `updog` como desde `python3` 
  - Mostrando cada archivo disponible en la carpeta seleccionada o en la actual por defecto 
  - Chequea el puerto elegido, en caso de estar ocupado busca automaticamente uno libre
  - al seleccionar el archivo a transferir lo  copia al portapapeles listo para pegar en el target.

**Uso:**
​```bash
./Servidor.sh <carpeta> <puerto>
​```

### Academy.sh
  Activa la vpn de HTB Academy directamente sin necesidad de desplazarse 

### ip_vpn.sh
copia la IP del host en la vpn de HTB
