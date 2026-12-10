sub g { my $r = shift; for my $e (@$r) { $e .= 'z'; return $r->[0] } } my @a = ('ab', 'cd'); print g(\@a), " @a\n";
