# s/// that finds nothing calls no STORE
# runs: | 1
use v5.44;
package Refuses {
    sub TIESCALAR { return bless [], shift }
    sub FETCH { return 1 }
    sub STORE { die "no\n" }
}
tie my $t, 'Refuses';
my $x = 1;
$t =~ s/a/b/;
chomp $t;
$x = [];
#: $x  ArrayRef
