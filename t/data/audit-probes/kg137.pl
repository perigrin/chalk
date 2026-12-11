my @a = (1, 2); for (@a) { my $s = sprintf("abc%n", $_); print "[$_]" } print "[@a]\n";
