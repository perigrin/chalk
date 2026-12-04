my $s = ""; for my $i (1..10) { if ($i % 15 == 0) { $s .= "FB" } elsif ($i % 5 == 0) { $s .= "B" } elsif ($i % 3 == 0) { $s .= "F" } else { $s .= $i } } print "$s\n";
