my $x = 'ab'; my @o = map { s/a/A/; $_ } ("$x"); print "@o $x\n";
