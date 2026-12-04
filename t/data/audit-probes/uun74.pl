my $x = [1, 2]; package O { sub m { shift; "@_" } } print O->m(scalar(@$x)), "\n"; sub h { $_[0] + 1 } print h(scalar(@$x)), "\n";
