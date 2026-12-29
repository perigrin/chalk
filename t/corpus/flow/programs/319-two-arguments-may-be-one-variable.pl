# two arguments may be one variable
use v5.44;
sub f {
    $_[0] = 1;
    $_[1] = [];
    #~ $_[0]  Int | ArrayRef | Undef
    return;
}
my $v;
f( $v, $v );
