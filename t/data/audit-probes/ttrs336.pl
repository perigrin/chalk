use strict; my $n = [1]; my $v = eval { my $c = pack("A", %$n); 1 }; print defined $v ? "v" : "died", "\n";
