use strict; sub f { } my $n = "name"; my $v = eval { my $c = $n->can("x"); 1 }; print defined $v ? "v" : "died", " ", ref($n) || (defined $n ? "plain" : "undef"), "\n";
