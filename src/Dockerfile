FROM debian:sid
RUN sed \
    -i "s/^Types: deb$/Types: deb deb-src/" \
    /etc/apt/sources.list.d/debian.sources
RUN apt update && \
    apt build-dep -y guix && \
    apt satisfy -y \
        "$(apt-cache show guix | sed -n 's/^Depends: //p')" \
        "$(apt-cache show guix | sed -n 's/^Recommends: //p')" && \
    apt install -y \
        git && \
    rm -rf /var/lib/apt/lists/*
WORKDIR /usr/src/guix
RUN git clone \
    --depth=1 \
    --single-branch \
    --branch=master \
    "https://codeberg.org/guix/guix.git" \
    .
RUN ./bootstrap && \
    ./configure && \
    make -j$(nproc) && \
    make install
RUN guix archive --authorize < ./etc/substitutes/ci.guix.gnu.org.pub && \
    guix archive --authorize < ./etc/substitutes/bordeaux.guix.gnu.org.pub
RUN groupadd --system guixbuild && \
    for i in $(seq 1 10); do \
        useradd \
            --system \
            --gid guixbuild \
            --groups guixbuild \
            --no-create-home \
            --home-dir /var/empty \
            --shell /usr/sbin/nologin \
            "guixbuilder$i"; \
    done
WORKDIR /app
COPY main.sh .
ENV PATH=/root/.config/guix/current/bin:$PATH

