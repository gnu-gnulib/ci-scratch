#include <stdio.h>
#include <string.h>
#include <wchar.h>
int
main ()
{
  const wchar_t invalid[2] = { 0x8FFFFFFE, 0 };
  int exitcode = 0;
  {
    char result[20+1] = "xxxxxxxxxxxxxxxxxxxx";
    int ret = snprintf (result, 20, "xyz%50ls", invalid);
    int nul = strlen (result) < 20;
    printf ("ret = %d, NUL-terminated = %d\n", ret, nul);
    for (size_t i = 0; i < 20; i++)
      printf ("%02X ", (unsigned char) result[i]);
    printf ("\n");
    if (!nul)
      exitcode = 1;
  }
  {
    char result[20+1] = "xxxxxxxxxxxxxxxxxxxx";
    int ret = snprintf (result, 20, "xyz%50d%50ls", 42, invalid);
    int nul = strlen (result) < 20;
    printf ("ret = %d, NUL-terminated = %d\n", ret, nul);
    for (size_t i = 0; i < 20; i++)
      printf ("%02X ", (unsigned char) result[i]);
    printf ("\n");
    if (!nul)
      exitcode = 1;
  }
  {
    char result[20+1] = "xxxxxxxxxxxxxxxxxxxx";
    int ret = snprintf (result, 20, "xyz%50ls%50d", invalid, 42);
    int nul = strlen (result) < 20;
    printf ("ret = %d, NUL-terminated = %d\n", ret, nul);
    for (size_t i = 0; i < 20; i++)
      printf ("%02X ", (unsigned char) result[i]);
    printf ("\n");
    if (!nul)
      exitcode = 1;
  }
  return exitcode;
}
