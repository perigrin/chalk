use strict; my $n = "f"; sub f { 7 } my $v = eval { main->$n() }; print defined $v ? "v$v" : "died", "\n";
