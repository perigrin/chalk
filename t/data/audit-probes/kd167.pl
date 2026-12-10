my %h = (k => 'o'); sub g { local $h{k}; $h{k} .= 'z'; print "$h{k} " } g(); print "$h{k}\n";
