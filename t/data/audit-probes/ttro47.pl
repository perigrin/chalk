package V; use overload '+' => sub { 42 }; sub new { bless {}, shift } package main; my $o = V->new; my $r = eval { $o - 1 }; print defined $r ? "v" : "died", "\n";
