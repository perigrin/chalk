sub c1 { my $x = shift; return "t" if $x; () } for my $e (c1(0), c1(1)) { print "e" } print "\n";
