# a STORE that dies ends the path
# runs: | 1
use v5.44;
package Refuses {
    sub TIEHASH { return bless {}, shift }
    sub FETCH { return 1 }
    sub STORE { die "no\n" }
}
tie my %h, 'Refuses';
my $x = 1;
eval { $h{a} = 2; $x = [] };
eval { my @l = ( $h{a}, 2 ); $h{a}++; $x = [] };
#: $x  Int
