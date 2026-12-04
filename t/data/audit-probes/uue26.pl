my @a = (1,2,3); my $i = 0; while (my $e = shift @a) { $i += $e; push @a, 5 if $e == 1 } print "$i\n";
