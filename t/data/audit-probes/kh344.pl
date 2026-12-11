our $n = 1; my $x = 5; { local *n = \$x; $n = 7; print "[$n]" } print "[$x$n]\n";
