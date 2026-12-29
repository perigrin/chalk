# a write after the test ends what it proved
use v5.44;
my $x = 1;
my $clear = sub { undef $x; 1 };
if (defined $x && $clear->()) {
    #~ $x  Int | Undef
}
