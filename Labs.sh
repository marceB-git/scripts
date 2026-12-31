#! /bin/bash
ip="${1}"
nombre="${2}"
vpn="$HOME/Escritorio/HTB/vpn/machines_eu-2.ovpn"
#verificamos si hay vpn de HTB
if ! pgrep -f "${vpn}" > /dev/null ; then
# Matar todas las openvpn
	sudo pkill openvpn
# Arrancar la vpn en otra ventana
	konsole -e  sudo openvpn  ${vpn}  2>/dev/null &
fi
# Cromprobar tun0 activa
ip_tun0=1
t=0
until [[ ip_tun0 -eq 0 || t -eq 30 ]] ; do
	ifconfig tun0 2>/dev/null > /dev/null
	ip_tun0=$?
	sleep 0.5
	t=$((t+=1))
done

# Si no levanta sale del script
if [[ ! ip_tun0 -eq 0 ]] ; then 
	echo "Imposible Activar VPN"
	exit 1
fi
echo '================================='
echo '=           Vpn Activa          ='
echo '================================='
#Ping al Target
c=0
p=1
until [[ p -eq 0 || c -eq 20 ]] ; do
        ping -c1 ${ip} -w 1  > /dev/null
        p=$?
        c=$((c+=1))
done

if ! [[ p -eq 0 ]] ; then
	echo "Ping no responde"
	exit 1
fi



#verifica ./zshrc
if  ! grep 'mkdir $HOME/sessions' $HOME/.zshrc -q   ; then 
# Creacion logs
	cat << 'EOF' >> $HOME/.zshrc
		FILENAME=$(date +%m_%d_%Y_%H:%M:%S).log
		cheq_tun0=1
		if [[ ! -d $HOME/sessions ]]; then
			mkdir $HOME/sessions
		fi
		ifconfig tun0 2>/dev/null > /dev/null
		cheq_tun0=$?

		#Empieza el script sesison

		if [[ -z $SCRIPT  && $cheq_tun0 -eq 0 ]]; then
			export SCRIPT="$HOME/sessions/${FILENAME}"
			script_log -q -f "${SCRIPT}"
		fi
EOF
fi


# Creacion carpetas y primer ping rapido
if [[ ! -d  $HOME/Escritorio/HTB/maquinas/${nombre} ]]; then
	mkdir $HOME/Escritorio/HTB/maquinas/${nombre}
	mkdir $HOME/Escritorio/HTB/maquinas/${nombre}/nmap
	mkdir $HOME/Escritorio/HTB/maquinas/${nombre}/script 
	cd $HOME/Escritorio/HTB/maquinas/${nombre}/nmap/
	nmap -Pn -n -p- -T4 --min-rate 3000 ${ip} -oA ${nombre}
	puertos_open=$(cat $HOME/Escritorio/HTB/maquinas/${nombre}/nmap/${nombre}.nmap | grep open | grep -v Warning | awk -F'/' '{print $1}' | paste -sd,)
	nmap -Pn -n -p ${puertos_open} ${ip} -sV --version-intensity 9 -oA Version_${nombre} > /dev/null
	grep -E '^[0-9]+/.*open' Version_${nombre}.nmap
	else 
	cd $HOME/Escritorio/HTB/maquinas/${nombre}
fi

# Creacion del script del timer para matar el openvpn 
cat << 'OEF' > /tmp/timer.sh
#! /bin/bash

respuesta=0
kdialog --msgbox "En una hora te pregunto si seguimos trabajando"/" Buen Hacking ;)"
until [[ respuesta -eq 1 ]] ; do
	sleep 3600
	kdialog --yesno "Queres seguir trabajando en la VPN de HTB?" 
	respuesta=$?
done
sudo pkill openvpn
kdialog --msgbox "Hasta la proxima"
exit 1
OEF
chmod u+x /tmp/timer.sh
nohup /tmp/timer.sh  2>/dev/null > /dev/null & 


FILENAME=$(date +%m_%d_%Y_%H:%M:%S).log
if [[ ! -d $HOME/sessions ]]; then
	mkdir $HOME/sessions
fi

#Empieza el script sesison

if [[ -z $SCRIPT ]]; then
	export SCRIPT="$HOME/sessions/${FILENAME}"
	script_log -q -f "${SCRIPT}"
fi
# Buscando vulnerabilidades

searchsploit --nmap $HOME/Escritorio/HTB/maquinas/${nombre}/nmap/Version_${nombre}.xml
echo "======================================================="
echo "=                                                     ="
echo "=         Hacer Busqueda en Notas Obsidian?           ="
echo "=                  (Y)      (N)                       ="
echo "======================================================="

read -r search
if [[ ${search} == "Y" ]] || [[ ${search} == "y" ]] ; then
	$HOME/Escritorio/HTB/vpn/Vector.sh $HOME/Escritorio/HTB/maquinas/${nombre}/nmap/Version_${nombre}.nmap
elif [[ ${search} == "N" ]] || [[ ${search} == "n" ]] ; then
	echo "Ok no se buscaran en notas"
else
	echo "No se ingreso correctamente y el programa se va a cerrar"
fi

