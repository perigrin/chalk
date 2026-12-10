our $Y = 'ab'; sub h { local $Y = 'cd'; for my $e ($Y) { $e .= 'z'; print "$Y " } print "$Y " } h(); print "$Y\n";
