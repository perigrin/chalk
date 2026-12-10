my %h = (k => 'ab'); sub f { $h{k} } $_ .= 'z' for f(); print "$h{k}\n";
