FROM logstash:8.19.26

ADD ./docker_start.sh /

ENTRYPOINT ["/docker_start.sh"]
