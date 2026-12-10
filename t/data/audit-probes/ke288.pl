my %h = (k => 'ab'); sub g { local $h{k} = 'cd'; $h{k} } print g(), " $h{k}\n";
