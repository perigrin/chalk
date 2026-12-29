# a tied variable that is passed on is not read
# runs: | 1
use v5.44;
package Refuses {
    sub TIEHASH { return bless {}, shift }
    sub FETCH { die "no\n" }
    sub STORE { return }
}
tie my %h, 'Refuses';
sub fill { $_[0] = 2; return }
my ( $x, $y ) = ( 1, 1 );
fill( $h{a} );
$x = [];
for my $each ( $h{a} ) { $each = 2 }
$y = [];
#: $x  ArrayRef
#: $y  ArrayRef
