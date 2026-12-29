# a write that may be to a tied variable may return
use v5.44;
package Refuses {
    sub TIEHASH { return bless {}, shift }
    sub FETCH { die "no\n" }
    sub STORE { die "no\n" }
}
tie my %tied, 'Refuses';
my %plain;
my $either = @ARGV ? \%tied : \%plain;
my $x = 1;
$either->{a} = 2;
$x = [];
my $got = $either->{a};
$x = [$x];
my $y = $x;
#: $y  ArrayRef
