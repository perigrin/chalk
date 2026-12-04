my $s = "aab"; my $t = ""; for (1..3) { $s =~ s/a/x/; $t .= $s } print "$t\n";
