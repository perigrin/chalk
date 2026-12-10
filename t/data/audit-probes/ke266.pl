my @a = ('az'); my $r = \$a[0]; for (1 .. 2) { $a[0]++; print "$$r " } print "\n";
