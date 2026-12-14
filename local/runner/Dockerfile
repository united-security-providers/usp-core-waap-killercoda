# SPDX-FileCopyrightText: 2026 United Security Providers AG, Switzerland
#
# SPDX-License-Identifier: GPL-3.0-only

# killercoda-like "host" used to run scenarios against a local kind cluster
FROM docker.io/library/ubuntu:24.04

ARG KUBECTL_VERSION=v1.34.1
ARG HELM_VERSION=v3.19.0
ARG YQ_VERSION=v4.47.1
ARG GLOW_VERSION=2.1.1

ENV DEBIAN_FRONTEND=noninteractive LANG=C.UTF-8
# apt lists are kept on purpose: scenario scripts run "apt install" like on killercoda
RUN apt-get update \
 && apt-get install -y --no-install-recommends \
      bash-completion ca-certificates curl gettext-base git jq less openjdk-25-jre-headless \
      procps python3 socat sudo tmux vim-tiny \
 && ARCH=$(dpkg --print-architecture) \
 && curl -fsSLo /usr/local/bin/kubectl "https://dl.k8s.io/release/${KUBECTL_VERSION}/bin/linux/${ARCH}/kubectl" \
 && echo "$(curl -fsSL "https://dl.k8s.io/release/${KUBECTL_VERSION}/bin/linux/${ARCH}/kubectl.sha256")  /usr/local/bin/kubectl" | sha256sum -c - \
 && chmod +x /usr/local/bin/kubectl \
 && curl -fsSLo /tmp/helm.tgz "https://get.helm.sh/helm-${HELM_VERSION}-linux-${ARCH}.tar.gz" \
 && echo "$(curl -fsSL "https://get.helm.sh/helm-${HELM_VERSION}-linux-${ARCH}.tar.gz.sha256sum" | cut -d' ' -f1)  /tmp/helm.tgz" | sha256sum -c - \
 && tar -xzf /tmp/helm.tgz -C /usr/local/bin --strip-components=1 "linux-${ARCH}/helm" \
 && rm /tmp/helm.tgz \
 && YQ_URL="https://github.com/mikefarah/yq/releases/download/${YQ_VERSION}" \
 && curl -fsSLo /usr/local/bin/yq "${YQ_URL}/yq_linux_${ARCH}" \
 && SHA_COL=$(curl -fsSL "${YQ_URL}/checksums_hashes_order" | grep -nx 'SHA-256' | cut -d: -f1) \
 && echo "$(curl -fsSL "${YQ_URL}/checksums" | awk -v c=$((SHA_COL + 1)) -v f="yq_linux_${ARCH}" '$1 == f {print $c}')  /usr/local/bin/yq" | sha256sum -c - \
 && chmod +x /usr/local/bin/yq \
 && GLOW_URL="https://github.com/charmbracelet/glow/releases/download/v${GLOW_VERSION}" \
 && GLOW_TGZ="glow_${GLOW_VERSION}_Linux_$(echo "$ARCH" | sed 's/amd64/x86_64/').tar.gz" \
 && curl -fsSLo "/tmp/${GLOW_TGZ}" "${GLOW_URL}/${GLOW_TGZ}" \
 && (cd /tmp && curl -fsSL "${GLOW_URL}/checksums.txt" | grep " ${GLOW_TGZ}\$" | sha256sum -c -) \
 && tar -xzf "/tmp/${GLOW_TGZ}" -C /usr/local/bin --strip-components=1 --wildcards '*/glow' \
 && rm "/tmp/${GLOW_TGZ}"

WORKDIR /root
ENTRYPOINT ["/opt/kc/entrypoint.sh"]
