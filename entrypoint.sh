#!/bin/sh
envsubst < /etc/frp/frps.template.toml > /etc/frp/frps.toml
exec frps -c /etc/frp/frps.toml
