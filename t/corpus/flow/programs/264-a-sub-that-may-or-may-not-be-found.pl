# a sub that may or may not be found
use v5.44;
package Btn { sub new { return bless {}, shift } sub handler { return [] } }
sub other { return 1 }
my $o = Btn->new;
my $cb = $o->can('handler') || \&other;
my $got = $cb->($o);
#~ $got  Int | ArrayRef
