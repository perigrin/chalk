use v5.38; my $c = 0; { my $inner = 5; sub bump { $inner++ } } bump(); say bump();
