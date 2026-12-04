use strict; my $n = [1]; my $v = eval { my $c = delete $n->{a}; 1 }; print defined $v ? "v" : "died", "\n";
