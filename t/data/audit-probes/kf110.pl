my $r = { a => 'ab', b => 'cd' }; for my $e (@{$r}{qw(a b)}) { substr($e, 0, 1) = 'Q'; print "[$e]" } print "[$r->{a}$r->{b}]\n";
