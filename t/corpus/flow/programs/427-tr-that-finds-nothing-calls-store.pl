# tr/// that finds nothing calls STORE
use v5.44;
my $x = 1;
package Tells {
    sub TIESCALAR { return bless [], shift }
    sub FETCH { return 1 }
    sub STORE { $x = []; return }
}
tie my $t, 'Tells';
$t =~ tr/a/b/;
#~ $x  ArrayRef | Int
