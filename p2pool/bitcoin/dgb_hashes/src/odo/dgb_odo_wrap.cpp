#include <cstdint>
#include <cstring>
#include "odocrypt.h"
extern "C" {
#include "KeccakP-800-SnP.h"
}
extern "C" void dgb_odocrypt(const unsigned char* in, unsigned char* out, uint32_t key) {
    char cipher[KeccakP800_stateSizeInBytes] = {};
    std::memcpy(cipher, in, OdoCrypt::DIGEST_SIZE);
    cipher[OdoCrypt::DIGEST_SIZE] = 1;
    OdoCrypt(key).Encrypt(cipher, cipher);
    KeccakP800_Permute_12rounds(cipher);
    std::memcpy(out, cipher, 32);
}
