my $s = ""; my $i = 0; while ($i++ < 5) { if ($i == 2) { next } elsif ($i == 4) { last } else { $s .= $i } } print "$s$i\n";
