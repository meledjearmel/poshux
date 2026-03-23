# Réseau / diagnostic - Guide utilisateur

- **Source**: `scripts/07-network.ps1`
- **Code module**: `network` (alias historique: `pentest` → même fichier)
- **Objectif**: diagnostics réseau, HTTP et DNS rapides.

## Fonctionnalites creees et utilite

- reconnaissance réseau rapide: `ports`, `ports-common`, `netstat-listening`.
- tests HTTP: `headers`, `http`, `http-post`, `http-status`.
- investigation DNS: `dns`, `dns-reverse`, `dns-whois`.
- connectivité machine/internet: `myip`, `myip-full`, `local-ip`, `ping-host`, `tracert-host`.
- vérification TLS: `cert-info`.

## Ports et process

- `ports` : ports en ecoute.
- `ports-common` : ports frequents.
- `netstat-listening` : sockets en ecoute.

## HTTP

- `headers <url>` : recuperer en-tetes.
- `http <url>` : requete GET simple.
- `http-post <url> <payload>` : requete POST.
- `http-status <url>` : code HTTP rapidement.

## DNS

- `dns <host>` : resolution DNS.
- `dns-reverse <ip>` : reverse DNS.
- `dns-whois <domaine>` : infos whois.

## IP / connectivite

- `myip` : IP publique courte.
- `myip-full` : details IP publique.
- `local-ip` : IP locale.
- `tracert-host <host>` : traceroute.
- `ping-host <host>` : ping.

## TLS

- `cert-info <host>` : infos certificat SSL/TLS.

## Exemple rapide

- Tester headers: `headers https://example.com`
- Vérifier DNS: `dns github.com`
- Voir IP locale: `local-ip`
- Ping host: `ping-host 8.8.8.8`
