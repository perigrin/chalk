my @a = ('ab', 'cd'); for my $e (@a) { $e =~ y/a-z/A-Z/r; print "@a " } print "@a\n";
