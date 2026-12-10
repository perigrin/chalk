my @a = ('ab', 'cd'); for my $e (sort @a) { $e =~ s/./X/; print "$e " } print "@a\n";
