use strict; sub f { } my $n = \"s"; push @$n, 1; print "alive ", ref($n) || (defined $n ? "plain" : "undef"), "\n";
