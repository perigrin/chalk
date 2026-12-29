# an element and its position are one
# runs: | 1
use v5.44;
my @a = ( @ARGV ? 1 : undef, [] );
if ( defined $a[0] ) {
    my ($p) = @a;
    #: $p  Int
    my $q = shift @a;
    #: $q  Int
}
