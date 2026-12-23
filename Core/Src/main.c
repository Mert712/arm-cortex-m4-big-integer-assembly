/* Authors: Esat Mert Sayici, Ibrahim Anapali */
#include <stdint.h>

extern void AssemblyCode(const char *fnumber, const char *snumber, char *rnumber);

char fnumber[] = "89999";
char snumber[] = "362";
char rnumber[512];

int main(void)
{
    AssemblyCode(fnumber, snumber, rnumber);

    for (;;);
}
