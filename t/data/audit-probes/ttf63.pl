use strict; my $n = {a => [1]}; my $v = eval { my $c = $n->{a}{b}; 1 }; print defined $v ? "v" : "died", "\n";
