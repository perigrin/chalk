our $Y = 'ab'; my $n = 0; for my $e ($Y) { $e .= 'z'; redo if ++$n < 3; print "$Y " } print "$Y\n";
