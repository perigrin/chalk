use strict; sub f { } my $n = "name"; my $c = () = @$n; print "alive ", ref($n) || (defined $n ? "plain" : "undef"), "\n";
