# Darktable OpenCL Shim (Adreno 840 / non-root PRoot)

Build and install:

```sh
mkdir -p /opt/darktable-opencl
cp cl_gpu_fix.c /opt/darktable-opencl/
gcc -O2 -Wall -shared -fPIC /opt/darktable-opencl/cl_gpu_fix.c -o /opt/darktable-opencl/libcl_gpu_fix.so -Wl,--no-as-needed /usr/lib/aarch64-linux-gnu/libOpenCL.so.1 -Wl,--as-needed -ldl -pthread
cp darktable-opencl /usr/local/bin/darktable-opencl
chmod 0755 /opt/darktable-opencl/libcl_gpu_fix.so /usr/local/bin/darktable-opencl
```

Wiki: https://github.com/thecbr600/dex-linux-workstation/wiki/OpenCL-Turnip-Darktable
