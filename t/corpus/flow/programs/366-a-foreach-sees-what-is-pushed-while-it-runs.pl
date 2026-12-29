# a foreach sees what is pushed while it runs
use v5.44;
my @t = (1);
for my $n (@t) {
    push @t, [] if @t < 3;
    #: $n  ArrayRef | Int
}
