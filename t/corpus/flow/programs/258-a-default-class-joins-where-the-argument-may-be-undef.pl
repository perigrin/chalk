# a default class joins where the argument may be undef
use v5.44;
package Dog { sub kind { return [] } }
package Cat { sub kind { return {} } }
package main;
sub make { my $class = shift // 'Dog'; return bless {}, $class }
my @kind;
for my $c (undef, 'Cat') { push @kind, make($c)->kind }
my ($first, $second) = @kind;
#~ $first  ArrayRef | HashRef | Undef
#~ $second  ArrayRef | HashRef | Undef
