ARG BASE_IMAGE=ghcr.io/lsst-dm/docker-scipipe:9-latest
FROM $BASE_IMAGE

ARG LSST_SPLENV_REF
# EXPERIMENTAL: empty uses the python rubin-env selects.  Set (eg. "3.14") to
# create a "-py<version>" env that reads the matching per-python tarballs.
ARG LSST_PYTHON_PIN=
ARG NEW_DIR=/opt/lsst/software/stack
ARG LSST_USER=lsst
ARG LSSTINSTALL_URL=https://raw.githubusercontent.com/lsst/lsst/refs/heads/main/scripts/lsstinstall
ARG LSST_EUPS_PKGROOT_BASE_URL=https://eups.lsst.cloud/stack

USER root

RUN mkdir -p "$NEW_DIR"
RUN groupadd "$LSST_USER"
RUN useradd -g "$LSST_USER" -m "$LSST_USER"
RUN chown "${LSST_USER}:${LSST_USER}" "$NEW_DIR"

USER $LSST_USER
WORKDIR $NEW_DIR

SHELL ["/bin/bash", "-o", "pipefail", "-lc"]
RUN <<EOF
  set -e
  curl -sSL "$LSSTINSTALL_URL" | bash -s -- -S -v "${LSST_SPLENV_REF}" ${LSST_PYTHON_PIN:+-y "$LSST_PYTHON_PIN"}
  source ./loadLSST.sh
  conda clean -a -y
EOF
SHELL ["/bin/bash", "-lc"]
