FROM kalilinux/kali-rolling

RUN apt-get update && \
    apt-get install -y \
    curl \
    wpscan \
    nano \
    net-tools \
    ffuf \
    hydra \
    html2text \
    netcat-openbsd \
    iputils-ping && \
    rm -rf /var/lib/apt/lists/*

COPY ./wordlists /root/wordlists

CMD ["tail", "-f", "/dev/null"]