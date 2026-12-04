use strict; my $n = {a=>1}; my $v = eval { my $s = "@$n"; 1 }; print defined $v ? "v" : "died", "\n";
