my %h = (k => 'ab'); for (substr(my $x = $h{k}, 0, 1)) { $_ = 'Z' } print "$h{k}\n";
