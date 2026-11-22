#include "int8_kernels.h"
static const int8_t a[10]={-128,127,1,0,-1, 5,-7,8,-9,12};
static const int8_t bt[10]={1,-1,1,-1,2, 2,3,-4,5,-6};
static const int8_t img[12]={1,-2,3,4, 5,6,-7,8, 9,10,11,-12};
static const int8_t filter[4]={-1,2,3,-4};
static volatile uint32_t result[6];
int main(void) {
    uint32_t buf[6];
    int8_matmul(a,bt,buf,2,2,5);
    for(unsigned i=0;i<4;i++){
        int32_t reference=0;
        for(unsigned k=0;k<5;k++)reference+=(int)a[(i/2)*5+k]*(int)bt[(i%2)*5+k];
        result[i]=buf[i]; if(buf[i]!=(uint32_t)reference) return 10+i;
    }
    int8_conv(img,filter,buf,3,4,2,2);
    for(unsigned i=0;i<6;i++){
        int32_t reference=0;
        for(unsigned dy=0;dy<2;dy++)for(unsigned dx=0;dx<2;dx++)
            reference+=img[(i/3+dy)*4+i%3+dx]*filter[2*dy+dx];
        result[i]=buf[i];if(buf[i]!=(uint32_t)reference)return 20+i;
    }
    return 0;
}

