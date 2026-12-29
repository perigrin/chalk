# wantarray in an eval asks of the eval
use v5.44;
sub f { my $w = eval { wantarray ? 1 : [] }; return $w }
my ($got) = f();
#: $got  ArrayRef
sub g { my $w = do { wantarray ? 1 : [] }; return $w }
my ($other) = g();
#: $other  Int
