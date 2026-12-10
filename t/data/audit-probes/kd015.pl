my %h = (k => 'ab'); my $x; my @o = map { $_ .= 'z'; $_ } ($x = $h{k}); print "@o $x $h{k}\n";
