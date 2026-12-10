my @a = ('ab', 'cd'); for my $e (@a[0, 1]) { $e .= 'z'; print "@a " } print "@a\n";
