my $s = 'abc'; for ($s) { s/b/B/; $_ .= 'd' } print "$s\n";
