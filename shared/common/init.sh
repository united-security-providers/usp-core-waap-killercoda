#!/bin/bash

# SPDX-FileCopyrightText: 2026 United Security Providers AG, Switzerland
#
# SPDX-License-Identifier: GPL-3.0-only

# source of truth: shared/common/init.sh (copied into scenario assets by tools/sync-shared.sh)
#
# usage (in scenario scripts): source ~/.scenario_staging/shared-init.sh
# loads common functions, scenario settings (scenario.env) and the selected core waap profile

STAGING_DIR="${STAGING_DIR:-$HOME/.scenario_staging}"

source "${STAGING_DIR}/shared-lib-common.sh"
source "${STAGING_DIR}/scenario.env"
source "${STAGING_DIR}/shared-profile.env"
source "${STAGING_DIR}/shared-lib-operator.sh"
source "${STAGING_DIR}/shared-lib-waap.sh"

# ip to reach node-ports: worker node if any (2-node scenarios), control-plane otherwise; works on killercoda and kind
NODE_IP_JSONPATH='{.items[0].status.addresses[?(@.type=="InternalIP")].address}'
NODE_IP=$(kubectl get nodes -l '!node-role.kubernetes.io/control-plane' -o jsonpath="${NODE_IP_JSONPATH}" 2> /dev/null)
[ -n "${NODE_IP}" ] || NODE_IP=$(kubectl get nodes -o jsonpath="${NODE_IP_JSONPATH}" 2> /dev/null)
[ -n "${NODE_IP}" ] || log_error "failed to determine node ip"
export NODE_IP
