my $s = "a1b2"; my $t = ""; while (my ($l, $d) = $s =~ /\G([a-z])(\d)/gc) { $t .= "$d$l" } print "$t\n";
