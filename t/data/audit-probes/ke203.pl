my $h = {a => 'xy', b => 'zy'}; for my $e (@{$h}{qw(a b)}) { $e .= '!'; print "$h->{a} " } print "$h->{b}\n";
