#include <stdio.h>
#include <string.h>
int
main ()
{
  char buf[20+1] = "xxxxxxxxxxxxxxxxxxxx";
  int ret = snprintf (buf, 20, "xyz%2147483648d", 42);
  int nul = strlen (buf) < 20;
  printf ("ret = %d, NUL-terminated = %d\n", ret, nul);
  for (size_t i = 0; i < 20; i++)
    printf ("%02X ", (unsigned char) buf[i]);
  printf ("\n");
  return !nul;
}
/*
glibc:
ret = -1, NUL-terminated = 1
78 79 7A 00 78 78 78 78 78 78 78 78 78 78 78 78 78 78 78 78

musl libc:

macOS:

FreeBSD:

NetBSD:

OpenBSD:

Solaris:

AIX:

Cygwin:

Native Windows:

Android:

*/
