use strict; my $n = {}; my $v = eval { push @$n, 1; 1 }; print defined $v ? "v" : "died", "\n";
