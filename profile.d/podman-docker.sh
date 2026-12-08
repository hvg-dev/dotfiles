# Docker-compatible tools (k3d, testcontainers, ...) talk to rootless podman.
_podman_sock="${XDG_RUNTIME_DIR:-/run/user/$(id -u)}/podman/podman.sock"
if [ -S "$_podman_sock" ] && ! [ -S /var/run/docker.sock ]; then
  export DOCKER_HOST="unix://$_podman_sock"
  export DOCKER_SOCK="$_podman_sock"   # k3d mounts this into its tools node
fi
unset _podman_sock

# k3d on rootless podman: the kubelet runs in a user namespace and needs the
# KubeletInUserNamespace feature gate, otherwise `cluster create` hangs
# (kubelet: open /dev/kmsg: operation not permitted).
k3d() {
  if [ "$1" = cluster ] && [ "$2" = create ] && [ -n "${DOCKER_SOCK:-}" ] \
     && case "$DOCKER_SOCK" in */podman/podman.sock) true;; *) false;; esac; then
    shift 2
    command k3d cluster create \
      --k3s-arg '--kubelet-arg=feature-gates=KubeletInUserNamespace=true@server:*' \
      --k3s-arg '--kubelet-arg=feature-gates=KubeletInUserNamespace=true@agent:*' \
      "$@"
  else
    command k3d "$@"
  fi
}
