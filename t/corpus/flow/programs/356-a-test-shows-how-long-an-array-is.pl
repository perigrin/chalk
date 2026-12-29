# a test shows how long an array is
# runs: | 1
use v5.44;
my @a = (1);
push @a, [] if @ARGV;
if ( defined $a[1] ) {
    my $last = pop @a;
    #: $last  ArrayRef
}
else {
    my $last = pop @a;
    #: $last  Int
}
