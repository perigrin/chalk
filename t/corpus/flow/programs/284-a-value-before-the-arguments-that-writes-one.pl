# a value before the arguments that writes one
use v5.44;
my $new;
sub node { my %n = (id => ++$new, @_); return $n{parent} }
my $got = node(parent => $new);
#~ $got  Undef | Str | Int | Inf
