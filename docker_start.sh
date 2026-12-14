#!/bin/bash
# RO-rootfs safe: never modifies /usr/share/logstash. Builds a runtime
# config dir in /tmp and passes it to logstash via --path.settings.

set -uo pipefail

if [[ -d "/custom_config/logstash" ]] && [[ "${DEV_ENV:-false}" != "true" ]]; then
    echo "/custom_config exists on your filesystem."
    CFG=/tmp/logstash-config
    mkdir -p "$CFG"
    cp /usr/share/logstash/config/jvm.options "$CFG/jvm.options"
    cp /usr/share/logstash/config/log4j2.properties "$CFG/log4j2.properties" 2>/dev/null || true
    if [[ -f /usr/share/logstash/config/keystore ]]; then
        cp /usr/share/logstash/config/keystore "$CFG/keystore"
    fi
    cp /custom_config/logstash/logstash.yml "$CFG/logstash.yml"
    if [[ -f /custom_config/logstash/pipelines.yml ]]; then
        sed 's|/usr/share/logstash/pipeline/|/custom_config/logstash/pipeline/|g' \
            /custom_config/logstash/pipelines.yml > "$CFG/pipelines.yml"
    else
        cp -r /custom_config/logstash/pipeline "$CFG/pipeline"
    fi
    exec /usr/local/bin/docker-entrypoint --path.settings "$CFG" "$@"
fi

exec /usr/local/bin/docker-entrypoint "$@"
