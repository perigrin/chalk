use strict; my $n = [[1]]; my $v = eval { my $c = $n->[0]{b}; 1 }; print defined $v ? "v" : "died", "\n";
