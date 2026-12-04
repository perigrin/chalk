sub c1 { my $x = shift; return "t" if $x; () } print "[", join(",", c1(0), c1(1), c1(0)), "]\n";
