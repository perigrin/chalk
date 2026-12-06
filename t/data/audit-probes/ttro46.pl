package V; use overload fallback => 0, '""' => sub { "S" }; sub new { bless {}, shift } package main; my $o = V->new; my $r = eval { $o . "x" }; print defined $r ? $r : "died", "\n";
