my @a = ('ab', 'cd'); for my $e (@a) { $e =~ s/(.)/$1$1/; print "@a " } print "@a\n";
