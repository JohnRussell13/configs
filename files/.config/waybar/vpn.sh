#!/bin/bash

if [ "$1" = "toggle" ]; then
    status=$(protonvpn status | sed -n 's/^Status: //p')

    if [ "$status" = "Connected" ]; then
        protonvpn disconnect
    else
        protonvpn connect
    fi
else
    protonvpn status | sed -n 's/^Status: //p'
fi
