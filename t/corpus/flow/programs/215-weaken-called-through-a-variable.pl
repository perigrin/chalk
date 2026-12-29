# weaken called through a variable
use v5.44;
use Scalar::Util 'weaken';
my $w = \&weaken;
my $c = [];
my $o = $c;
$w->($o);
if (defined $o) {
    undef $c;
    #~ $o  Undef | ArrayRef
}
