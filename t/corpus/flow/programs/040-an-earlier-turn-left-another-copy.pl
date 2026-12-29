# an earlier turn left another copy
use v5.44;
my ($old, @r);
for my $turn (1, 2) {
    my $x = 1;
    push @r, \$x;
    if (@r == 2) { $x = []; $old = ${ $r[0] } }
}
#~ $old  Undef | Int | ArrayRef
