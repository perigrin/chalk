# print of a tied variable calls its FETCH
use v5.44;
my $x = 1;
package Tells {
    sub TIESCALAR { return bless [], shift }
    sub FETCH { $x = []; return '' }
}
tie my $t, 'Tells';
print $t;
#~ $x  Int | ArrayRef
