my %h = (k => 'ab'); ($h{j} = $h{k}) =~ s/a/A/; print "$h{j} $h{k}\n";
