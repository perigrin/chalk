# a STORE may move the element that is written
# runs: | 1
use v5.44;
my @kept = ( 1, 2 );
package Shifts {
    sub TIEARRAY { return bless [], shift }
    sub FETCH { return 1 }
    sub FETCHSIZE { return 2 }
    sub STORE { unshift @kept, []; return }
}
tie my @tied, 'Shifts';
my $to = @ARGV ? \@tied : \@kept;
$to->[0] = 'x';
$to->[0] = 'y';
my $first = $kept[0];
#~ $first  Str | ArrayRef | Undef
