my $s = ""; for my $i (1..3) { my $t = do { if ($i == 1) { "one" } elsif ($i == 2) { "two" } else { "many" } }; $s .= $t } print "$s\n";
