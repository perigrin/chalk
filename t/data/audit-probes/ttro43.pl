package V; use overload '+' => sub { $_[2] ? "sw" : "ns" }; sub new { bless {}, shift } package main; my $o = V->new; print $o + 1, 1 + $o, "\n";
