FROM kalilinux/kali-rolling

RUN apt-get update && apt-get install -y --no-install-recommends \
    nmap \
    curl \
    sqlmap \
    hydra \
    nikto \
    dirb \
    netcat-openbsd \
    dnsutils \
    ffuf \
    jq \
    && rm -rf /var/lib/apt/lists/*

COPY wordlists/lab-common-passwords.txt /opt/wordlists/lab-common-passwords.txt

CMD ["/bin/bash"]