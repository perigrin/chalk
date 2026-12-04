use strict; my $n = [1]; sub rd { my $h = shift; $h->{a} } my $v = eval { rd($n); 1 }; print defined $v ? "v" : "died", "\n";
