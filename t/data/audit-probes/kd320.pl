my %h = (k => 'ab'); sub f { for my $e (my $x = $_[0]) { $e .= 'z'; return $x } } print f($h{k}), " $h{k}\n";
