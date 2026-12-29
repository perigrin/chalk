# redo goes back to the top with what the turn wrote
use v5.44;
my $x = 1;
my $again = 1;
for my $i (1) {
    #: $x  Int | ArrayRef
    if ($again) { $again = 0; $x = []; redo }
}
