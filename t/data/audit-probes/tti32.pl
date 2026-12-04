my $s = ""; my $i = 0; LOOP: { $s .= $i; $i++; redo LOOP if $i < 3; } $s .= "|"; my $j = 0; BLK: { $j++; last BLK if $j > 0; $s .= "no" } print "$s$j\n";
