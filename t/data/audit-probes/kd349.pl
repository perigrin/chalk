my %h = (k => 'ab'); for (my $x = $h{k}) { tr/a/A/; print "$x " } print "$h{k}\n";
