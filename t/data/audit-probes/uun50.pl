my $s = "aab"; $s =~ /a/g; my $str = "p@{[pos($s)]}"; print "$str\n";
