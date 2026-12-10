my @a = ('a'); my %h = (k => 'b'); my $x = 'c'; $_ .= 'z' for ($x, @a, $h{k}); print "$x @a $h{k}\n";
