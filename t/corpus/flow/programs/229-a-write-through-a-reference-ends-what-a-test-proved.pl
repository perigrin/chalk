# a write through a reference ends what a test proved
use v5.44;
my $n = 5;
my $r = \$n;
if (defined $n) {
    $$r = undef;
    #~ $n  Int | Undef
    #: $$r  Undef
}
