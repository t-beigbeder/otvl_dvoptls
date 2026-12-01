FROM debian:13

ARG GOU=https://go.dev/dl/go1.26.5.linux-amd64.tar.gz
ARG VDASURL=https://github.com/t-beigbeder/vdasync/releases/download/v0.12.2-tbd/vdasync-linux-amd64-v0.12.2-tbd.tgz

USER root
RUN apt-get update \
  && apt-get install -y \
    curl \
    locales \
    openssh-client \
    rsync \
    procps \
    vim-tiny \
    bash-completion \
    git \
    python3 \
    python3-pip \
    virtualenv \
    make \
    dnsutils \
    file \
    unzip \
    c-icap \
    lsof \
  && rm -rf /var/lib/apt/lists/*

WORKDIR /tmp
RUN mkdir -p /usr/local/bin && \
  curl -fL $GOU -o go.linux-amd64.tar.gz && \
  rm -rf /usr/local/go && tar -C /usr/local -xzf go.linux-amd64.tar.gz && \
  curl -fL $VDASURL -o /tmp/vdasync.tgz && \
  tar xf /tmp/vdasync.tgz -C /usr/local/bin vdasync && \
  rm *.tgz

RUN apt-get update \
  && apt-get install -y ca-certificates \
  && curl -fsSL https://download.docker.com/linux/debian/gpg -o /etc/apt/keyrings/docker.asc \
  && echo "deb [arch=amd64 signed-by=/etc/apt/keyrings/docker.asc] https://download.docker.com/linux/debian bookworm stable" > /etc/apt/sources.list.d/download_docker_com_linux_debian.list \
  && apt-get update \
  && apt-get install -y docker-ce-cli \
  && rm -rf /var/lib/apt/lists/*

# https://wiki.debian.org/Locale#Manually
RUN sed -i "s/# en_US.UTF-8/en_US.UTF-8/" /etc/locale.gen \
  && locale-gen

RUN mkdir -p /usr/local/lib /usr/local/bin /home/dv-user \
  && curl -fL https://github.com/krallin/tini/releases/download/v0.19.0/tini-amd64 -o /usr/local/bin/tini \
  && chmod +x /usr/local/bin/tini \
  && adduser --gecos '' --disabled-password --uid 2001 --shell /bin/bash dv-user \
  && chown -R 2001:2001 /home/dv-user
COPY entrypoint.sh push_htd.sh init_dev_env.sh awf_token.sh /usr/local/bin/

USER 2001
ENV LANG=en_US.UTF-8
ENV USER=dv-user
ENV HOME=/home/dv-user
ENV SHELL=/bin/bash
ENV THEIA_DEFAULT_PLUGINS=local-dir:/home/theia/plugins
ENV USE_LOCAL_GIT=true
ENTRYPOINT ["/usr/local/bin/tini", "--", "/usr/local/bin/entrypoint.sh"]
