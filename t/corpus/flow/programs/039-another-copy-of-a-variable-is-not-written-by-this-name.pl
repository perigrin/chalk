# another copy of a variable is not written by this name
use v5.44;
sub f ($r) {
    my $x = 1;
    if ($r) { $x = []; return $$r }
    return f(\$x);
}
my $got = f(undef);
#~ $got  Int | ArrayRef
