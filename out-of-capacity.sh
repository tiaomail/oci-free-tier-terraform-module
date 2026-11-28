#!/usr/bin/env bash

n=0
until [ "$n" -ge 10080 ]
do
  tofu apply -auto-approve && break
  n=$((n+1))
  echo "Retry Attempt — $n"
  sleep 60
done
