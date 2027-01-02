#include <stddef.h>
#include "skeinhash.h"
void dgb_skein(const char* input, size_t input_len, char* output) { skein_hash(input, input_len, output); }
