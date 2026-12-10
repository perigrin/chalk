my @a = ('ab', 'cd'); my $i = 0; while ($i < 2) { for my $e ($a[$i]) { $e .= 'z'; print "$a[$i] " } $i++ } print "@a\n";
