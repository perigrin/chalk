use strict; my $n = sub { 1 }; my $v = eval { my $c = $n->{k}; 1 }; print defined $v ? "v" : "died", "\n";
