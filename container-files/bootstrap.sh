#!/bin/sh

set -eu

#######################################
# Echo/log function
# Arguments:
#   String: value to log
#######################################
log() {
  if [ "$#" -gt 0 ]; then
    echo "[$(date +'%Y-%m-%d %T')] $*"
  else
    echo
  fi
}

# Honour SNMP_CONF_FILE (default /etc/snmp/snmpd.conf) when the file exists.
CONF_ARGS=""
if [ -n "${SNMP_CONF_FILE:-}" ]; then
  if [ -f "${SNMP_CONF_FILE}" ]; then
    # -C: skip the default config search path, otherwise the same file
    # (/etc/snmp/snmpd.conf) gets parsed twice and directives like
    # includeAllDisks fail with "already specified".
    CONF_ARGS="-C -c ${SNMP_CONF_FILE}"
  else
    log "WARNING: SNMP_CONF_FILE=${SNMP_CONF_FILE} not found, using snmpd defaults"
  fi
fi

# -f: foreground, -Lo: log to stdout. Any user supplied args are appended.
# shellcheck disable=SC2086
set -- snmpd -f -Lo ${CONF_ARGS} "$@"

log "$*"
exec "$@"