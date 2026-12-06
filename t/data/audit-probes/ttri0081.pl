use strict; sub f { } my $n = {a => 1}; my $v = eval { for my $e (@$n[0, 1]) { }; 1 }; print defined $v ? "v" : "died", " ", ref($n) || (defined $n ? "plain" : "undef"), "\n";
