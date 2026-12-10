my @a = ('ab', 'cd'); for my $e (@a) { $e .= 'z'; next; } print "@a\n";
