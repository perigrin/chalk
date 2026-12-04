use strict; my $n = {a => 1}; my $v = eval { my $c = defined $$n[0]; 1 }; print defined $v ? "v" : "died", "\n";
