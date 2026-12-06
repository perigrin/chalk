package V; use overload '""' => sub { "S" }; sub new { bless {}, shift } package main; my $o = V->new; print STDOUT $o, "\n"; print $o; print "\n"; printf "%s%5s|\n", $o, $o;
