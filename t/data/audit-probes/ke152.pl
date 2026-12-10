my @a = ('ab'); for my $e (@a, map { "q$_" } 1) { $e =~ s/^./X/; print "$e " } print "@a\n";
