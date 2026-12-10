my %h = (k => 'ab'); for my $e ($h{k}) { $e =~ tr/a/A/; print "$h{k} " } print "$h{k}\n";
