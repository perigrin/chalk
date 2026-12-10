my $s = 'ab'; my $r = \$s; for my $e ($$r) { $e .= 'z'; print "$s $$r " } print "$s\n";
