# a weak reference may go after it was tested
use v5.44;
use Scalar::Util 'weaken';
my $c = [];
my $o = $c;
weaken $o;
my $seen = 'none';
if (defined $o) {
    undef $c;
    #~ $o  Undef | ArrayRef
    $seen = 'gone' if !defined $o;
}
