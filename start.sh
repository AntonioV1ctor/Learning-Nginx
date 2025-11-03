#!/bin/bash

docker run --network="host" -d -p 8080:80 --name nginx-reverse-proxy reverse-proxy:latest

# Para remover o container, use:
# docker rm -f nginx-reverse-proxy
