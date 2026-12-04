use feature 'try'; no warnings; my @a = (1,2,3); for my $e (@a) { try { $e *= 2; die "x\n" if $e == 4; $e++ } catch ($x) { $e = 0 } } print "@a\n";
