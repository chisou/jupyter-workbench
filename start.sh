#!/bin/bash

# preserve C8Y_* environment variables
tmp=$(mktemp)
env | grep C8Y_ > $tmp
# run docker, mount working directory and forward environment variables
docker run -it --rm --name jupyterlab -v "${PWD}":"/work" -p 8888:8888 --env-file $tmp jupyterlab
# remove temporary file
rm $tmp