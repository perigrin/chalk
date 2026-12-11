open my $fh, '<', \"abcdef" or die; my $b = 'v'; my $r = \$b; read($fh, $$r, 3); print "[$b]\n";
