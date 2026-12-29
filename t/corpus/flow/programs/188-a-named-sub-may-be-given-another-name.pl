# a named sub may be given another name
use v5.44;
package Acc {
    sub setter { $_[1] = {}; 1 }
    for my $n (qw(name age)) { no strict 'refs'; *{"set_$n"} = \&setter }
}
my $x = 1;
#: $x  Int
Acc->set_name($x);
#~ $x  Int | HashRef
