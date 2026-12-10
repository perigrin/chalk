my @a = ('ab', 'cd'); for my $e ($a[0], $a[1], $a[0]) { $e .= 'z'; print "@a|" } print "\n";
