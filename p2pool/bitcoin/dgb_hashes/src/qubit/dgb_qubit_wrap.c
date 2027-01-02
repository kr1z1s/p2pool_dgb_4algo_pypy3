extern void qubit_hash(const char*, char*);
void dgb_qubit(const unsigned char* in, unsigned char* out) { qubit_hash((const char*)in, (char*)out); }
