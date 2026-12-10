my %h = (k => 'ab'); my @o = map { $_ .= 'z'; $h{k} } $h{k}; print "@o $h{k}\n";
