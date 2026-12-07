my %rank = (a => 3, b => 1, c => 2); my $by = sub { $rank{$a} <=> $rank{$b} }; print join("", sort $by keys %rank), "\n";
