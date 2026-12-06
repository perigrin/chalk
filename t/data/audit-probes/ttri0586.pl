use strict; sub f { } my $n = sub { 7 }; my @c = delete @$n{"a"}; print "alive ", ref($n) || (defined $n ? "plain" : "undef"), "\n";
