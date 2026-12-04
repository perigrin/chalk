my $s = "aab"; my $t = ""; while ($s =~ /a/g) { $t .= "@{[pos($s)]}" } print "$t\n";
