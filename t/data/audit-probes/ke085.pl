my @a = ('ab', 'cd'); for my $e (@a) { $e =~ tr/a-z/A-Z/; print "@a " } print "@a\n";
