# a method named at run time
use v5.44;
my $x = 1;
package Clears { sub clear { $x = undef; return } }
my $o = bless {}, 'Clears';
my $name = 'clear';
if (defined $x) {
    $o->$name;
    #~ $x  Int | Undef
}
