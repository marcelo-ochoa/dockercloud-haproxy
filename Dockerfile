ARG UBUNTU_VERSION=24.04
FROM ubuntu:${UBUNTU_VERSION}
LABEL maintainer="marcelo.ochoa@gmail.com"

ENV DEBIAN_FRONTEND noninteractive

RUN apt update && \
    apt install -y haproxy python3 python3-venv curl rsyslog && \
    sed -i 's/#module(load="imudp")/module(load="imudp")/' /etc/rsyslog.conf && \
    sed -i 's/#input(type="imudp" port="514")/input(type="imudp" port="514")/' /etc/rsyslog.conf && \
    touch /var/log/haproxy.log && chown syslog:adm /var/log/haproxy.log

COPY . /haproxy-src
ENV PATH="/opt/venv/bin:$PATH"
RUN python3 -m venv /opt/venv && \
    cp /haproxy-src/reload.sh /reload.sh && \
    cp /haproxy-src/docker-entrypoint.sh /docker-entrypoint.sh && \
    cd /haproxy-src && \
    /opt/venv/bin/pip install -r requirements.txt && \
    /opt/venv/bin/pip install . && \
    ln -sf /opt/venv/bin/dockercloud-haproxy /usr/local/bin/dockercloud-haproxy && \
    apt autoremove -y && \
    apt clean && rm -rf /var/lib/apt/lists/* && \
    rm -rf "/tmp/*" "/root/.cache" `find / -regex '.*\.py[co]'`

ENV RSYSLOG_DESTINATION=127.0.0.1 \
    MODE=http \
    BALANCE=roundrobin \
    MAXCONN=4096 \
    OPTION="redispatch, httplog, dontlognull, forwardfor" \
    TIMEOUT="connect 5000, client 50000, server 50000" \
    STATS_PORT=1936 \
    STATS_AUTH="stats:stats" \
    SSL_BIND_OPTIONS="prefer-client-ciphers no-sslv3 no-tlsv10 no-tlsv11 no-tls-tickets" \
    SSL_BIND_CIPHERS="ECDHE-ECDSA-AES128-GCM-SHA256:ECDHE-RSA-AES128-GCM-SHA256:ECDHE-ECDSA-AES256-GCM-SHA384:ECDHE-RSA-AES256-GCM-SHA384:ECDHE-ECDSA-CHACHA20-POLY1305:ECDHE-RSA-CHACHA20-POLY1305:DHE-RSA-AES128-GCM-SHA256:DHE-RSA-AES256-GCM-SHA384" \
    SSL_BIND_CIPHERSUITES="TLS_AES_128_GCM_SHA256:TLS_AES_256_GCM_SHA384:TLS_CHACHA20_POLY1305_SHA256" \
    HEALTH_CHECK="check inter 2000 rise 2 fall 3" \
    NBPROC=1

EXPOSE 80 443 1936
ENTRYPOINT ["/bin/sh", "-c"]
CMD ["/docker-entrypoint.sh"]
