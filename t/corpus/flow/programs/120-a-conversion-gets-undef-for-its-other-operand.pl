# a conversion gets undef for its other operand
use v5.44;
package Name { use overload '""' => sub ($self, $other, $swap) { $main::got = $other; 'n' } }
our $got = 1;
my $text = 'a ' . bless [], 'Name';
#: $text  Str
#~ $got  Int | Undef
