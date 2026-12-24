#include <stdio.h>
int main(void) { FILE *f = fopen("exe-ok.txt", "w"); if (!f) return 3; fputs("exe-ok\n", f); fclose(f); puts("exe-ok"); return 0; }
