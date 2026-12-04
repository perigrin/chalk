my @a = (1, 2, 3); my $s = ""; while (my $x = shift @a) { $s .= $x } my @b = (1, 0, 2); while (defined(my $y = shift @b)) { $s .= $y } print "$s\n";
