my @a = ('ab', 'cd'); for my $e (map { "$_" } @a) { $e =~ tr/a-z/A-Z/; print "$e " } print "@a\n";
