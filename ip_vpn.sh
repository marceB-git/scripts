#! /bin/bash
ip=$(ifconfig tun0 | grep "10.10.*" | awk '{print $2}')
printf "$ip" | xclip -selection clipboard
echo "Copiado al portapapeles: $ip"
