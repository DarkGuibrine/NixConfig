{ writeShellScriptBin }:
writeShellScriptBin "zink-run" ''
  export MESA_LOADER_DRIVER_OVERRIDE=zink
  export GALLIUM_DRIVER=zink
  export __GLX_VENDOR_LIBRARY_NAME=mesa
  if [ -f /run/opengl-driver/share/glvnd/egl_vendor.d/50_mesa.json ]; then
    export __EGL_VENDOR_LIBRARY_FILENAMES=/run/opengl-driver/share/glvnd/egl_vendor.d/50_mesa.json
  fi
  exec "$@"
''
