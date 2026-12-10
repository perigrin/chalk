my $s = 'Ab'; my $r = \$s; ++$$r; my $t = $s; $t++; print "$s $t\n";
