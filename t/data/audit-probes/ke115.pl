my @a = ('ab', 'cd'); for my $e (@a) { my $t = $e =~ s/./X/r; print "$t@a " } print "@a\n";
