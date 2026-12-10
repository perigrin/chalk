my %h = (k => 'ab'); my $x; for my $e ($x = $h{k}) { $e =~ tr/a/A/; } print "$x $h{k}\n";
