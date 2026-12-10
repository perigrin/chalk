my %h; my $lit = ''; my @c = split //, 'abc'; my $i = -1; $lit .= $c[++$i] while $i < $#c; print "$lit $i\n";
