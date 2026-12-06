my $r = \my $x; my $v = --$$r; print defined $v ? "[$v]" : "u", defined $$r ? "[" . $$r . "]" : "u", "\n";
