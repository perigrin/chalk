use strict; my $n = [1]; my $v = eval { exists $n->{a}; 1 }; print defined $v ? "v" : "died", "\n";
