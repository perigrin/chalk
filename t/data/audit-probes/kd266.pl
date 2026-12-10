my %h = (a => 'x'); my @o = map { $_ .= 'z' } values %h; print "@o $h{a}\n";
