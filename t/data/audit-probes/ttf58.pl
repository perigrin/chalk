use strict; my $n = [1]; my $v = eval { my ($c) = values %$n; 1 }; print defined $v ? "v" : "died", "\n";
