
FROM endstone/endstone:0.11.15

USER root

RUN apt-get update \
    && apt-get install -y --no-install-recommends \
        libc++1 \
        libc++abi1 \
        libunwind-14 \
    && rm -rf /var/lib/apt/lists/*
