# ref of no reference is false
# runs: | a
use v5.44;
my $x = @ARGV ? [] : 1;
my $kind = ref $x;
#: $kind  Str | False
