# two values that trade places in a loop
# runs: | 1
use v5.44;
my ( $z, %h );
my $r      = \%h;
my $is_new = !$r->{a};
$h{a} = [];
for my $i ( 0 .. scalar @ARGV ) {
    ( $r->{a}, $z ) = ( $z, $r->{a} );
}
#: $z  ArrayRef | Undef
