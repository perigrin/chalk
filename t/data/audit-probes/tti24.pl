my @q = (1); my $s = ""; while (defined(my $n = shift @q)) { $s .= $n; push @q, $n * 2, $n * 2 + 1 if $n < 4 } print "$s\n";
