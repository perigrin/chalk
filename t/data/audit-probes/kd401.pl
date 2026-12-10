my %h = (k => 'ab'); my $x; my @o = map { $_ .= 'z'; $x } ($x = $h{k}); print "@o\n";
