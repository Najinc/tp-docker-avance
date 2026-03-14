# TP - Infrastructure Docker Avancée (3 VMs)
# CHAFEI Najib - M1 IW - ESGI

Ce dépôt reconstruit l’infra distribuée sur 3 VMs à partir de l’existant récupéré en SSH, puis complété pour couvrir toutes les consignes du TP.

## 1) Architecture

- **VM APP (192.168.56.101)**
  - Traefik (HTTPS)
  - WordPress + MariaDB
  - phpMyAdmin protégé par Basic Auth
  - Keycloak (OIDC)
  - Filebeat (envoi vers Logstash)
- **VM LOGGING (192.168.56.102)**
  - Traefik (HTTPS)
  - Logstash (input beats)
  - Elasticsearch (persistance volume)
  - Kibana
- **VM MONITORING (192.168.56.103)**
  - Traefik (HTTPS)
  - Uptime Kuma

Inventaire brut: `docs/inventory/` et synthèse: `docs/inventory-summary.md`.

## 2) Arborescence

- `vm-app/` : stacks APP récupérées et normalisées
- `vm-logging/` : stack ELK récupérée et normalisée
- `vm-monitoring/` : stack monitoring créée (manquante sur VM3)
- `docs/` : inventaire et docs techniques
- `scripts/` : génération certs, trust CA, démarrage

## 3) Prérequis

- Docker + Docker Compose plugin sur chaque VM
- OpenSSL sur poste local (ou VM d’admin)
- Résolution DNS locale (fichier hosts) pour les domaines `*.local`

## 4) CA personnelle + certificats auto-signés

### Générer CA + certs Traefik

Depuis la racine du dépôt:

```bash
./scripts/generate-ca-and-certs.sh vm-app
./scripts/generate-ca-and-certs.sh vm-logging
./scripts/generate-ca-and-certs.sh vm-monitoring
```

La CA est créée dans `docs/ca/` (ignorée par Git), et les certs de VM dans `vm-*/certs/`.

### Trust de la CA

Sur chaque VM Debian/Ubuntu:

```bash
sudo ./scripts/trust-ca-debian.sh docs/ca/ca.crt
```

Sur le poste local Windows: importer `docs/ca/ca.crt` dans **Autorités de certification racines de confiance**.

## 5) Variables d’environnement

Créer les fichiers `.env` à partir des exemples:

```bash
cp vm-app/.env-example vm-app/.env
cp vm-logging/.env-example vm-logging/.env
cp vm-monitoring/.env-example vm-monitoring/.env
```

À personnaliser obligatoirement:

- Mots de passe DB / Keycloak admin
- `PMA_BASIC_AUTH_USERS` (hash htpasswd)
- Secrets OIDC WordPress (`OIDC_CLIENT_SECRET`)
- Hôtes (`*.local`) selon votre DNS/hosts

## 6) Ordre de démarrage recommandé

1. **VM LOGGING**
   - `./scripts/start-vm-stack.sh vm-logging`
2. **VM APP**
   - `./scripts/start-vm-stack.sh vm-app`
3. **VM MONITORING**
   - `./scripts/start-vm-stack.sh vm-monitoring`

Le script crée le réseau `traefik_default` si absent.

## 7) URLs attendues

- APP VM
  - `https://traefik-app.local`
  - `https://wp.local`
  - `https://pma.local`
  - `https://keycloak.local`
- LOGGING VM
  - `https://traefik-logging.local`
  - `https://kibana.local`
- MONITORING VM
  - `https://traefik-monitoring.local`
  - `https://status.local`

## 8) OIDC WordPress -> Keycloak

- Détails dans `vm-app/wordpress/oidc/README.md`
- Template client Keycloak: `vm-app/wordpress/oidc/keycloak-client-template.json`

Objectif: authentifier les utilisateurs WordPress via Keycloak (OpenID Connect/OAuth2).

## 9) Logs, persistance, sécurité

- **Logs APP**: Filebeat lit les logs conteneurs Docker et envoie vers Logstash (`LOGSTASH_HOST:LOGSTASH_PORT`)
- **Pipelines Logstash**:
  - JSON (`docker-json-*`)
  - Apache (`docker-apache-*`)
  - brut (`docker-raw-*`)
- **Persistance**:
  - MariaDB (`db_data`)
  - WordPress (`wp_data`)
  - Keycloak Postgres (`kc_db`)
  - Elasticsearch (`es_data`)
  - Uptime Kuma (`kuma_data`)
- **Sécurité Git**:
  - aucun vrai secret versionné
  - `.env` ignorés, uniquement `.env-example`
  - clés/certificats réels ignorés via `.gitignore`

## 10) Vérifications à faire

### Santé conteneurs

```bash
docker ps
```

### Trafic logs APP -> ELK

1. Générer du trafic sur WordPress/phpMyAdmin/Keycloak
2. Vérifier dans Kibana (Data Views sur `docker-*`)

### Uptime Kuma

Configurer des monitors HTTPS pour:

- `https://wp.local`
- `https://pma.local`
- `https://keycloak.local`
- `https://kibana.local`

## 11) Déploiement GitLab

Avant push:

```bash
git status
git add .
git commit -m "Rebuild TP infrastructure docker avance"
git remote add origin <gitlab-repo-url>
git push -u origin main
```

Vérifier qu’aucun `.env`, clé privée ou cert réel n’apparaît dans `git status`.
