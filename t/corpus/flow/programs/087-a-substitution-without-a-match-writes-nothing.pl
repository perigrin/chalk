# a substitution without a match writes nothing
# runs: | 1
use v5.44;
my $x = @ARGV ? [] : 'zzz';
$x =~ s/zzz//;
#: $x  ArrayRef | Str
