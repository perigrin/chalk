my @a = ('ab', 'cd', 'ef'); for my $e (@a) { $e .= 'z'; last if $e eq 'cdz'; } print "@a\n";
