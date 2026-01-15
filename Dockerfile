FROM amneziavpn/amneziawg-go:latest

WORKDIR /workdir

RUN apk add --no-cache iptables