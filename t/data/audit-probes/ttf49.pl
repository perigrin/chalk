use strict; my $n = 5; my $v = eval { my $c = $$n; 1 }; print defined $v ? "v" : "died", "\n";
