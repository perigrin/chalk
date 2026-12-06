package V; use overload '${}' => sub { \ "sv" }; sub new { bless [], shift } package main; my $o = V->new; print $$o, "\n";
