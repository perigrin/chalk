my $s = "x=1"; if ((my ($p) = $s =~ /(z)/)) { print "t\n" } else { print "f\n" } if (my ($q) = $s =~ /(x)/) { print "t$q\n" }
