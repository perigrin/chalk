use strict; my $n = {a => 1}; sub t { 1 } my $v = eval { t(@$n[0]); 1 }; print defined $v ? "v" : "died", "\n";
