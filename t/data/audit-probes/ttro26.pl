package V; use overload '&{}' => sub { my $s = shift; sub { "called:@_" } }; sub new { bless {}, shift } package main; my $o = V->new; print $o->(1, 2), &$o(3), "\n";
