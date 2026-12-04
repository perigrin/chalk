my @a = (1,2,3); my $s = ""; for my $e (@a) { $s .= $e; push @a, 9 if @a < 5 } print "$s\n";
