my $x = 'ab'; my %h = (k => 'cd'); our $Y = 'ef'; for my $e ($x, $h{k}, $Y) { $e .= 'z'; print "$x $h{k} $Y|" } print "\n";
