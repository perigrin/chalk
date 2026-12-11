sub g { my $s = sprintf("abcde%n", $_[0]); return 1 } my $x = 9; g($x); print "[$x]\n";
