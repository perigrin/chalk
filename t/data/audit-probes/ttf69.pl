use strict; my $n = bless [1], "P"; my $v = eval { my $c = $n->{a}; 1 }; print defined $v ? "v" : "died", "\n";
