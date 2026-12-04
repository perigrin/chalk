use strict; my $n = [1]; my $v = eval { for my $k (%$n) { } 1 }; print defined $v ? "v" : "died", "\n";
