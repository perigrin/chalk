# a weak reference becomes undef
use v5.44;
use Scalar::Util 'weaken';
my $r = [];
my $w = $r;
weaken($w);
undef $r;
#~ $w  ArrayRef | Undef
