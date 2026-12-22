// what the compiled Oberon asks of an operating system, for the browser
typedef long long i64; typedef unsigned char u8;
#define MAXPIX 1700000
static int fb[8 + MAXPIX], back[MAXPIX], pic[MAXPIX], in[64 + 16384];
extern int ew __asm__("oll.ewidth"), eh __asm__("oll.eina");
__attribute__((import_module("env"), import_name("fopen_"))) int js_open(const char*, int w);
__attribute__((import_module("env"), import_name("fgetc_"))) int js_getc(int);
__attribute__((import_module("env"), import_name("fputc_"))) void js_putc(int, int);
__attribute__((import_module("env"), import_name("fclose_"))) void js_close(int);
__attribute__((import_module("env"), import_name("remove_"))) void js_remove(const char*);
__attribute__((import_module("env"), import_name("now_"))) double js_now(void);
int *web_fb(void) { return fb; }
int *web_in(void) { return in; }
int *web_pic(void) { return pic; }
void web_paint(int n) { const unsigned *s = (unsigned*)fb + 8; unsigned *d = (unsigned*)pic; for (int i = 0; i < n; i++) { unsigned c = s[i]; d[i] = 0xff000000u | (c & 0xff00) | (c >> 16 & 255) | (c & 255) << 16; } }   // 0RRGGBB -> the canvas's R G B A
void web_size(int w, int h) { fb[1] = w; fb[2] = h; fb[4] = 1; fb[5] = 0; ew = w; eh = h; }
char *strcpy(char *d, const char *s) { char *r = d; while ((*d++ = *s++)); return r; }
char *strcat(char *d, const char *s) { char *r = d; while (*d) d++; strcpy(d, s); return r; }
void *memcpy(void *d, const void *s, unsigned long n) { u8 *a = d; const u8 *b = s; if (!(((unsigned long)a | (unsigned long)b | n) & 3)) { int *x = d; const int *y = s; for (n >>= 2; n; n--) *x++ = *y++; } else while (n--) *a++ = *b++; return d; }
void *memset(void *d, int c, unsigned long n) { u8 *a = d; while (n--) *a++ = c; return d; }
char *getenv(const char *n) { return n[5] == 'E' ? "w" : 0; }            // EULA_ECRAN
int open(const char *n, int f, ...) { return n[2] == 'f' ? 3 : 4; }       // w.fb, w.in
i64 lseek(int d, i64 o, int w) { return d == 3 ? (8 + (i64)ew * eh) * 4 : sizeof in; }
void *mmap(void *a, i64 n, int p, int f, int d, i64 o) { return d == 3 ? (void*)fb : (void*)in; }
int munmap(void *a, i64 n) { return 0; }
int close(int d) { return 0; }
void *calloc(i64 n, i64 s) { return back; }
void *fopen(const char *n, const char *m) { return (void*)js_open(n, m[0] == 'w'); }
int fgetc(void *h) { return js_getc((int)h); }
int fputc(int c, void *h) { js_putc(c, (int)h); return c; }
int fclose(void *h) { js_close((int)h); return 0; }
int fflush(void *h) { return 0; }
int remove(const char *n) { js_remove(n); return 0; }
int clock_gettime(int c, i64 *t) { double m = js_now(); t[0] = (i64)(m / 1000); t[1] = (i64)((m - (double)t[0] * 1000) * 1e6); return 0; }
int usleep(int u) { return 0; }
__attribute__((import_module("env"), import_name("out_"))) void js_out(int);
int printf(const char *f, ...) { __builtin_va_list a; __builtin_va_start(a, f); for (; *f; f++) { if (*f != '%') { js_out(*f); continue; } f++; while (*f && (*f < 'a' || *f > 'z' || *f == 'l')) f++; if (*f == 's') { const char *s = __builtin_va_arg(a, const char*); while (*s) js_out(*s++); } else if (*f == 'd') { int v = __builtin_va_arg(a, int); char b[12]; int n = 0; unsigned u = v < 0 ? -v : v; if (v < 0) js_out('-'); do b[n++] = 48 + u % 10; while (u /= 10); while (n) js_out(b[--n]); } else if (*f == 'c') js_out(__builtin_va_arg(a, int)); else { __builtin_va_arg(a, int); js_out('?'); } } return 0; }
int putchar(int c) { js_out(c); return c; }
i64 send(int a, void *b, i64 n, int f) { return -1; }
i64 recv(int a, void *b, i64 n, int f) { return -1; }
int socket(int a, int b, int c) { return -1; }
int setsockopt(int a, int b, int c, void *d, int e) { return -1; }
int poll(void *a, i64 n, int t) { return 0; }
int listen(int a, int b) { return -1; }
int bind(int a, void *b, int c) { return -1; }
int accept4(int a, void *b, void *c, int d) { return -1; }
#define M(n) __attribute__((import_module("env"), import_name(#n))) double n(double)
M(sin); M(cos); M(exp); M(log);
double pow(double a, double b) { return exp(b * log(a)); }
