our $v = 'o'; my @r; for my $i (1 .. 2) { eval { local $v = "l$i"; push @r, $v; die "x\n" if $i == 1 }; push @r, $v } print "@r\n";
