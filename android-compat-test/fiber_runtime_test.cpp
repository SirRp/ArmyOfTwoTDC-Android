#include <rex/thread/fiber.h>

#include <cstdint>
#include <cstdio>
#include <cstdlib>

using rex::thread::Fiber;

static Fiber* main_fiber = nullptr;
static int test_stage = 0;

static void Check(bool condition, const char* message) {
    if (!condition) {
        std::fprintf(stderr, "FAIL: %s\n", message);
        std::exit(1);
    }
}

static void FiberEntry(void*) {
    test_stage = 1;

    uintptr_t stack_pointer = 0;

    asm volatile(
        "mov %0, sp"
        : "=r"(stack_pointer)
    );

    Check((stack_pointer & 15) == 0,
          "Fiber stack is not 16-byte aligned");

    Fiber::SwitchTo(main_fiber);

    test_stage = 2;

    Fiber::SwitchTo(main_fiber);

    std::abort();
}

int main() {
    main_fiber = Fiber::ConvertCurrentThread();

    Check(main_fiber != nullptr,
          "ConvertCurrentThread failed");

    Fiber* test_fiber = Fiber::Create(
        64 * 1024,
        FiberEntry,
        nullptr
    );

    Check(test_fiber != nullptr,
          "Fiber::Create failed");

    Fiber::SwitchTo(test_fiber);

    Check(test_stage == 1,
          "First fiber switch failed");

    Fiber::SwitchTo(test_fiber);

    Check(test_stage == 2,
          "Fiber resume failed");

    test_fiber->Destroy();
    main_fiber->Destroy();

    std::puts("PASS: Android ARM64 fiber runtime test");

    return 0;
}