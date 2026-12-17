FROM wordpress:6.7-php8.3-apache 

RUN apt-get update \
    && apt-get install -y --no-install-recommends unzip default-mysql-client tree \ 
    && rm -rf /var/lib/apt/lists/*

# Impostiamo la versione come variabile d'ambiente per comodità
ENV WP_CLI_VERSION=2.12.0 

RUN curl -fsSLO https://github.com/wp-cli/wp-cli/releases/download/v${WP_CLI_VERSION}/wp-cli-${WP_CLI_VERSION}.phar \
    && chmod +x wp-cli-${WP_CLI_VERSION}.phar \
    && mv wp-cli-${WP_CLI_VERSION}.phar /usr/local/bin/wp

# VirtualHost: AllowOverride per il Directory Listing
COPY ./apache-vhost.conf /etc/apache2/sites-available/000-default.conf

# Utente per la flag
RUN useradd -ms /bin/bash erika \
    && echo "flag{unupd4t3d_plug1n_1s_4_t1ck1ng_t1m3b0mb}" > /home/erika/c5d7ff48759604e0a53b7737540359a4.txt \ 
    && chown erika:erika /home/erika/c5d7ff48759604e0a53b7737540359a4.txt \ 
    && chmod 444 /home/erika/c5d7ff48759604e0a53b7737540359a4.txt \ 
    && chmod 755 /home/erika

# Plugin Vulnerabile
COPY ./mail-masta.1.0.zip /tmp/mail-masta.1.0.zip
COPY ./twentysixteen.3.9.zip /tmp/twentysixteen.3.9.zip
COPY ./logo.png /tmp/logo.png


# Preparazione Entrypoint
COPY ./wp_setup.sh /usr/local/bin/ 
RUN chmod +x /usr/local/bin/wp_setup.sh 

ENTRYPOINT ["wp_setup.sh"]