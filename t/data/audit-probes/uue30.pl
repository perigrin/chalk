my $i = 0; my $s = ""; { $s .= $i++; last if $i > 2; redo } print "$s\n";
