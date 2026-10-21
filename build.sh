docker buildx build \
	--progress=auto \
  	--build-arg UID="$(id -u)" \
  	--build-arg GID="$(id -g)" \
	-t jupyterlab \
	"$@" .
