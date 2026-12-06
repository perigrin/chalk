my @s = sort { if ($a < $b) { -1 } elsif ($a > $b) { 1 } else { 0 } } 3, 1, 2; print "@s\n";
