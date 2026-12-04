use strict; my $n = [1]; my $v = eval { $n->{a} = 1; 1 }; print defined $v ? "v" : "died", "\n";
