FROM alpine:3

LABEL org.opencontainers.image.title="snmpd" \
      org.opencontainers.image.description="Net-SNMP daemon (snmpd) on a minimal, fully patched Alpine base" \
      org.opencontainers.image.licenses="MIT"

# Pull in every available security fix for the base layer, then install net-snmp.
# net-snmp-tools provides snmpwalk/snmpget for healthchecks and debugging.
RUN apk upgrade --no-cache && \
    apk add --no-cache net-snmp net-snmp-tools tzdata && \
    rm -rf /var/cache/apk/*

COPY container-files /
RUN chmod 0755 /bootstrap.sh

# Used when no config is mounted. Override with -v ...:/etc/snmp/snmpd.conf:ro
# or point SNMP_CONF_FILE at any other path.
ENV SNMP_CONF_FILE=/etc/snmp/snmpd.conf

EXPOSE 161/udp

HEALTHCHECK --interval=60s --timeout=5s --start-period=10s --retries=3 \
    CMD pgrep snmpd >/dev/null 2>&1 || exit 1

ENTRYPOINT ["/bootstrap.sh"]