my $s = 'ab'; my $r = \$s; for my $e ($s) { $$r .= 'y'; print "$e " } print "$s\n";
