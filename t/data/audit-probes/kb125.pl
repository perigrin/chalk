my %r = (a => 3, b => 1, c => 2); my $by = sub { $r{$a} <=> $r{$b} }; print join('', sort $by keys %r), "\n";
