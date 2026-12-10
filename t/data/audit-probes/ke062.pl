my @a = ('ab', 'cd'); my $n = 0; for my $e (@a) { $e .= 'z'; $n++; redo if $n == 1; } print "@a $n\n";
