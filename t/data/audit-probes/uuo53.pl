my $s = "aab"; my $t = ""; for (1..3) { $s =~ /(a|b)/g; $t .= $1 } print "$t\n";
