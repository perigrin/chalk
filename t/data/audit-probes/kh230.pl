my @a = (1, 2); for my $e (@a) { undef $e } print scalar(grep { defined } @a), "\n";
