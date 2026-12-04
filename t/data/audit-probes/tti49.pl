my $s = ""; my @a = (1, 2, 3); my $i = 0; for my $x (@a) { $s .= $x; push @a, 9 if $i++ == 0 && @a < 4 } print "$s\n";
