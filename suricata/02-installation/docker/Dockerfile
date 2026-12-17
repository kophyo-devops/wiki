# Build one image; promote the same immutable digest from UAT to production.
ARG BASE_IMAGE=ubuntu:24.04
FROM ${BASE_IMAGE}
RUN apt-get update \
    && apt-get install -y --no-install-recommends suricata suricata-update ca-certificates iproute2 iputils-ping \
    && rm -rf /var/lib/apt/lists/* \
    && command -v suricata && command -v suricatasc
ENTRYPOINT ["/usr/bin/suricata"]
