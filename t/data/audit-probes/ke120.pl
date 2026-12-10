my @a = ('ab', 'cd'); for my $e (@a) { my $c = ($e .= 'z'); print "$c:@a " } print "@a\n";
