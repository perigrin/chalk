# positions that differ on two paths
# runs: | 1
use v5.44;
my @a = ( 1, [] );
if (@ARGV) { @a = ('abc') }
#: $a[0]  Str
#: $a[1]  ArrayRef | Undef
