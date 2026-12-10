my @a = ('ab', 'cd'); for my $e (@a) { $e =~ s/a/A/ if 1; print "@a " } print "@a\n";
