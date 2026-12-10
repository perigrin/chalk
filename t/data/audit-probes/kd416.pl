my %h = (k => 'ab'); my $x; sub g { $x } for my $e ($x = $h{k}) { $e .= 'z'; print g(), "\n" }
