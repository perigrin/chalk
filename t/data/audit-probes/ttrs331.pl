use strict; my $n = [1]; my $v = eval { printf "%s", %$n; 1 }; print defined $v ? "v" : "died", "\n";
