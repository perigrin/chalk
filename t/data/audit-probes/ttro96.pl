package Cd; sub new { my $n = 0; bless sub { ++$n }, shift } sub next { $_[0]->() } package main; my $o = Cd->new; $o->next; print $o->next, $o->(), ref($o), "\n";
