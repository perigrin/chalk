my %h = (k => 'ab'); my $x; my @o = grep { $_ .= 'z'; $x eq 'abz' } ($x = $h{k}); print scalar(@o), "\n";
