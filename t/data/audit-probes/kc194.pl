my %h = (k => 'ab'); my %o; ($o{x} = $h{k}) .= 'z'; print "$o{x} $h{k}\n";
