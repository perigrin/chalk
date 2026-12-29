# ref eq ARRAY does not prove an array: a class may be named ARRAY
# runs: | 1
use v5.44;
my $x = @ARGV ? [] : bless {}, 'ARRAY';
if (ref $x eq 'ARRAY') {
    #: $x  ArrayRef | Blessed[Ref[Hash]]
}
use Scalar::Util 'reftype';
if (reftype($x) eq 'ARRAY') {
    #: $x  ArrayRef
}
