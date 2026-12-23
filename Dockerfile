FROM ghcr.io/openai/codex-universal:amd64-4b213374574fd025282d7c7118704e6afdaf1864@sha256:990da0a76eaf6e6bcb01b288911b8253eb4558196e8408ef3b776e0dac2f3f58
ARG org_opencontainers_image_created=undefined
ARG org_opencontainers_image_revision=undefined
LABEL \
	org.opencontainers.image.authors="Richard Davis <crashvb@gmail.com>" \
	org.opencontainers.image.base.digest="sha256:990da0a76eaf6e6bcb01b288911b8253eb4558196e8408ef3b776e0dac2f3f58" \
	org.opencontainers.image.base.name="ghcr.io/openai/codex-universal" \
	org.opencontainers.image.created="${org_opencontainers_image_created}" \
	org.opencontainers.image.description="Image containing EJBCA." \
	org.opencontainers.image.licenses="Apache-2.0" \
	org.opencontainers.image.source="https://github.com/crashvb/codex-docker" \
	org.opencontainers.image.revision="${org_opencontainers_image_revision}" \
	org.opencontainers.image.title="crashvb/codex" \
	org.opencontainers.image.url="https://github.com/crashvb/codex-docker"

# Install packages, download files ...
ENV \
	DEV_ROOT=/workspace \
	LANG=C.UTF-8 \
	LC_ALL=C.UTF-8 \
	NVM_SYMLINK_CURRENT=true \
	PATH=/root/.nvm/current/bin:${PATH} \
	TERM=xterm-256color
COPY crashvb-server27nw.sources /etc/apt/sources.list.d/
# hadolint ignore=DL3013
RUN apt-get update && \
	apt-get install --no-install-recommends --yes \
		aggregate \
		ansible-core \
		ca-certificates-server27nw \
		docker-apt \
		docker-entrypoint \
		docker-healthcheck \
		gh \
		iproute2 \
		ipset \
		iptables \
		less \
		lib-server27nw-bash \
		npm \
		python-is-python3 \
		python3-pip \
		shellcheck \
		shfmt \
		tree \
		uuid-runtime \
		xmlstarlet \
		vim \
		yq && \
	docker-apt-clean && \
	. /root/.nvm/nvm.sh && \
	nvm alias default 22 && \
	nvm use 22 && \
	npm install --global --prefix /usr/local @openai/codex mcp-searxng@2.9.0 typescript && \
	PIPX_BIN_DIR=/usr/local/bin pipx install vja && \
	install --directory --group=root --mode=0755 --owner=root "${DEV_ROOT}"

# Configure: codex
COPY codex-* /usr/local/bin/

# Configure: bash profile
RUN sed --in-place --expression="/^HISTSIZE/s/1000/9999/" --expression="/^HISTFILESIZE/s/2000/99999/" /root/.bashrc && \
	printf "set -o vi\n" >> /root/.bashrc && \
	printf "PS1='\${debian_chroot:+(\$debian_chroot)}\\\\t \[\\\\033[0;31m\]\u\[\\\\033[00m\]@\[\\\\033[7m\]\h\[\\\\033[00m\] [\w]\\\\n\$ '\n" >> /root/.bashrc && \
	touch ~/.hushlogin

# Configure: profile
RUN printf '%s\n' '#!/bin/sh' '. /root/.nvm/nvm.sh' > /etc/profile.d/nvm.sh && \
	chmod 0755 /etc/profile.d/nvm.sh && \
	printf '%s\n' '#!/bin/sh' 'export VJA_CONFIGDIR=/root/.codex/vja' > /etc/profile.d/vja.sh && \
	chmod 0755 /etc/profile.d/vja.sh

# Configure: entrypoint
COPY entrypoint.codex /etc/entrypoint.d/codex

HEALTHCHECK CMD /usr/sbin/healthcheck

ENTRYPOINT ["/usr/sbin/entrypoint"]
CMD ["/bin/bash"]
