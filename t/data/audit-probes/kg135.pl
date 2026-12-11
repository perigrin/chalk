my $x = 9; my $r = \$x; print "[$x]"; my $s = sprintf("abcd%n", $$r); print "[$x]\n";
