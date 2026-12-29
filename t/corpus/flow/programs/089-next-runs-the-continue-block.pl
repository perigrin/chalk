# next runs the continue block
use v5.44;
my $x = 1;
for my $turn (1, 2) {
    #: $x  Int | ArrayRef
    next;
}
continue { $x = [] }
