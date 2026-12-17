#!/bin/bash

# Il blocco in background (...) & permette all'entrypoint ufficiale di avviare Apache 
# ed estrarre i file di WordPress nei volumi senza essere bloccato da questo script.
(
    # Impostazioni globali per forzare tutti i comandi come root evitando il warning
    export WP_CLI_ALLOW_ROOT=1
    cd /var/www/html
    
    echo "Avvio setup del sistema..."

    # Disabilita gli aggiornamenti automatici del core
    if ! grep -q "WP_AUTO_UPDATE_CORE" wp-config.php 2>/dev/null; then
        wp config set WP_AUTO_UPDATE_CORE false --raw
        echo "Aggiornamenti automatici del core disabilitati."
    fi

    echo "Attesa della connessione a MySQL..."
    
    # Ciclo ottimizzato: continua finché wp db check restituisce errore
    while ! wp db check --quiet 2>/dev/null; do
        echo "MySQL non ancora pronto, riprovo tra 2 secondi..."
        sleep 2
    done
    echo "Database connesso con successo!"

    if ! wp core is-installed; then
        echo "Configurazione del Lab in corso..."
        
        wp core install \
            --url="http://localhost:8080" \
            --title="Lab CTF" \
            --admin_user="admin" --admin_password="ForzaNapoli1926" \
            --admin_email="admin@lab.local"
            
        wp user create jdoe john@lab.local --role=author --user_pass=password123 \
            --first_name="John" --last_name="Doe"
            
        echo "Configurazione URL dinamico..."
        wp config set WP_HOME 'isset($_SERVER["HTTP_HOST"]) ? "http://" . $_SERVER["HTTP_HOST"] : "http://localhost:8080"' --raw
        wp config set WP_SITEURL 'isset($_SERVER["HTTP_HOST"]) ? "http://" . $_SERVER["HTTP_HOST"] : "http://localhost:8080"' --raw
        
        # Installazione plugin
        if [ -f "/tmp/mail-masta.1.0.zip" ]; then
            echo "Installazione plugin Mail Masta..."
            wp plugin install /tmp/mail-masta.1.0.zip
        else
            echo "ERRORE: mail-masta.1.0.zip non trovato in /tmp!"
        fi

        # Installazione tema
        if [ -f "/tmp/twentysixteen.3.9.zip" ]; then
            echo "Installazione tema twentysixteen..."
            wp theme install /tmp/twentysixteen.3.9.zip --activate
        else
            echo "ERRORE: twentysixteen.3.9.zip non trovato in /tmp!"
        fi
        
        # Manipolazione dei file del Tema per il directory listing (Spostato in /inc/)
        THEME_DIR="/var/www/html/wp-content/themes/twentysixteen"
        if [ -d "$THEME_DIR" ]; then
            echo "Modifico il tema per il directory listing in /inc/..."
            mkdir -p $THEME_DIR/inc
            echo "Options +Indexes" > $THEME_DIR/inc/.htaccess
            rm -f $THEME_DIR/inc/index.php $THEME_DIR/inc/index.html
            echo "flag{d1r3ct0ry_l1st1ng_1nd3x_0f_0wn3d}" > $THEME_DIR/inc/5c078ae1cd71dfbe35666443871ddefe.txt
        else
            echo "ERRORE: La cartella del tema non esiste in $THEME_DIR!"
        fi

        # 1. Imposta la Tagline (Corretti gli apici per evitare errori di escape)
        wp option update blogdescription 'A demo for experimenting with the "chill chain" on WordPress'

        # 2. Importa l'immagine UNA sola volta e ottieni l'ID
        if [ -f "/tmp/logo.png" ]; then
            LOGO_ID=$(wp media import /tmp/logo.png --porcelain)
            
            # Impostala sia come Logo che come Favicon usando lo stesso ID
            wp theme mod set custom_logo $LOGO_ID
            wp option update site_icon $LOGO_ID
        else
            echo "ERRORE: /tmp/logo.png non trovato!"
        fi

        # 4. Crea il Widget YouTube
        wp widget add custom_html sidebar-1 \
        --content='<iframe width="100%" height="315" src="https://www.youtube.com/embed/PRKbAGbTczQ" title="YouTube video player" frameborder="0" allow="accelerometer; autoplay; clipboard-write; encrypted-media; gyroscope; picture-in-picture" allowfullscreen></iframe>'
                
        # Fix Permessi Dinamici
        chown -R www-data:www-data /var/www/html/wp-content/
        
        echo "Setup completato! Ambiente vulnerabile pronto."
    else
        echo "L'ambiente era già stato configurato in precedenza."
    fi
) &

# --- RUN-TIME: Avvio del processo principale ---
exec docker-entrypoint.sh apache2-foreground