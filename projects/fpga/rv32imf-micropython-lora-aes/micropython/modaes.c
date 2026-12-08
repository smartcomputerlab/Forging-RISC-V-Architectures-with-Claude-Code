// The "cryptolib" module: AES-128 (FIPS-197), ECB and CBC, with the API of MicroPython's own cryptolib (as on the
// ESP32), so that the same Python code encrypts here and decrypts on an ESP32 receiver:
//
//     import cryptolib
//     c = cryptolib.aes(key, 1)              key: 16 bytes; mode 1 = ECB, 2 = CBC (then IV: 16 bytes, 3rd argument)
//     ct = c.encrypt(data)                   data: a multiple of 16 bytes
//     pt = cryptolib.aes(key, 1).decrypt(ct)
//
// MicroPython's own module needs the axTLS or mbedTLS library (not in this port's build); this is a small, plain
// implementation of the standard: byte-oriented, the S-box in a table, the key schedule computed once per object.
// Checked against the FIPS-197 and NIST SP 800-38A test vectors and against an independent AES on random data
// (tools/aes_check.py). Differences from MicroPython's module: only 128-bit keys; one object may both encrypt and
// decrypt (with ECB the result is the same either way; in CBC the chaining value is shared, so use one object per
// direction, as MicroPython requires anyway). It is not hardened against timing attacks (table lookups): fine for
// a sensor's radio packets, not for keys an attacker can time on the board itself.
#include <string.h>
#include "py/runtime.h"
#include "py/objstr.h"

static const uint8_t sbox[256] = {
    0x63, 0x7c, 0x77, 0x7b, 0xf2, 0x6b, 0x6f, 0xc5, 0x30, 0x01, 0x67, 0x2b, 0xfe, 0xd7, 0xab, 0x76,
    0xca, 0x82, 0xc9, 0x7d, 0xfa, 0x59, 0x47, 0xf0, 0xad, 0xd4, 0xa2, 0xaf, 0x9c, 0xa4, 0x72, 0xc0,
    0xb7, 0xfd, 0x93, 0x26, 0x36, 0x3f, 0xf7, 0xcc, 0x34, 0xa5, 0xe5, 0xf1, 0x71, 0xd8, 0x31, 0x15,
    0x04, 0xc7, 0x23, 0xc3, 0x18, 0x96, 0x05, 0x9a, 0x07, 0x12, 0x80, 0xe2, 0xeb, 0x27, 0xb2, 0x75,
    0x09, 0x83, 0x2c, 0x1a, 0x1b, 0x6e, 0x5a, 0xa0, 0x52, 0x3b, 0xd6, 0xb3, 0x29, 0xe3, 0x2f, 0x84,
    0x53, 0xd1, 0x00, 0xed, 0x20, 0xfc, 0xb1, 0x5b, 0x6a, 0xcb, 0xbe, 0x39, 0x4a, 0x4c, 0x58, 0xcf,
    0xd0, 0xef, 0xaa, 0xfb, 0x43, 0x4d, 0x33, 0x85, 0x45, 0xf9, 0x02, 0x7f, 0x50, 0x3c, 0x9f, 0xa8,
    0x51, 0xa3, 0x40, 0x8f, 0x92, 0x9d, 0x38, 0xf5, 0xbc, 0xb6, 0xda, 0x21, 0x10, 0xff, 0xf3, 0xd2,
    0xcd, 0x0c, 0x13, 0xec, 0x5f, 0x97, 0x44, 0x17, 0xc4, 0xa7, 0x7e, 0x3d, 0x64, 0x5d, 0x19, 0x73,
    0x60, 0x81, 0x4f, 0xdc, 0x22, 0x2a, 0x90, 0x88, 0x46, 0xee, 0xb8, 0x14, 0xde, 0x5e, 0x0b, 0xdb,
    0xe0, 0x32, 0x3a, 0x0a, 0x49, 0x06, 0x24, 0x5c, 0xc2, 0xd3, 0xac, 0x62, 0x91, 0x95, 0xe4, 0x79,
    0xe7, 0xc8, 0x37, 0x6d, 0x8d, 0xd5, 0x4e, 0xa9, 0x6c, 0x56, 0xf4, 0xea, 0x65, 0x7a, 0xae, 0x08,
    0xba, 0x78, 0x25, 0x2e, 0x1c, 0xa6, 0xb4, 0xc6, 0xe8, 0xdd, 0x74, 0x1f, 0x4b, 0xbd, 0x8b, 0x8a,
    0x70, 0x3e, 0xb5, 0x66, 0x48, 0x03, 0xf6, 0x0e, 0x61, 0x35, 0x57, 0xb9, 0x86, 0xc1, 0x1d, 0x9e,
    0xe1, 0xf8, 0x98, 0x11, 0x69, 0xd9, 0x8e, 0x94, 0x9b, 0x1e, 0x87, 0xe9, 0xce, 0x55, 0x28, 0xdf,
    0x8c, 0xa1, 0x89, 0x0d, 0xbf, 0xe6, 0x42, 0x68, 0x41, 0x99, 0x2d, 0x0f, 0xb0, 0x54, 0xbb, 0x16,
};

static uint8_t inv_sbox[256];                   // filled from sbox the first time (saves 256 bytes of source)

static uint8_t xtime(uint8_t x) { return (uint8_t)((x << 1) ^ ((x & 0x80) ? 0x1b : 0)); }
static uint8_t gmul(uint8_t a, uint8_t b) {     // multiplication in GF(2^8)
    uint8_t p = 0;
    while (b) {
        if (b & 1) p ^= a;
        a = xtime(a);
        b >>= 1;
    }
    return p;
}

// the key schedule: 11 round keys of 16 bytes
static void expand_key(const uint8_t key[16], uint8_t rk[176]) {
    memcpy(rk, key, 16);
    uint8_t rcon = 1;
    for (int i = 16; i < 176; i += 4) {
        uint8_t t[4] = { rk[i - 4], rk[i - 3], rk[i - 2], rk[i - 1] };
        if (i % 16 == 0) {                      // RotWord, SubWord, Rcon
            uint8_t t0 = t[0];
            t[0] = sbox[t[1]] ^ rcon; t[1] = sbox[t[2]]; t[2] = sbox[t[3]]; t[3] = sbox[t0];
            rcon = xtime(rcon);
        }
        for (int k = 0; k < 4; k++) rk[i + k] = rk[i - 16 + k] ^ t[k];
    }
}

// the state is the 16 bytes in order: column c is s[4c .. 4c+3]
static void encrypt_block(const uint8_t rk[176], uint8_t s[16]) {
    for (int k = 0; k < 16; k++) s[k] ^= rk[k];
    for (int round = 1; round <= 10; round++) {
        uint8_t t[16];
        for (int k = 0; k < 16; k++) t[k] = sbox[s[(k + 4 * (k % 4)) % 16]];   // SubBytes + ShiftRows
        if (round < 10) {                                                     // MixColumns
            for (int c = 0; c < 16; c += 4) {
                uint8_t a0 = t[c], a1 = t[c + 1], a2 = t[c + 2], a3 = t[c + 3], x = a0 ^ a1 ^ a2 ^ a3;
                t[c] ^= x ^ xtime(a0 ^ a1);
                t[c + 1] ^= x ^ xtime(a1 ^ a2);
                t[c + 2] ^= x ^ xtime(a2 ^ a3);
                t[c + 3] ^= x ^ xtime(a3 ^ a0);
            }
        }
        for (int k = 0; k < 16; k++) s[k] = t[k] ^ rk[16 * round + k];         // AddRoundKey
    }
}

static void decrypt_block(const uint8_t rk[176], uint8_t s[16]) {
    if (inv_sbox[0] == 0) {                     // (inv_sbox[0] is 0x52 once filled)
        for (int k = 0; k < 256; k++) inv_sbox[sbox[k]] = (uint8_t)k;
    }
    for (int k = 0; k < 16; k++) s[k] ^= rk[160 + k];
    for (int round = 9; round >= 0; round--) {
        uint8_t t[16];
        for (int k = 0; k < 16; k++) t[(k + 4 * (k % 4)) % 16] = inv_sbox[s[k]]; // InvShiftRows + InvSubBytes
        for (int k = 0; k < 16; k++) t[k] ^= rk[16 * round + k];               // AddRoundKey
        if (round > 0) {                                                       // InvMixColumns
            for (int c = 0; c < 16; c += 4) {
                uint8_t a0 = t[c], a1 = t[c + 1], a2 = t[c + 2], a3 = t[c + 3];
                t[c] = gmul(a0, 14) ^ gmul(a1, 11) ^ gmul(a2, 13) ^ gmul(a3, 9);
                t[c + 1] = gmul(a0, 9) ^ gmul(a1, 14) ^ gmul(a2, 11) ^ gmul(a3, 13);
                t[c + 2] = gmul(a0, 13) ^ gmul(a1, 9) ^ gmul(a2, 14) ^ gmul(a3, 11);
                t[c + 3] = gmul(a0, 11) ^ gmul(a1, 13) ^ gmul(a2, 9) ^ gmul(a3, 14);
            }
        }
        memcpy(s, t, 16);
    }
}

// ---------------------------------------------------------------------------------------------- cryptolib.aes

#define MODE_ECB 1
#define MODE_CBC 2

typedef struct {
    mp_obj_base_t base;
    uint8_t mode;
    uint8_t rk[176];
    uint8_t iv[16];                             // CBC: the chaining value
} aes_obj_t;

static const mp_obj_type_t aes_type;

static mp_obj_t aes_make_new(const mp_obj_type_t *type, size_t n_args, size_t n_kw, const mp_obj_t *args) {
    mp_arg_check_num(n_args, n_kw, 2, 3, false);
    mp_buffer_info_t key;
    mp_get_buffer_raise(args[0], &key, MP_BUFFER_READ);
    if (key.len != 16) {
        mp_raise_ValueError(MP_ERROR_TEXT("key must be 16 bytes (AES-128)"));
    }
    mp_int_t mode = mp_obj_get_int(args[1]);
    if (mode != MODE_ECB && mode != MODE_CBC) {
        mp_raise_ValueError(MP_ERROR_TEXT("mode: 1 (ECB) or 2 (CBC)"));
    }
    aes_obj_t *o = mp_obj_malloc(aes_obj_t, type);
    o->mode = (uint8_t)mode;
    expand_key(key.buf, o->rk);
    memset(o->iv, 0, 16);
    if (n_args > 2 && args[2] != mp_const_none) {
        mp_buffer_info_t iv;
        mp_get_buffer_raise(args[2], &iv, MP_BUFFER_READ);
        if (iv.len != 16) {
            mp_raise_ValueError(MP_ERROR_TEXT("IV must be 16 bytes"));
        }
        memcpy(o->iv, iv.buf, 16);
    } else if (mode == MODE_CBC) {
        mp_raise_ValueError(MP_ERROR_TEXT("CBC needs an IV"));
    }
    return MP_OBJ_FROM_PTR(o);
}

static mp_obj_t aes_process(size_t n_args, const mp_obj_t *args, bool encrypt) {
    aes_obj_t *o = MP_OBJ_TO_PTR(args[0]);
    mp_buffer_info_t in;
    mp_get_buffer_raise(args[1], &in, MP_BUFFER_READ);
    if (in.len % 16 != 0) {
        mp_raise_ValueError(MP_ERROR_TEXT("blksize % 16"));
    }
    vstr_t v;
    uint8_t *out;
    mp_buffer_info_t outbuf;
    if (n_args > 2 && args[2] != mp_const_none) {           // encrypt(in, out): into a buffer given
        mp_get_buffer_raise(args[2], &outbuf, MP_BUFFER_WRITE);
        if (outbuf.len < in.len) {
            mp_raise_ValueError(MP_ERROR_TEXT("output too small"));
        }
        out = outbuf.buf;
    } else {
        vstr_init_len(&v, in.len);
        out = (uint8_t *)v.buf;
    }
    const uint8_t *src = in.buf;
    for (size_t k = 0; k < in.len; k += 16) {
        uint8_t b[16];
        memcpy(b, src + k, 16);
        if (encrypt) {
            if (o->mode == MODE_CBC) {
                for (int i = 0; i < 16; i++) b[i] ^= o->iv[i];
            }
            encrypt_block(o->rk, b);
            if (o->mode == MODE_CBC) {
                memcpy(o->iv, b, 16);
            }
        } else {
            uint8_t c[16];
            memcpy(c, b, 16);
            decrypt_block(o->rk, b);
            if (o->mode == MODE_CBC) {
                for (int i = 0; i < 16; i++) b[i] ^= o->iv[i];
                memcpy(o->iv, c, 16);
            }
        }
        memcpy(out + k, b, 16);
    }
    if (n_args > 2 && args[2] != mp_const_none) {
        return mp_const_none;
    }
    return mp_obj_new_bytes_from_vstr(&v);
}

static mp_obj_t aes_encrypt(size_t n_args, const mp_obj_t *args) { return aes_process(n_args, args, true); }
static MP_DEFINE_CONST_FUN_OBJ_VAR_BETWEEN(aes_encrypt_obj, 2, 3, aes_encrypt);
static mp_obj_t aes_decrypt(size_t n_args, const mp_obj_t *args) { return aes_process(n_args, args, false); }
static MP_DEFINE_CONST_FUN_OBJ_VAR_BETWEEN(aes_decrypt_obj, 2, 3, aes_decrypt);

static const mp_rom_map_elem_t aes_locals_table[] = {
    { MP_ROM_QSTR(MP_QSTR_encrypt), MP_ROM_PTR(&aes_encrypt_obj) },
    { MP_ROM_QSTR(MP_QSTR_decrypt), MP_ROM_PTR(&aes_decrypt_obj) },
};
static MP_DEFINE_CONST_DICT(aes_locals, aes_locals_table);

static MP_DEFINE_CONST_OBJ_TYPE(aes_type, MP_QSTR_aes, MP_TYPE_FLAG_NONE, make_new, aes_make_new, locals_dict, &aes_locals);

static const mp_rom_map_elem_t cryptolib_globals_table[] = {
    { MP_ROM_QSTR(MP_QSTR___name__), MP_ROM_QSTR(MP_QSTR_cryptolib) },
    { MP_ROM_QSTR(MP_QSTR_aes), MP_ROM_PTR(&aes_type) },
};
static MP_DEFINE_CONST_DICT(cryptolib_globals, cryptolib_globals_table);

const mp_obj_module_t cryptolib_module = {
    .base = { &mp_type_module },
    .globals = (mp_obj_dict_t *)&cryptolib_globals,
};
MP_REGISTER_MODULE(MP_QSTR_cryptolib, cryptolib_module);
