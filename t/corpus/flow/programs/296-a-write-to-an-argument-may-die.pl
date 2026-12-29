# a write to an argument may die
use v5.44;
sub f {
    my $done = 0;
    eval { $_[0] = 5; $done = []; 1 };
    #: $done  Int | ArrayRef
    return;
}
f(1);
f( my $x );
