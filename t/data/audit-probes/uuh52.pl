use strict; my $n = {}; my $v = eval { $n->[0] = 1; 1 }; print defined $v ? "v" : "died", "\n";
