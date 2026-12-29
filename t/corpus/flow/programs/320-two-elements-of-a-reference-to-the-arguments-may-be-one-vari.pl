# two elements of a reference to the arguments may be one variable
use v5.44;
sub f {
    my $all = \@_;
    $all->[0] = 1;
    $all->[1] = [];
    #~ $all->[0]  Int | ArrayRef | Undef
    return;
}
my $v;
f( $v, $v );
