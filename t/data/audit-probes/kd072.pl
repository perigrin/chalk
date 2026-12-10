my %h = (k => 'ab'); (my ($x) = $h{k}) ; for ($x) { $_ .= 'z' } print "$x $h{k}\n";
