my %h = (k => 'ab'); for ($h{k}) { tr/a/A/; print "$h{k} " } print "$h{k}\n";
