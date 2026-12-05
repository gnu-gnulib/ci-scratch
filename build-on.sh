#!/bin/sh

# Copyright (C) 2024-2026 Free Software Foundation, Inc.
#
# This file is free software: you can redistribute it and/or modify
# it under the terms of the GNU General Public License as published
# by the Free Software Foundation, either version 3 of the License,
# or (at your option) any later version.
#
# This file is distributed in the hope that it will be useful,
# but WITHOUT ANY WARRANTY; without even the implied warranty of
# MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the
# GNU General Public License for more details.
#
# You should have received a copy of the GNU General Public License
# along with this program.  If not, see <https://www.gnu.org/licenses/>.

# This script builds a tarball of the package on a single platform.
# Usage: build-on.sh PACKAGE CONFIGURE_OPTIONS MAKE PREFIX PREREQUISITES

package="$1"
configure_options="$2"
make="$3"
prefix="$4"
prerequisites="$5"

set -x

case "$configure_options" in
  --host=riscv*) cross_compiling=true ;;
  *)             cross_compiling=false ;;
esac

# Build and install the prerequisites.
for prereq in $prerequisites; do
  tar xfz $prereq.tar.gz
  cd $prereq
  # --disable-shared avoids problem 1) with rpath on ELF systems, 2) with DLLs on Windows.
  ./configure $configure_options --disable-shared --prefix="$prefix" > log1 2>&1; rc=$?; cat log1; test $rc = 0 || exit 1
  $make > log2 2>&1; rc=$?; cat log2; test $rc = 0 || exit 1
  $make install > log4 2>&1; rc=$?; cat log4; test $rc = 0 || exit 1
  cd ..
done

# Plain compilation of a single program.
#${CC-gcc} -Wall -o foo foo.c || exit 1; ./foo; exit $?
${CC-gcc} -c -o ari.obj ari_asm_i386-macro.c; exit $?

# We expect to find the sources in the repository.
# testdir1: iconv problem on macOS 14.
# iconv-capabilities: investigate iconv capabilities on macOS 14.
# testdir2: testing poll.
# testdir3: supersede, canonicalize, readlink problem on Cygwin 3.3.6.
# testdir4: testing the workaround to that problem.
# testdir5: nstrftime problem on MSVC.
# testdir6: GB18030 locale problem on Solaris 11 OmniOS.
# testdir7: an experiment with perl.
# testdir8: access, euidaccess, sigaction problem on Cygwin 3.5.5.
# testdir9: sys_select-h.
# testdir10: sys_socket-h.
# testdir11: sys_un-h.
# testdir12: sys_types-h.
# testdir13: sys_stat-h.
# testdir14: isalnum_l.
# testdir15: getlocalename_l.
# testdir16: c32isalnum c32isalpha c32isgraph c32islower c32isprint c32ispunct c32isspace c32isupper c32tolower c32toupper.
# testdir17: trim.
# testdir18: vc-mtime.
# testdir19: gettext-runtime
# testdir20: stddef-h
# testdir21: open openat
# testdir22: stat-time
# testdir23: stdcountof-h
# testdir24: kwset
# testdir25: assert-h
# testdir26: all
# testdir27: nstrftime
# testdir28: issymlink, issymlinkat
# testdir29: dirent-h stdlib-h ...
# testdir30: uchar-h
# testdir31: all
# testdir32: pagealign_alloc
# testdir33: nl_langinfo
# testdir34: chown chownat fchownat lchown
# testdir35: coreutils-9.8
# testdir36: posix_spawn_file_actions_addclose
# testdir37: boot-time, readutmp
# testdir38: 200 modules
# testdir39: 20 modules
# testdir40: all
# testdir41: git-merge-changelog
# testdir42: libiconv-1.19
# testdir43: pthread_sigmask sigdelay
# testdir44: uchar-h
# testdir45: regex
# testdir46: xstrtol
# testdir47: regex
# testdir48: gzip-1.14.70
# testdir49: crypto/gc crypto/rijndael
# testdir50: iswdigit iswpunct iswxdigit mbrtowc mbsnrtowcs mbsrtowcs mbstowcs ...
# testdir51: thread-optim
# testdir52: mbs_startswith
# testdir53: mbs_startswith mcel-prefer
# testdir54: mbslen
# testdir55: mbrtowc mbrlen
# testdir56: setlocale
# testdir57: stdckdint-h
# testdir58: strerror and dependents
# testdir59: list sublist list-c++
# testdir60: hashcode-mem ...
# testdir61: sd-dlopen
# testdir62: array-omap array-oset hash-map linkedhash-map modechange acl-permissions file-has-acl dfa dirent-h alphasort
# testdir63: unistdio/ulc-vasnprintf
# testdir64: c32isprint
# testdir65: localcharset
# testdir66: dfa stat sys_stat-h timespec_get time-h gethostname
# testdir67: coreutils-9.11.274
# testdir68: c32rtomb
# testdir69: c32isprint btoc32 c32tob
# testdir70: mbrtowc wcrtomb btowc wctob
# testdir71: mktime localtime time_r
# testdir72: c-strtof c-strtod c-strtold
# testdir73: libsigsgev
# testdir74: getdate, strptime-gnu
# testdir75: servent
# testdir76: copy-file
# testdir77: vasnprintf-posix
cd testdir77 || exit 1

# Bring the time stamps into an order that will not require autoconf, automake, etc. to run again.
sleep 1; touch `find . -name aclocal.m4 -type f`
sleep 1; touch `find . -name configure -type f`
sleep 1; touch `find . -name config.h.in -type f` `find . -name config.hin -type f`
sleep 1; touch `find . -name Makefile.in -type f`
sleep 1; touch . `find . -name '*.gperf' | sed -e 's/\.gperf$/.h/'`
sleep 1; touch . `find . -name stamp-vti -type f`
sleep 1; touch . `find . -name '*.info' -type f`

mkdir build
cd build

# Configure.
CPPFLAGS="$CPPFLAGS -DCONTINUE_AFTER_ASSERT" \
FORCE_UNSAFE_CONFIGURE=1 ../configure --config-cache --with-included-libunistring $configure_options > log1 2>&1; rc=$?; cat log1; test $rc = 0 || exit 1

# Build.
$make > log2 2>&1; rc=$?; cat log2; test $rc = 0 || exit 1

if ! $cross_compiling; then
  # Run the tests.
  $make check > log3 2>&1; rc=$?; cat log3; test $rc = 0 || exit 1
fi

cd ..
