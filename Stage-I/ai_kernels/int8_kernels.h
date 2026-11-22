#ifndef INT8_KERNELS_H
#define INT8_KERNELS_H
#include <stddef.h>
#include <stdint.h>
// B is transposed (N rows of K signed bytes). Output is row-major, modulo 2^32.
void int8_matmul(const int8_t *a,const int8_t *bt,uint32_t *out,size_t m,size_t n,size_t k);
// Valid stride-one cross-correlation, one input channel, no padding.
void int8_conv(const int8_t *image,const int8_t *kernel,uint32_t *out,size_t h,size_t w,size_t kh,size_t kw);
#endif
