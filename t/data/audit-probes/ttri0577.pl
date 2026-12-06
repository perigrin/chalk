use strict; sub f { } my $n = sub { 7 }; my $v = eval { my @c = each %$n; 1 }; print defined $v ? "v" : "died", " ", ref($n) || (defined $n ? "plain" : "undef"), "\n";
