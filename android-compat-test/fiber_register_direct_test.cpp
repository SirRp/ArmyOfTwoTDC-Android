#include <cstdint>
#include <cstdio>
#include <cstdlib>
#include <vector>
#include <cstddef>

struct Context {
    uint64_t x19_x29[11]{};
    uint64_t d8_d15[8]{};
    void* sp = nullptr;
    void* lr = nullptr;
};

static_assert(offsetof(Context, x19_x29) == 0);
static_assert(offsetof(Context, d8_d15) == 88);
static_assert(offsetof(Context, sp) == 152);
static_assert(offsetof(Context, lr) == 160);
static_assert(sizeof(Context) == 168);

extern "C" {
    Context main_context;
    Context test_context;
    int test_stage = 0;

    alignas(16) unsigned char test_stack[64 * 1024];

    void rex_fiber_switch(void*, void*);
    void FiberRegisterEntry();
}

int main() {
    uintptr_t top =
        reinterpret_cast<uintptr_t>(test_stack + sizeof(test_stack));

    top &= ~static_cast<uintptr_t>(15);

    test_context.sp = reinterpret_cast<void*>(top);
    test_context.lr = reinterpret_cast<void*>(FiberRegisterEntry);

    rex_fiber_switch(&main_context, &test_context);

    if (test_stage != 1) {
        std::fprintf(stderr, "FAIL: Initial context switch\n");
        return 1;
    }

    rex_fiber_switch(&main_context, &test_context);

    if (test_stage != 2) {
        std::fprintf(stderr, "FAIL: Register preservation\n");
        return 1;
    }

    std::puts("PASS: Direct ARM64 register preservation");
    return 0;
}