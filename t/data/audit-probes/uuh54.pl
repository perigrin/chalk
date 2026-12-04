use strict; my $n = [1]; my $v = eval { delete $n->{a}; 1 }; print defined $v ? "v" : "died", "\n";
