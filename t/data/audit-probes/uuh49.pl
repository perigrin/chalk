use strict; my $n = [1]; my $v = eval { my @k = keys %$n; 1 }; print defined $v ? "v" : "died", "\n";
