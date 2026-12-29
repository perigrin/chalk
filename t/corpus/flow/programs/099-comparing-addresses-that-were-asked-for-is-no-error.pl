# comparing addresses that were asked for is no error
use v5.44;
use Scalar::Util 'refaddr';
my ($p, $q) = ([], {});
my ($at, $other) = (refaddr($p), refaddr($q));
#: $at  Int
my $same = $at == $other;
