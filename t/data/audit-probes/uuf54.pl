my @a = (1,2,3); for my $e (@a) { eval { $e *= 2; die "x\n" if $e == 4; $e++ }; $e = 0 if $@ } print "@a\n";
