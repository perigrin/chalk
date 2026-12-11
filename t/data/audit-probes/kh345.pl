our $n = 1; my $x = 5; *n = \$x; $n = 7; print "[$x$n]\n";
