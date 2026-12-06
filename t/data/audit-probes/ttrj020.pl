use strict; my $n = {a => 1}; my $v = eval { my $c = join ",", @$n; 1 }; print defined $v ? "v" : "died", "\n";
