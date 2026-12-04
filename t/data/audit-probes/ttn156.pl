my @w = ("a", "b"); for my $e (map { s/z/y/r } @w) { $e .= "!" } print "@w\n";
