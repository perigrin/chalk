my @e; for my $i (0 .. 3) { eval { die "e$i\n" if $i == 2 }; push @e, $@ if $@ } print @e;
