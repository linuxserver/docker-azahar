# syntax=docker/dockerfile:1

FROM ghcr.io/linuxserver/baseimage-selkies:debiantrixie

# set version label
ARG BUILD_DATE
ARG VERSION
ARG AZAHAR_VERSION
LABEL build_version="Linuxserver.io version:- ${VERSION} Build-date:- ${BUILD_DATE}"
LABEL maintainer="thelamer"

ENV TITLE=Azahar \
    PIXELFLUX_WAYLAND=true

RUN \
  echo "**** add icon ****" && \
  curl -o \
    /usr/share/selkies/www/icon.png \
    https://raw.githubusercontent.com/linuxserver/docker-templates/master/linuxserver.io/img/azahar-logo.png && \
  echo "**** install packages ****" && \
  apt-get update && \
  apt-get install -y --no-install-recommends \
    libjack-jackd2-0 \
    libusb-1.0-0 && \
  echo "**** install azahar ****" && \
  if [ -z ${AZAHAR_VERSION+x} ]; then \
    AZAHAR_VERSION=$(curl -sX GET "https://api.github.com/repos/azahar-emu/azahar/releases/latest" \
    | jq -r '.tag_name'); \
  fi && \
  AZAHAR_URL=$(curl -sX GET "https://api.github.com/repos/azahar-emu/azahar/releases/tags/${AZAHAR_VERSION}" \
    | jq -er '.assets[] | select(.name == "azahar.AppImage") | .browser_download_url') && \
  mkdir /tmp/azahar && \
  curl -fo \
    /tmp/azahar/azahar.app -L \
    "${AZAHAR_URL}" && \
  cd /tmp/azahar && \
  chmod +x azahar.app && \
  ./azahar.app --appimage-extract && \
  mv \
    squashfs-root \
    /opt/azahar && \
  rm -f \
    /opt/azahar/usr/lib/libudev.so* \
    /opt/azahar/shared/lib/libudev.so* && \
  find /opt/azahar -type d -exec chmod go+rx {} + && \
  mkdir -p /usr/share/icons/hicolor/scalable/apps && \
  ln -s \
    /opt/azahar/org.azahar_emu.Azahar.svg \
    /usr/share/icons/hicolor/scalable/apps/org.azahar_emu.Azahar.svg && \
  echo "**** cleanup ****" && \
  printf \
    "Linuxserver.io version: ${VERSION}\nBuild-date: ${BUILD_DATE}" \
    > /build_version && \
  apt-get autoclean && \
  rm -rf \
    /config/.cache \
    /var/lib/apt/lists/* \
    /var/tmp/* \
    /tmp/*

# add local files
COPY root/ /

# ports and volumes
VOLUME /config
EXPOSE 3001
