#include <ucontext.h>
#include <cstdio>

int main() {
    ucontext_t context{};

    if (getcontext(&context) == -1) {
        return 1;
    }

    std::puts("UCONTEXT_AVAILABLE");
    return 0;
}
