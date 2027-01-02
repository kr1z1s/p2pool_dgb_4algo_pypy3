#include <stddef.h>
extern void scrypt_1024_1_1_256(const char*, char*);
void dgb_scrypt(const unsigned char* in, unsigned char* out) { scrypt_1024_1_1_256((const char*)in, (char*)out); }
