#include "int8_kernels.h"
#ifdef USE_XDOTP4
static uint32_t pack4(const int8_t *p) {
    return (uint32_t)(uint8_t)p[0] | (uint32_t)(uint8_t)p[1]<<8 |
           (uint32_t)(uint8_t)p[2]<<16 | (uint32_t)(uint8_t)p[3]<<24;
}
#endif
static uint32_t dot(const int8_t *x, const int8_t *y, size_t k) {
    uint32_t sum=0;
#ifdef USE_XDOTP4
    while (k>=4) {
        uint32_t part, a=pack4(x), b=pack4(y);
        __asm__ (".insn r 0x0b, 0, 0, %0, %1, %2" : "=r"(part) : "r"(a),"r"(b));
        sum+=part; x+=4; y+=4; k-=4;
    }
#endif
    while (k--) sum+=(uint32_t)((int)*x++ * (int)*y++);
    return sum;
}
void int8_matmul(const int8_t *a,const int8_t *bt,uint32_t *out,size_t m,size_t n,size_t k) {
    for(size_t i=0;i<m;i++) for(size_t j=0;j<n;j++) out[i*n+j]=dot(a+i*k,bt+j*k,k);
}
void int8_conv(const int8_t *image,const int8_t *kernel,uint32_t *out,size_t h,size_t w,size_t kh,size_t kw) {
    if(!kh || !kw || kh>h || kw>w) return;
    for(size_t i=0;i<=h-kh;i++) for(size_t j=0;j<=w-kw;j++){
        uint32_t sum=0;
        for(size_t r=0;r<kh;r++) sum+=dot(image+(i+r)*w+j,kernel+r*kw,kw);
        out[i*(w-kw+1)+j]=sum;
    }
}
