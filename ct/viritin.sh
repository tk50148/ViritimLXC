#!/usr/bin/env bash
_cs_boot="${COMMUNITY_SCRIPTS_CORE_DIR:-$(dirname "${BASH_SOURCE[0]}")/../../core}/core/build.func"
source "$_cs_boot" 2>/dev/null || source <(curl -fsSL "${COMMUNITY_SCRIPTS_CORE_URL:-https://raw.githubusercontent.com/community-scripts/core/main}/core/build.func")

# Copyright (c) 2021-2026 community-scripts ORG
# Author: ChatGPT draft
# License: MIT
# Source: https://github.com/ollisulopuisto/viritin

APP="Viritin"
var_tags="${var_tags:-media;radio;network}"
var_cpu="${var_cpu:-1}"
var_ram="${var_ram:-256}"
var_disk="${var_disk:-4}"
var_os="${var_os:-debian}"
var_version="${var_version:-13}"
var_unprivileged="${var_unprivileged:-1}"
var_arm64="${var_arm64:-yes}"

header_info "$APP"
variables
color
catch_errors

function update_script() {
  header_info
  check_container_storage
  check_container_resources

  if [[ ! -d /opt/viritin ]]; then
    msg_error "No ${APP} Installation Found!"
    exit 1
  fi

  if check_for_gh_release "viritin" "ollisulopuisto/viritin"; then
    msg_info "Stopping Viritin"
    systemctl stop viritin
    msg_ok "Stopped Viritin"

    msg_info "Updating Viritin"
    CLEAN_INSTALL=1 CLEAN_INSTALL_KEEP="config cache db" fetch_and_deploy_gh_release "viritin" "ollisulopuisto/viritin" "prebuild" "latest" "/opt/viritin" "viritin-*-$(arch_resolve)-linux.tar.gz"
    msg_ok "Updated Viritin"

    msg_info "Starting Viritin"
    systemctl start viritin
    msg_ok "Started Viritin"
  fi

  exit
}

start
build_container
description
msg_ok "Completed successfully!\n"
echo -e "${CREATING}${GN}${APP} setup has been successfully initialized!${CL}"
echo -e "${INFO}${YW}Viritin service:${CL}"
echo -e "${GATEWAY}${BGN}http://${IP}/setupapp/YAMAHA/asp/BrowseXML/loginXML.asp${CL}"
