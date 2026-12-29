# blessed tells an object from what is none
# runs: | 1
use v5.44;
use Scalar::Util 'blessed';
my $x = @ARGV ? ( bless {}, 'Point' ) : [];
if ( defined blessed $x ) {
    #: $x  Blessed[Ref[Hash]]
}
else {
    #: $x  ArrayRef
}
