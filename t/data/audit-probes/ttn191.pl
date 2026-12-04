use strict; my $n = {a => 1}; my $v = eval { for my $e (@$n[0]) { } 1 }; print defined $v ? "v" : "died", "\n";
