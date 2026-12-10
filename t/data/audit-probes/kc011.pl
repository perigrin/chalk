my $s = $ENV{CHALK_NO_SUCH} // 'abc'; my $r = \$s; for (my $t = $s) { $_ .= 'x'; s/a/A/ } print "$s\n";
