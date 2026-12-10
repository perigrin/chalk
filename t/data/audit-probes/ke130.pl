my @a = ('ab', 'cd'); for my $e (grep { 1 } @a) { $e =~ tr/a-z/A-Z/; print "@a " } print "@a\n";
