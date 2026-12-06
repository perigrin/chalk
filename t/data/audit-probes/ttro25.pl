package V; use overload '%{}' => sub { {k => "v"} }; sub new { bless [], shift } package main; my $o = V->new; print $o->{k}, join(",", keys %$o), "\n";
