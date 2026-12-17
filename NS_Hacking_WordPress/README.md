# DSP Lab: Hacking WordPress

## Panoramica dell'infrastruttura

L'ambiente è composto da tre container Docker:

- **Target:** server WordPress con Apache e PHP.
- **Attacker:** macchina Kali Linux contenente gli strumenti per le attività di penetration testing.
- **Database:** server MariaDB utilizzato da WordPress.

Le immagini Docker personalizzate dei container Target e Attacker sono pubblicate su Docker Hub e disponibili per il download.

### Immagini Docker pubblicate

| Host | Repository Docker Hub | Tag |
|---|---|---|
| Target | [ns_hacking_wordpress-target](https://hub.docker.com/r/tommaso1606/ns_hacking_wordpress-target) | `latest` |
| Attacker | [ns_hacking_wordpress-attacker](https://hub.docker.com/r/tommaso1606/ns_hacking_wordpress-attacker) | `latest` |

Per scaricare le immagini:

```bash
docker pull tommaso1606/ns_hacking_wordpress-target:latest
docker pull tommaso1606/ns_hacking_wordpress-attacker:latest
```

Il container Database utilizza invece l'immagine ufficiale:

`mariadb:10.11`

Le immagini personalizzate possono essere utilizzate direttamente tramite Docker Compose, senza dover ricostruire localmente i rispettivi Dockerfile.

---

## Target – WordPress Server

**Immagine Docker:** `tommaso1606/ns_hacking_wordpress-target:latest`

**Immagine di base:** `wordpress:6.7-php8.3-apache`

### Componenti e versioni

| Componente | Versione |
|---|---|
| WordPress | 6.7 |
| PHP | 8.3 |
| Apache HTTP Server | 2.4.62 |
| WP-CLI | 2.12.0 |

L'immagine è basata sulla distribuzione ufficiale WordPress con PHP 8.3 e Apache HTTP Server 2.4.62.

### Pacchetti aggiuntivi

Sono installati i seguenti pacchetti di sistema:

- `unzip` – gestione ed estrazione di archivi ZIP.
- `default-mysql-client` – client per la connessione al database MySQL/MariaDB.
- `tree` – visualizzazione della struttura delle directory.

### Configurazione Apache

Il VirtualHost predefinito viene sostituito con una configurazione personalizzata tramite il file:

`/etc/apache2/sites-available/000-default.conf`

La configurazione personalizzata prevede l'abilitazione di `AllowOverride` per consentire le direttive definite nei file `.htaccess`.

È inoltre prevista una configurazione che consente il Directory Listing.

### WP-CLI

È installato WP-CLI, versione **2.12.0**, disponibile globalmente tramite il comando `wp`.

### Plugin e temi

Sono predisposti i seguenti archivi ZIP:

| Componente | Versione |
|---|---|
| Mail Masta | 1.0 |
| Twenty Sixteen | 3.9 |

Gli archivi vengono copiati nella directory temporanea `/tmp` durante la build dell'immagine. La loro installazione e configurazione sono demandate allo script di inizializzazione.

### Utente locale

È presente un utente di sistema dedicato:

- **Username:** `erika`
- **Home directory:** `/home/erika`
- **Permessi home:** `755`

Nella home directory è presente un file di testo dedicato alla flag utente, con permessi di lettura per tutti (`444`).

### Inizializzazione

Lo script `/usr/local/bin/wp_setup.sh` viene utilizzato come entrypoint del container e si occupa delle operazioni di inizializzazione dell'ambiente WordPress.

### Configurazione Docker

| Parametro | Valore |
|---|---|
| IP rete interna | `172.20.0.20` |
| IP rete esterna | `172.10.0.20` |
| Porta container | `80` |
| Porta host | `${WP_PORT}` |
| Database host | `${DB_HOST}` |
| Database name | `${DB_NAME}` |

Il container è collegato a entrambe le reti Docker, interna ed esterna.

La directory `./target_data` viene montata in `/var/www/html`, consentendo la persistenza dei dati del sito WordPress.

---

## Attacker – Kali Linux

**Immagine Docker:** `tommaso1606/ns_hacking_wordpress-attacker:latest`

**Immagine di base:** `kalilinux/kali-rolling`

Il container rappresenta la macchina utilizzata per le attività di enumerazione, analisi e penetration testing del target.

### Distribuzione

| Componente | Versione |
|---|---|
| Sistema operativo | Kali Linux |
| Release | Rolling |

### Strumenti installati

| Strumento | Funzionalità |
|---|---|
| WPScan | Enumerazione e analisi di sicurezza WordPress |
| FFUF | Fuzzing di directory, file e parametri HTTP |
| Hydra | Verifica di autenticazione e credenziali |
| Netcat | Connessioni TCP/UDP e interazione di rete |
| Curl | Richieste HTTP e trasferimento dati |
| HTML2Text | Conversione di contenuti HTML in testo |
| Net-tools | Utility per l'analisi della rete |
| IPutils-ping | Verifica della raggiungibilità degli host |
| Nano | Editor di testo |

### Wordlist

Le wordlist personalizzate vengono copiate nella directory:

`/root/wordlists`

### Configurazione Docker

| Parametro | Valore |
|---|---|
| IP rete esterna | `172.10.0.10` |

Il container è collegato esclusivamente alla rete esterna `ext_net`.

Il container viene mantenuto attivo tramite il comando:

`tail -f /dev/null`

Questo consente di accedere alla macchina e utilizzare gli strumenti installati durante lo svolgimento della challenge.

---

## Database – MariaDB

**Immagine Docker:** `mariadb:10.11`

Il container database utilizza MariaDB versione **10.11**.

### Informazioni tecniche

| Componente | Versione |
|---|---|
| Database | MariaDB |
| Versione | 10.11 |

### Configurazione Docker

| Parametro | Valore |
|---|---|
| IP rete interna | `172.20.0.10` |
| Database | `${DB_NAME}` |
| Utente database | `${DB_USER}` |
| Password utente | `${DB_PASSWORD}` |
| Password root | `${DB_ROOT_PASSWORD}` |

Le credenziali vengono fornite tramite variabili d'ambiente, definite nel file `.env`.

### Persistenza dei dati

La directory:

`./db_data`

viene montata all'interno del container in:

`/var/lib/mysql`

Questo permette di mantenere i dati del database anche in caso di riavvio o ricreazione del container.

---

## Configurazione di rete

L'infrastruttura utilizza due reti Docker distinte per separare il traffico interno del database da quello esterno utilizzato per raggiungere il target.

### Rete interna – int_net

| Parametro | Valore |
|---|---|
| Subnet | `172.20.0.0/24` |
| Modalità | Internal |
| Database | `172.20.0.10` |
| Target | `172.20.0.20` |

La rete è configurata con `internal: true`, limitando la connettività esterna dei container collegati.

È utilizzata per la comunicazione tra WordPress e MariaDB.

### Rete esterna – ext_net

| Parametro | Valore |
|---|---|
| Subnet | `172.10.0.0/24` |
| Attacker | `172.10.0.10` |
| Target | `172.10.0.20` |

Questa rete permette alla macchina Attacker di comunicare con il Target.

Il database non è collegato a questa rete.

### Schema dell'infrastruttura

```text
                  ATTACKER
              172.10.0.10
                    |
                    |
              ext_net
           172.10.0.0/24
                    |
                    |
                  TARGET
              172.10.0.20
                    |
                    |
              int_net
           172.20.0.0/24
                    |
                    |
                DATABASE
              172.20.0.10
```

Il Target è l'unico container collegato contemporaneamente alle due reti e funge da punto di comunicazione tra i due segmenti.

---

## Volumi e persistenza

Sono definiti due volumi tramite bind mount:

| Directory host | Directory container | Utilizzo |
|---|---|---|
| `./db_data` | `/var/lib/mysql` | Persistenza dei dati MariaDB |
| `./target_data` | `/var/www/html` | Persistenza dei file WordPress |

I dati vengono mantenuti nelle directory locali del progetto e non dipendono dal ciclo di vita dei container.

---

##  Riepilogo dell'infrastruttura

| Host | Immagine | Componenti principali |
|---|---|---|
| Target | `tommaso1606/ns_hacking_wordpress-target:latest` | WordPress 6.7, PHP 8.3, Apache 2.4.62, WP-CLI 2.12.0 |
| Attacker | `tommaso1606/ns_hacking_wordpress-attacker:latest` | Kali Linux, WPScan, FFUF, Hydra, Netcat |
| Database | `mariadb:10.11` | MariaDB 10.11 |

**Nota:** le versioni riportate derivano dai Dockerfile, dalle immagini dichiarate e dalle informazioni tecniche fornite. Le versioni dei pacchetti installati tramite APT possono variare in funzione dei repository disponibili al momento della build. Le credenziali sono gestite tramite variabili d'ambiente e non sono riportate esplicitamente in questa documentazione.