# an overloaded dereference is a call
use v5.44;
package Looks { use overload '@{}' => sub { return [{}] }, fallback => 1 }
my $o = bless \my $inner, 'Looks';
my $got = $o->[0];
#~ $got  HashRef | Undef
