my $s = $ENV{CHALK_NO_SUCH} // 'abc'; my $r = \$s; my $t; for ($t = $s) { $_ .= 'x' } print "$s $t\n";
