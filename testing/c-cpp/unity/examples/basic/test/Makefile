CC := gcc
CFLAGS := -I$(UNITY_ROOT)/src -I../src -Wall -Wextra -std=c99
SRC_DIR := ../src

all: test_my_code

test_my_code: test_my_code.c $(SRC_DIR)/my_code.c
	$(CC) $(CFLAGS) \
		test_my_code.c \
		$(SRC_DIR)/my_code.c \
		$(UNITY_ROOT)/src/unity.c \
		-o test_my_code

run: test_my_code
	./test_my_code

clean:
	rm -f test_my_code
