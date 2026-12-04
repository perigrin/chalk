my $s = "aab"; my $t = ""; while ($s =~ /a/g) { $t .= pos($s) . ":" . substr($s, pos($s), 1) . ";" } print "$t\n";
