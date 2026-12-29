# a class may have a number for a name
# runs: | 1
use v5.44;
my $r = [];
my $q = $r;
bless $q, @ARGV ? '7' : '0';
#: $r  Blessed[Ref[Array]]
my $kind = 'true';
if ( !ref $r ) { $kind = undef }
#: $kind  Str | Undef
