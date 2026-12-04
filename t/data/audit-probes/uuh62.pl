use strict; my $n = [[1]]; my $v = eval { my $c = $n->[0]{a}; 1 }; print defined $v ? "v" : "died", "\n";
