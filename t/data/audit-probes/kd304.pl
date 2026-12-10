my %h = (k => 'ab'); my @a = ('c'); for my $e ($h{k}, $a[0]) { $e .= 'z' } print "$h{k} $a[0]\n";
