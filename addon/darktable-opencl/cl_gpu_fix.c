#define _GNU_SOURCE
#include <dlfcn.h>
#include <pthread.h>
#include <stddef.h>
#include <stdint.h>
#include <string.h>

#define CL_DEVICE_TYPE      0x1000
#define CL_DEVICE_NAME      0x102B
#define CL_DEVICE_TYPE_CPU  (1ULL << 1)
#define CL_DEVICE_TYPE_GPU  (1ULL << 2)
#define CL_DEVICE_NOT_FOUND -1

typedef int32_t (*clGetDeviceInfo_fn)(void *, uint32_t, size_t, void *, size_t *);

static clGetDeviceInfo_fn get_real_clGetDeviceInfo(void) {
    static clGetDeviceInfo_fn real_fn = NULL;
    static pthread_mutex_t lock = PTHREAD_MUTEX_INITIALIZER;

    clGetDeviceInfo_fn fn = __atomic_load_n(&real_fn, __ATOMIC_ACQUIRE);
    if (fn) {
        return fn;
    }

    pthread_mutex_lock(&lock);
    fn = __atomic_load_n(&real_fn, __ATOMIC_RELAXED);
    if (!fn) {
        void *lib = dlopen("/usr/lib/aarch64-linux-gnu/libOpenCL.so.1", RTLD_LAZY | RTLD_LOCAL);
        if (lib) {
            fn = (clGetDeviceInfo_fn)dlsym(lib, "clGetDeviceInfo");
            __atomic_store_n(&real_fn, fn, __ATOMIC_RELEASE);
        }
    }
    pthread_mutex_unlock(&lock);
    return fn;
}

int32_t clGetDeviceInfo(void *device, uint32_t param_name,
                        size_t param_value_size, void *param_value,
                        size_t *param_value_size_ret) {
    clGetDeviceInfo_fn real_fn = get_real_clGetDeviceInfo();
    if (!real_fn) {
        return CL_DEVICE_NOT_FOUND;
    }

    int32_t ret = real_fn(device, param_name, param_value_size,
                          param_value, param_value_size_ret);

    if (ret == 0 && param_name == CL_DEVICE_TYPE &&
        param_value != NULL && param_value_size >= sizeof(uint64_t)) {
        uint64_t *type = (uint64_t *)param_value;
        if ((*type & CL_DEVICE_TYPE_CPU) && !(*type & CL_DEVICE_TYPE_GPU)) {
            char name[512];
            size_t name_len = 0;
            if (real_fn(device, CL_DEVICE_NAME, sizeof(name) - 1, name, &name_len) == 0) {
                name[sizeof(name) - 1] = '\0';
                if (strstr(name, "Turnip Adreno") != NULL) {
                    *type = (*type & ~CL_DEVICE_TYPE_CPU) | CL_DEVICE_TYPE_GPU;
                }
            }
        }
    }
    return ret;
}
