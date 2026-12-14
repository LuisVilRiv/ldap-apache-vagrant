#!/usr/bin/env bash
set -e
export DEBIAN_FRONTEND=noninteractive
apt-get update -q
apt-get install -y -q rsync
install -d -o vagrant -g vagrant /vagrant
