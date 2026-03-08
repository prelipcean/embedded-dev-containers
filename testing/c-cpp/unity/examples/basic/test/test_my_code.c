#include "unity.h"

int add(int a, int b);

void setUp(void) {}

void tearDown(void) {}

void test_add_simple(void) {
    TEST_ASSERT_EQUAL_INT(5, add(2, 3));
    TEST_ASSERT_EQUAL_INT(0, add(-1, 1));
}

int main(void) {
    UNITY_BEGIN();
    RUN_TEST(test_add_simple);
    return UNITY_END();
}
