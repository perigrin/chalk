my @a = ('ab', 'cd', 'ef'); for my $e (@a) { next if $e eq 'cd'; $e .= 'z'; } print "@a\n";
