my @a = ('ab', 'cd'); for my $e (@a) { for ($e) { tr/a-z/A-Z/ } print "@a " } print "@a\n";
