#!/bin/sh

term_handler() {
    kill -SIGTERM "$vp_pid" 2>/dev/null
    wait "$vp_pid"
    exit 0
}

trap term_handler SIGTERM SIGINT

amneziawg-go -f wg0 &
vp_pid=$!

tries=0
while ! ip link show wg0 > /dev/null 2>&1; && [ $tries -lt 20 ] do
    sleep 0.5
done

if [ $count -ge 20 ]; then
    echo "Error: Interface wg0 create timeout. Exiting..."
    kill $pid 2>/dev/null
    exit 1
fi

wg setconf /etc/amnezia/wg0.conf
ip addr add 10.8.0.2/24 dev wg0

iptables -t nat -A PREROUTING -i wg0 -p tcp --dport 25565 -j DNAT --to-destination 172.20.0.11:25565
iptables -t nat -A PREROUTING -i wg0 -p udp --dport 25565 -j DNAT --to-destination 172.20.0.11:25565
iptables -A FORWARD -i wg0 -j ACCEPT
iptables -A FORWARD -o wg0 -j ACCEPT
iptables -t nat -A POSTROUTING -o eth0 -j MASQUERADE

echo "Ready. Running..."
wait "$VP_PID"